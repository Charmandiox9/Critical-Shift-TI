extends RefCounted

const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const SOFT=Color("b4c4df")
const GOLD=Color("ffd17b")
const RED=Color("ff9e97")

# Keep cumulative values separate from the current day's individual surveys.
var total:=0
var count:=0
var pending:=false
# Un punto por cada tarea sin apuro.
var bonus:=0

func snapshot() -> Array:
	return [total,count,pending,bonus]

func restore(data:Variant) -> void:
	total=0
	count=0
	pending=false
	bonus=0
	if data is Array and data.size()>=3:
		if data.size()>3:bonus=clampi(int(data[3]),0,15)
		count=clampi(int(data[1]),0,45)
		total=clampi(int(data[0]),0,100*count)
		pending=bool(data[2])

func rate(item:Dictionary,limit:int,contacted:bool,person:int) -> void:
	if item.has("rating"):return
	var value:=100 if contacted else 95
	if item.late:value-=30
	elif item.duration>limit*0.75:value-=10
	if item.get("patched",false):value-=15
	value=clampi(value-15*int(item.get("errors",0)),0,100)
	item.rating=value
	item.person=person
	item.contacted=contacted
	total+=value
	count+=1

# Un ticket urgente o alto que nadie atendió.
func miss(item:Dictionary,person:int) -> void:
	item.rating=0
	item.person=person
	item.contacted=false
	count+=1

func score(mistakes:int) -> int:
	var survey_loss:=roundi((100.0-float(total)/count)/4.0) if count>0 else 0
	return clampi(100-5*mistakes-survey_loss+bonus,0,100)

func increase(points:int) -> int:
	if points>=95:return 75000
	if points>=75:return 50000
	return 0

func salary_for(base:int,points:int,company:int,same:bool) -> int:
	return base+(increase(points) if same else 50000+company*25000+points*500)

func t(es:String,en:String) -> String:
	return en if P.values.en else es

func money(amount:int) -> String:
	var digits:=str(amount)
	var pos:=digits.length()-3
	while pos>0:
		digits=digits.insert(pos,t(".",","))
		pos-=3
	return "$"+digits

func line(parent:Control,text:String,size:int,color:=UI.WHITE) -> Label:
	var label:=Label.new()
	label.text=text
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

func band(parent:Control) -> HBoxContainer:
	var panel:=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",UI.box("slot",10))
	parent.add_child(panel)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	panel.add_child(row)
	return row

func metric(row:Control,title:String,value:String,color:Color) -> void:
	var column:=VBoxContainer.new()
	column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",-4)
	row.add_child(column)
	line(column,title,15,SOFT)
	UI.text(column,value,28,color,"bold")

# Barra del ciclo con las dos metas de aumento marcadas.
func meter(parent:Control,points:int) -> void:
	var bar:=Control.new()
	bar.custom_minimum_size.y=46
	bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(bar)
	bar.draw.connect(func():
		var width:float=bar.size.x
		bar.draw_style_box(UI.card(Color("0b1428"),0,5),Rect2(0,26,width,12))
		if points>0:bar.draw_style_box(UI.card(UI.MINT if points>=75 else GOLD,0,5),Rect2(0,26,width*points/100.0,12))
		for goal in [75,95]:
			var x:float=width*goal/100.0
			var reached:bool=points>=goal
			bar.draw_rect(Rect2(x-1,22,2,20),UI.WHITE)
			var words:="%d: +%s"%[goal,money(increase(goal))]
			var font:=UI.font("bold")
			var wide:=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
			bar.draw_string(font,Vector2(minf(x-wide/2,width-wide),15),words,HORIZONTAL_ALIGNMENT_LEFT,-1,14,UI.MINT if reached else SOFT))

func rating_note(item:Dictionary,limit:int) -> String:
	if not item.has("rating"):return ""
	if item.get("missed",false):return t("Nadie lo atendió antes del cierre","Nobody handled it before closing")+"   ·   −5"
	var reasons:=PackedStringArray()
	if item.get("late",false):reasons.append(t("Fuera de plazo","Late resolution"))
	elif item.duration>limit*0.75:reasons.append(t("Cerca del límite","Close to deadline"))
	if item.get("errors",0)>0:reasons.append(t("Errores","Mistakes")+"  ×%d"%int(item.errors))
	if item.get("patched",false):reasons.append(t("Arreglo provisional","Temporary fix"))
	if not item.contacted:reasons.append(t("Faltó seguimiento","Limited follow-up"))
	if reasons.is_empty():return t("Solución en el primer intento y buen seguimiento","First-time fix and good communication")
	return "   ·   ".join(reasons)

func render(game) -> void:
	var list:VBoxContainer=game.choices
	game.contract_title.text=t("Fin de la jornada","End of shift")+"   ·   "+game.FIRMS[game.company].name+"   ·   "+t("Día %d de 5","Day %d of 5")%game.day
	var duration:=0
	var rated:=0
	var sum:=0
	var known:=0
	var on_time:=0
	var solved:=0
	for key in game.queue:
		var item:Dictionary=game.shift.record(key)
		if not item.get("missed",false):solved+=1
		if item.duration>=0 and not item.get("missed",false):
			known+=1
			duration+=int(item.duration)
			if not item.get("late",false):on_time+=1
		if item.has("rating"):
			rated+=1
			sum+=int(item.rating)
	list.add_theme_constant_override("separation",6)
	var metrics:=band(list)
	metric(metrics,t("Resueltos","Resolved"),"%d / %d"%[solved,game.total()+game.routine.later.size()],UI.MINT)
	metric(metrics,t("Dentro de plazo","On time"),"%d / %d"%[on_time,known] if known else "—",UI.MINT)
	metric(metrics,t("Tiempo medio","Avg. resolution"),game.shift.stamp(float(duration)/known) if known else "—",UI.WHITE)
	metric(metrics,t("Tareas sin apuro","No-rush tasks"),"%d / %d"%[game.routine.done(),game.routine.tasks.size()],UI.SKY)
	metric(metrics,t("Satisfacción","Satisfaction"),"%d%%"%roundi(float(sum)/rated) if rated else "—",GOLD)
	# Con cinco o más filas la lista se desplaza y los totales siguen a la vista.
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y=292
	list.add_child(scroll)
	var rows:=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",4)
	scroll.add_child(rows)
	for key in game.queue:
		var item:Dictionary=game.shift.record(key)
		var ticket:Array=game.Tickets.CASES[key]
		var row:=band(rows)
		var details:=VBoxContainer.new()
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation",0)
		row.add_child(details)
		var top:=HBoxContainer.new()
		top.add_theme_constant_override("separation",12)
		details.add_child(top)
		var who:String=game.Guide.NAMES[int(item.person)]+"   ·   " if item.has("person") else ""
		UI.text(top,"#%03d   "%(key+1)+who+game.title(ticket[0]),16,UI.WHITE,"bold")
		var text:=line(top,P.t(ticket[3]),15,SOFT)
		text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		text.clip_text=true
		text.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		var reason:=rating_note(item,game.shift.allowed(key))
		if not reason.is_empty():line(details,reason,15,UI.MINT if int(item.rating)>=100 else GOLD)
		var timing:String=game.shift.timing(key) if item.duration>=0 else t("Sin registro","No record")
		UI.chip(row,timing,RED if item.get("late",false) else UI.MINT,15)
		if item.has("rating"):
			var mark:=UI.text(row,"%d%%"%int(item.rating),22,UI.MINT if int(item.rating)>=90 else (GOLD if int(item.rating)>=60 else RED),"bold")
			mark.custom_minimum_size.x=64
			mark.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	if not game.routine.later.is_empty():
		var names:=PackedStringArray()
		for entry in game.routine.later:names.append("#%03d %s"%[entry[0]+1,game.title(game.Tickets.CASES[entry[0]][0])])
		line(list,t("Para mañana, con más prioridad: ","For tomorrow, with higher priority: ")+", ".join(names),15,GOLD)
	var points:=score(game.mistakes)
	var offers:=0
	for i in game.FIRMS.size():
		if i!=game.company and points>=game.FIRMS[i].score:offers+=1
	if game.day==5:
		offers=game.jobs.remaining()
	var raise_amount:=increase(points)
	var caption:=t("Aumento si renuevas hoy","Raise if you renewed today")
	if game.day==5:
		var active:bool=game.jobs.available(game.company)
		raise_amount=game.jobs.terms(game,game.company)-game.salary if active else 0
		caption=t("Aumento al renovar","Renewal raise") if active else t("Renovación rechazada","Renewal declined")
	var cycle_row:=band(list)
	var tally:=VBoxContainer.new()
	tally.custom_minimum_size.x=170
	tally.add_theme_constant_override("separation",-4)
	cycle_row.add_child(tally)
	line(tally,t("Puntaje del ciclo %d","Cycle %d score")%(game.cycle+1),15,SOFT)
	UI.text(tally,"%d/100"%points,28,UI.MINT if points>=75 else GOLD,"bold")
	meter(cycle_row,points)
	var mean:="%d%%"%roundi(float(total)/count) if count else "—"
	var facts:=t("Sueldo %s CLP al mes.   %s: +%s.","Pay %s CLP per month.   %s: +%s.")%[money(game.salary),caption,money(raise_amount)]
	facts+="   "+(t("Contratos en Correo: %d.","Contracts in Mail: %d.") if game.day==5 else t("Empresas que te contratarían: %d.","Companies that would hire you: %d."))%offers
	line(list,facts,15,UI.WHITE).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	line(list,t("Satisfacción del ciclo %s. El contrato se renueva al terminar el día 5.","Cycle satisfaction %s. Your contract renews after day 5.")%mean,15,SOFT)
	var next:=Button.new()
	UI.button(next,true,UI.Glyph.NEXT)
	next.text=t("Abrir ofertas en Correo","Open job offers in Mail") if game.day==5 else t("Comenzar el día ","Start day ")+str(game.day+1)
	next.pressed.connect(game.advance_report)
	list.add_child(next)
	next.grab_focus()
