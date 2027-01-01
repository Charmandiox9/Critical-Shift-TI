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

func snapshot() -> Array:
	return [total,count,pending]

func restore(data:Variant) -> void:
	total=0
	count=0
	pending=false
	if data is Array and data.size()==3:
		count=clampi(int(data[1]),0,19)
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

func score(mistakes:int) -> int:
	var survey_loss:=roundi((100.0-float(total)/count)/4.0) if count>0 else 0
	return maxi(0,100-5*mistakes-survey_loss)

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
	row.add_child(column)
	line(column,title,15,SOFT)
	line(column,value,23,color)

func rating_note(item:Dictionary,limit:int) -> String:
	if not item.has("rating"):return ""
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
	game.contract_title.text=t("CIERRE DE JORNADA","SHIFT SUMMARY")+"    /    "+game.FIRMS[game.company].name+"    /    "+t("Día ","Day ")+str(game.day)+" / 5"
	var duration:=0
	var rated:=0
	var sum:=0
	var known:=0
	var on_time:=0
	for key in game.queue:
		var item:Dictionary=game.shift.record(key)
		if item.duration>=0:
			known+=1
			duration+=int(item.duration)
			if not item.get("late",false):on_time+=1
		if item.has("rating"):
			rated+=1
			sum+=int(item.rating)
	var metrics:=band(list)
	metric(metrics,t("Resueltos","Resolved"),"%d / %d"%[game.closed,game.total()],UI.MINT)
	metric(metrics,t("Dentro de plazo","On time"),"%d / %d"%[on_time,known] if known else "—",UI.MINT)
	metric(metrics,t("Tiempo medio","Avg. resolution"),game.shift.stamp(float(duration)/known) if known else "—",UI.WHITE)
	metric(metrics,t("Satisfacción","Satisfaction"),"%d%%"%roundi(float(sum)/rated) if rated else "—",GOLD)
	for key in game.queue:
		var item:Dictionary=game.shift.record(key)
		var ticket:Array=game.Tickets.CASES[key]
		var row:=band(list)
		var details:=VBoxContainer.new()
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var who:String=game.Guide.NAMES[int(item.person)]+"   /   " if item.has("person") else ""
		var heading:String="#%03d   ·   "%(key+1)+who+game.title(ticket[0])+"   ·   "+game.shift.priority(key)
		line(details,heading,16,game.shift.color(key))
		var text:=line(details,P.t(ticket[3]),16,UI.WHITE)
		text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var reason:=rating_note(item,game.shift.LIMITS[int(item.priority)])
		if not reason.is_empty():line(details,reason,14,SOFT)
		var results:=VBoxContainer.new()
		results.custom_minimum_size.x=204
		row.add_child(results)
		var timing:String=game.shift.timing(key) if item.duration>=0 else t("Sin registro","No record")
		line(results,timing,16,RED if item.get("late",false) else UI.MINT)
		var rating:="%d%%"%int(item.rating) if item.has("rating") else "—"
		line(results,t("Satisfacción   ","Satisfaction   ")+rating,16,GOLD)
	var points:=score(game.mistakes)
	var offers:=0
	for i in game.FIRMS.size():
		if i!=game.company and points>=game.FIRMS[i].score:offers+=1
	if game.day==5:
		offers=game.jobs.remaining()
	line(list,(t("Ciclo %d   ·   %d/100 puntos   ·   Contratos vigentes en Correo  %d","Cycle %d   ·   %d/100 points   ·   Open contracts in Mail  %d") if game.day==5 else t("Ciclo %d   ·   %d/100 puntos   ·   Ofertas posibles  %d","Cycle %d   ·   %d/100 points   ·   Potential offers  %d"))%[game.cycle+1,points,offers],18,UI.MINT)
	var raise_amount:=increase(points)
	var caption:=t("Aumento estimado al renovar","Estimated raise on renewal")
	if game.day==5:
		var active:bool=game.jobs.available(game.company)
		raise_amount=game.jobs.terms(game,game.company)-game.salary if active else 0
		caption=t("Aumento al renovar","Renewal raise") if active else t("Renovación rechazada","Renewal declined")
	line(list,t("Sueldo mensual ","Monthly pay ")+money(game.salary)+" CLP   ·   "+caption+" +"+money(raise_amount)+" CLP",16,UI.WHITE)
	var mean:="%d%%"%roundi(float(total)/count) if count else "—"
	var hint:=line(list,t("Satisfacción del ciclo  %s   ·   Renovación al día 5   ·   75 puntos  +$50.000   /   95 puntos  +$75.000","Cycle satisfaction  %s   ·   Renewal on day 5   ·   75 points  +$50,000   /   95 points  +$75,000")%mean,15,SOFT)
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var next:=Button.new()
	UI.button(next,true,UI.Glyph.NEXT)
	next.text=t("Abrir ofertas en Correo","Open job offers in Mail") if game.day==5 else t("Comenzar el día ","Start day ")+str(game.day+1)
	next.pressed.connect(game.advance_report)
	list.add_child(next)
	next.grab_focus()
