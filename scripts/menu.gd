extends CanvasLayer
const Skyline=preload("res://scripts/skyline.gd")
const UI=preload("res://scripts/interfaz.gd")
const Blocks=preload("res://scripts/bloques.gd")
const Portrait=preload("res://scripts/retrato.gd")

const P=preload("res://scripts/preferencias.gd")
const HOME="res://scenes/menu.tscn"
const GAMES=["res://scenes/carrera.tscn","res://scenes/carrera_3d.tscn","res://scenes/carrera_fp.tscn"]
const SAVE="user://carrera_1.json"
const MINT=Color("72f0cd")
const WHITE=Color("f5f5ff")
const SOFT=Color("adb7d7")
var root:Control
var page:VBoxContainer
var capture:Button
var bindings_grid:GridContainer
var pending:=-1
var size_selector:OptionButton
var section:=-1
var paused:=false
var previous:Dictionary
var game
var restore_focus:Control
var home:=false
var guide_page:=-1
const Guide=preload("res://scripts/introduccion.gd")

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=100
	P.init_settings()
	UI.dress()
	call_deferred("detect_scene")

func detect_scene() -> void:
	var current=get_tree().current_scene
	if current and current.scene_file_path==HOME:show_home()

func tr2(es:String,en:String) -> String:
	return en if P.values.en else es

func label(parent:Node,text:String,size:int=18,color:Color=WHITE) -> Label:
	var l:=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	if size>=26:l.add_theme_font_override("font",UI.font("bold"))
	parent.add_child(l)
	return l

func button(parent:Node,text:String,fn:Callable,accent:=false,index:=-1) -> Button:
	var b:=Button.new()
	b.text=text
	UI.button(b,accent,index)
	b.pressed.connect(fn)
	parent.add_child(b)
	if parent==page:
		# Botones a todo el ancho: icono y texto juntos, alineados a la izquierda.
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		for state in ["normal","hover","pressed","disabled"]:b.get_theme_stylebox(state).content_margin_left=14
	return b

func clear_view() -> void:
	pending=-1
	guide_page=-1
	if is_instance_valid(root):
		remove_child(root)
		root.queue_free()
	root=null

func frame(settings:=false,compact:=false) -> void:
	var opening:=not is_instance_valid(root)
	clear_view()
	root=Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg:=ColorRect.new()
	bg.color=Color("111522") if home else Color("090d1adf")
	root.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# En pausa se ve la oficina detrás; en los menús, la ciudad.
	if home or settings:
		var skyline:=Skyline.new()
		skyline.setup(root,2 if settings else 0,settings or not home)
		if not home:skyline.modulate.a=0.62
	else:bg.color=Color("070c1ab4")
	if settings:UI.traces(root)
	if home and not settings and P.values.view!=0:_art()
	elif home and not settings:
		var art:=TextureRect.new()
		var office:=AtlasTexture.new()
		office.atlas=preload("res://assets/oficina/vista.png")
		office.region=Rect2(0,0,896,516)
		art.texture=office
		var cutout:=ShaderMaterial.new()
		cutout.shader=preload("res://assets/ui/island.gdshader")
		art.material=cutout
		art.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.position=Vector2(470,55)
		art.size=Vector2(790,455)
		root.add_child(art)
		bg.color=Color("101832")
		var actor:=AnimatedSprite2D.new()
		actor.sprite_frames=preload("res://assets/oficina/alex_ti.tres")
		actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		actor.scale=Vector2(3,3)
		var pad:=Panel.new()
		pad.add_theme_stylebox_override("panel",UI.box("screen"))
		pad.position=Vector2(736,607)
		pad.size=Vector2(258,91)
		root.add_child(pad)
		actor.position=Vector2(865,582)
		actor.animation="reposo_sureste"
		if P.values.motion:actor.play()
		root.add_child(actor)
		label(root,tr2("ALEX   /   SOPORTE TI","ALEX   /   IT SUPPORT"),16,MINT).position=Vector2(786,659)
	var panel:=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",UI.box("screen"))
	panel.position=Vector2(156,40) if settings else (Vector2(50,210 if compact else 92) if home else Vector2(436,148))
	panel.custom_minimum_size=Vector2(968,640) if settings else Vector2(420,0)
	root.add_child(panel)
	var margin:=MarginContainer.new()
	for edge in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+edge,20)
	panel.add_child(margin)
	page=VBoxContainer.new()
	page.add_theme_constant_override("separation",12)
	margin.add_child(page)
	if opening:UI.appear(panel)

# Portada con la oficina y el Alex de las vistas 3D.
func _art() -> void:
	var art:=TextureRect.new()
	art.texture=preload("res://assets/oficina/vista_3d.png")
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.position=Vector2(478,20)
	art.size=Vector2(790,560)
	root.add_child(art)
	var alex:=Portrait.new()
	root.add_child(alex)
	alex.position=Vector2(560,430)
	alex.size=Vector2(190,250)
	alex.body(0)
	var plate:=PanelContainer.new()
	plate.add_theme_stylebox_override("panel",UI.card(Color("0b1428e0"),12,8,Color("526587")))
	plate.position=Vector2(744,596)
	root.add_child(plate)
	var words:=VBoxContainer.new()
	words.add_theme_constant_override("separation",-2)
	plate.add_child(words)
	UI.text(words,"Alex",21,MINT,"bold")
	label(words,tr2("Soporte TI","IT Support"),16,SOFT)

func show_home() -> void:
	game=null
	home=true
	paused=false
	section=-1
	frame()
	var brand:=HBoxContainer.new()
	brand.add_theme_constant_override("separation",18)
	page.add_child(brand)
	var monitor:=TextureRect.new()
	monitor.texture=UI.BOOT
	monitor.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	brand.add_child(monitor)
	var words:=VBoxContainer.new()
	words.add_theme_constant_override("separation",-9)
	brand.add_child(words)
	label(words,"CRITICAL",36)
	label(words,"SHIFT: TI",36,MINT)
	var state=JSON.parse_string(FileAccess.get_file_as_string(SAVE)) if FileAccess.file_exists(SAVE) else null
	var valid:bool=state is Array and state.size()>=8 and int(state[0]) in range(1,6) and int(state[1]) in range(4)
	if valid:_progress(int(state[0]),int(state[1]),int(state[5]))
	else:label(page,tr2("Tu primer día en la mesa de ayuda.","Your first day at the service desk."),17,SOFT)
	var next:Button
	if valid:next=button(page,tr2("Continuar","Continue"),launch.bind(false),true,UI.Glyph.PLAY)
	var begin:=button(page,tr2("Nueva partida","New game"),confirm.bind(valid or FileAccess.file_exists(SAVE)),not valid,UI.Glyph.PLUS)
	button(page,tr2("Cómo se juega","How to play"),guide.bind(0),false,UI.Glyph.INFO)
	button(page,tr2("Configuración","Settings"),settings,false,UI.Glyph.SETTINGS)
	button(page,tr2("Salir","Quit"),quit_game,false,UI.Glyph.EXIT)
	if valid:next.grab_focus()
	else:begin.grab_focus()

# Dónde quedó la carrera: empresa y días del ciclo.
func _progress(day:int,firm:int,cycle:int) -> void:
	var box:=PanelContainer.new()
	box.add_theme_stylebox_override("panel",UI.card(Color("0b1428"),12,8,Color("2b3a5c")))
	page.add_child(box)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",6)
	box.add_child(column)
	UI.text(column,preload("res://assets/oficina/sedes.gd").FIRMS[firm].name,19,WHITE,"bold")
	label(column,tr2("Día %d de 5   ·   Ciclo %d","Day %d of 5   ·   Cycle %d")%[day,cycle+1],16,SOFT)
	var days:=HBoxContainer.new()
	days.add_theme_constant_override("separation",5)
	column.add_child(days)
	for i in 5:
		var pip:=Panel.new()
		pip.custom_minimum_size=Vector2(0,7)
		pip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pip.add_theme_stylebox_override("panel",UI.card(MINT if i<day-1 else (Color("ffd17b") if i==day-1 else Color("2b3a5c")),0,3))
		days.add_child(pip)

# Guía ilustrada del menú principal. Las flechas o los botones cambian de página y Esc vuelve.
func guide(index:int) -> void:
	frame(true)
	guide_page=index
	var last:=index==Guide.COUNT-1
	UI.heading(page,UI.Glyph.INFO,tr2("Cómo se juega","How to play")+"   ·   %d/%d"%[index+1,Guide.COUNT])
	Guide.render(page,index)
	var spacer:=Control.new()
	spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	page.add_child(spacer)
	var actions:=HBoxContainer.new()
	actions.alignment=BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation",12)
	page.add_child(actions)
	button(actions,tr2("Volver al menú","Back to menu"),show_home,false,UI.Glyph.EXIT).custom_minimum_size.x=205
	var back_one:=button(actions,tr2("Anterior","Previous"),guide.bind(index-1))
	back_one.custom_minimum_size.x=145
	back_one.disabled=index==0
	var onward:=button(actions,tr2("Nueva partida","New game") if last else tr2("Siguiente","Next"),confirm.bind(FileAccess.file_exists(SAVE)) if last else guide.bind(index+1),true,UI.Glyph.PLUS if last else UI.Glyph.NEXT)
	onward.custom_minimum_size.x=205
	onward.grab_focus()

func confirm(exists:bool) -> void:
	if not exists:
		launch(true)
		return
	frame(false,true)
	label(page,tr2("Nueva partida","New game"),31,MINT)
	label(page,tr2("Se reemplazará el progreso guardado.\n¿Quieres volver al primer día?","This will replace your saved progress.\nStart again from day one?"),17)
	button(page,tr2("Cancelar","Cancel"),show_home,true,UI.Glyph.CANCEL).grab_focus()
	button(page,tr2("Reiniciar carrera","Restart career"),launch.bind(true),false,UI.Glyph.PLUS)

func launch(reset:bool) -> void:
	P.fresh=reset
	clear_view()
	home=false
	get_tree().change_scene_to_file(GAMES[P.values.view])

func pause_game(current:Node) -> void:
	game=current
	home=false
	restore_focus=get_viewport().gui_get_focus_owner()
	paused=true
	get_tree().paused=true
	pause_view()

func pause_view() -> void:
	section=-1
	frame()
	label(page,tr2("Turno en pausa","Shift paused"),32)
	_progress(game.day,game.company,game.cycle)
	if game.ticket_id>=0:
		var task:=label(page,game.stage_text+"\n"+game.symptom,16,SOFT)
		task.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(page,tr2("Reanudar","Resume"),resume,true,UI.Glyph.PLAY).grab_focus()
	button(page,tr2("Configuración","Settings"),settings,false,UI.Glyph.SETTINGS)
	button(page,tr2("Guardar y volver al menú","Save and return to menu"),return_home,false,UI.Glyph.SAVE)
	button(page,tr2("Guardar y salir","Save and quit"),quit_game,false,UI.Glyph.EXIT)

func resume() -> void:
	clear_view()
	paused=false
	get_tree().paused=false
	if is_instance_valid(restore_focus):restore_focus.grab_focus()

func return_home() -> void:
	game.save()
	clear_view()
	get_tree().paused=false
	paused=false
	get_tree().change_scene_to_file(HOME)
	show_home()

func quit_game() -> void:
	if paused:game.save()
	get_tree().quit()

func settings() -> void:
	previous=P.values.duplicate(true)
	options(0)

# Una opción por franja: nombre a la izquierda, control a la derecha.
func row(text:String) -> HBoxContainer:
	var strip:=PanelContainer.new()
	strip.add_theme_stylebox_override("panel",UI.card(Color("1b253e"),6,8))
	page.add_child(strip)
	var line:=HBoxContainer.new()
	line.custom_minimum_size.y=42 if section!=2 else 36
	line.add_theme_constant_override("separation",12)
	strip.add_child(line)
	var gap:=Control.new()
	line.add_child(gap)
	var name_label:=label(line,text,18)
	name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return line

# Dos valores: se ven los dos y se marca el elegido.
func toggle(text:String,key:String,values:Array,titles:Array) -> void:
	var box:=row(text)
	var sides:Array[Button]=[]
	var paint:=func():
		for i in 2:UI.button(sides[i],P.values[key]==values[i])
		for b in sides:
			b.custom_minimum_size=Vector2(184,40 if section!=2 else 36)
			b.alignment=HORIZONTAL_ALIGNMENT_CENTER
	for i in 2:
		var b:=Button.new()
		b.text=titles[i]
		box.add_child(b)
		sides.append(b)
		b.pressed.connect(func():
			P.values[key]=values[i]
			if key=="en":
				options(section)
				return
			paint.call()
			if key=="full":size_selector.disabled=P.values.full
			if key=="mute":P.audio())
	paint.call()

func slider(text:String,key:String) -> void:
	var box:=row(text)
	var s:=HSlider.new()
	s.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	s.custom_minimum_size.x=380
	s.add_theme_stylebox_override("slider",UI.solid(Color("344464"),4))
	s.add_theme_stylebox_override("grabber_area",UI.solid(MINT,4))
	s.add_theme_stylebox_override("grabber_area_highlight",UI.solid(Color("ffcb71"),4))
	s.value=P.values[key]
	box.add_child(s)
	var amount:=label(box,str(int(s.value))+" %",17,MINT)
	amount.custom_minimum_size.x=58
	amount.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	s.value_changed.connect(func(x):
		P.values[key]=int(x)
		amount.text=str(int(x))+" %"
		P.audio()
		if key=="fx":preview()
	)

func preview() -> void:
	if has_node("Preview"):return
	var player:=AudioStreamPlayer.new()
	player.name="Preview"
	add_child(player)
	player.bus="Effects"
	player.stream=preload("res://assets/oficina/tecla.wav")
	player.finished.connect(player.queue_free)
	player.play()

func select(text:String,key:String,values:Array,titles:Array) -> void:
	if values.size()==2:
		toggle(text,key,values,titles)
		return
	var box:=row(text)
	var field:=OptionButton.new()
	field.custom_minimum_size.x=380
	field.add_theme_font_size_override("font_size",17)
	field.add_theme_stylebox_override("normal",UI.box("key",7))
	field.add_theme_stylebox_override("hover",UI.box("hover",7))
	for item in titles:field.add_item(item)
	field.select(values.find(P.values[key]))
	if key=="size":
		size_selector=field
		field.disabled=P.values.full
	box.add_child(field)
	field.item_selected.connect(func(i):
		P.values[key]=values[i]
	)

func options(tab:int) -> void:
	section=tab
	frame(true)
	UI.heading(page,UI.Glyph.SETTINGS,tr2("Configuración","Settings"))
	var tabs:=HBoxContainer.new()
	page.add_child(tabs)
	var titles:=["General","Audio",tr2("Gráficos","Graphics"),tr2("Pantalla","Display"),tr2("Teclas","Keys")]
	for i in titles.size():
		var b:=button(tabs,titles[i],options.bind(i),i==tab,[UI.Glyph.INFO,UI.Glyph.SOUND,UI.Glyph.MONITOR,UI.Glyph.WINDOW,UI.Glyph.KEYS][i])
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		if i==tab:b.grab_focus()
	match tab:
		0:
			select(tr2("Idioma","Language"),"en",[false,true],["Español","English"])
			select(tr2("Sensibilidad del ratón","Mouse sensitivity"),"look",[0.5,0.75,1.0,1.5,2.0],["50%","75%","100%","150%","200%"])
			label(page,tr2("El idioma se aplica a la carrera, los diálogos y los comandos.","Language applies to the career, dialogue and commands."),16,SOFT)
		1:
			select(tr2("Silenciar juego","Mute game"),"mute",[false,true],[tr2("No","Off"),tr2("Sí","On")])
			slider(tr2("Volumen general","Master volume"),"master")
			slider(tr2("Efectos y pasos","Effects and footsteps"),"fx")
			slider(tr2("Ambiente de oficina","Office ambience"),"ambient")
			button(page,tr2("Probar sonido","Test sound"),preview,false,UI.Glyph.SOUND)
		2:
			select(tr2("Vista","View"),"view",[2,1,0],[tr2("Primera persona (prototipo)","First person (prototype)"),tr2("3D desde arriba","3D from above"),"2D"])
			select(tr2("Calidad 3D","3D quality"),"rich",[true,false],[tr2("Alta","High"),tr2("Ligera","Light")])
			select(tr2("Límite de FPS","Frame rate cap"),"fps",[30,60,120,0],["30","60","120",tr2("Sin límite","Unlimited")])
			select(tr2("Sincronización vertical","Vertical sync"),"sync",[true,false],[tr2("Sí","On"),tr2("No","Off")])
			select(tr2("Zoom de cámara","Camera zoom"),"zoom",P.ZOOMS,["130%","170%","200%","250%"])
			select(tr2("Animación ambiental","Ambient motion"),"motion",[true,false],[tr2("Sí","On"),tr2("No","Off")])
		3:
			select(tr2("Modo de pantalla","Display mode"),"full",[false,true],[tr2("Ventana","Windowed"),tr2("Pantalla completa","Fullscreen")])
			select(tr2("Tamaño de ventana","Window size"),"size",[0,1,2,3],["960 × 540","1280 × 720","1600 × 900","1920 × 1080"])
			label(page,display_status(),16,MINT)
			var msg:=tr2("La ventana se ajusta al espacio disponible. Pantalla completa usa la resolución del monitor.","Window size fits the available desktop. Fullscreen uses the monitor resolution.")
			if P.embedded():msg=tr2("El juego está dentro del editor de Godot, que no permite cambiar la pantalla. Aplica tus ajustes y ábrelo en su propia ventana para verlos.","The game is running inside the Godot editor, which locks the display. Apply your settings and open the game in its own window to see them.")
			label(page,msg,16,SOFT).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			if P.embedded():button(page,tr2("Aplicar y abrir en su propia ventana","Apply and open in its own window"),open_window,true,UI.Glyph.WINDOW)
		4:
			keys_view()
	if tab!=4:
		var spacer:=Control.new()
		spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
		page.add_child(spacer)
		var preview_box:=PanelContainer.new()
		preview_box.add_theme_stylebox_override("panel",UI.box("slot",10))
		page.add_child(preview_box)
		var tip:=HBoxContainer.new()
		tip.add_theme_constant_override("separation",16)
		preview_box.add_child(tip)
		var screen:=TextureRect.new()
		screen.custom_minimum_size=Vector2(68,68) if tab!=2 else Vector2(40,40)
		screen.texture=UI.BOOT
		screen.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		screen.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tip.add_child(screen)
		var tips:=[tr2("Puedes cambiar de idioma sin perder las pistas del caso.","Switch languages without losing the clues in your case."),
			tr2("Los pasos y las alertas usan el volumen de efectos.","Footsteps and ticket alerts use the effects volume."),
			tr2("Reduce el zoom para ver más puestos y pasillos. En la partida también sirve la rueda del ratón.","Zoom out to see more desks and corridors. The mouse wheel also works while playing."),
			tr2("El tamaño de ventana se aplica al salir de pantalla completa.","Window size applies when you leave fullscreen.")]
		label(tip,tips[tab],17,WHITE)
	var actions:=HBoxContainer.new()
	actions.alignment=BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation",12)
	page.add_child(actions)
	button(actions,tr2("Cancelar","Cancel"),cancel,false,UI.Glyph.CANCEL).custom_minimum_size.x=145
	button(actions,tr2("Guardar y volver","Save and return"),apply_settings,true,UI.Glyph.CHECK).custom_minimum_size.x=205

func keys_view() -> void:
	var scroll:=ScrollContainer.new()
	scroll.follow_focus=true
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	var grid:=GridContainer.new()
	bindings_grid=grid
	grid.columns=4
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",16)
	scroll.add_child(grid)
	var labels:=[tr2("Arriba","Up"),tr2("Abajo","Down"),tr2("Izquierda","Left"),tr2("Derecha","Right"),tr2("Correr","Run"),tr2("Interactuar","Interact"),tr2("Manual","Handbook"),tr2("Notas","Notes")]
	for i in P.DEFAULT.size():
		var title:String=labels[i] if i<8 else (tr2("Mapa","Map") if i==15 else tr2("Herramienta ","Tool ")+str(i-7))
		label(grid,title,16).custom_minimum_size.x=163
		var b:=button(grid,P.key(i),bind_key.bind(i))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.custom_minimum_size=Vector2(210,35)
		b.add_theme_font_size_override("font_size",15)
	var reset:=button(grid,tr2("Restablecer","Reset"),reset_keys)
	reset.custom_minimum_size.y=35
	reset.add_theme_font_size_override("font_size",15)
	label(page,tr2("Esc cancela. Una tecla ocupada intercambia las dos acciones.","Esc cancels. Assigning a used key swaps the two actions."),15,SOFT)

func bind_key(index:int) -> void:
	pending=index
	capture=bindings_grid.get_child(index*2+1)
	capture.text=tr2("Pulsa una tecla…","Press a key…")

func reset_keys() -> void:
	P.values["keys"]=P.DEFAULT.duplicate()
	options(4)

func display_status() -> String:
	var actual:=DisplayServer.window_get_size()
	var full:=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	var mode:=tr2("Pantalla completa","Fullscreen") if full else tr2("Ventana","Windowed")
	if P.embedded():mode=tr2("Integrado en Godot","Embedded in Godot")
	return "%s   ·   %d × %d"%[mode,actual.x,actual.y]

# Solo dentro del editor: guarda todo y abre el mismo proyecto fuera de él.
func open_window() -> int:
	P.apply()
	P.persist()
	if paused:game.save()
	var pid:=OS.create_process(OS.get_executable_path(),["--path",ProjectSettings.globalize_path("res://")])
	if pid>0:get_tree().quit()
	return pid

func apply_settings() -> void:
	var old_mode:=DisplayServer.window_get_mode()
	var full:=old_mode in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	var display:bool=section==3 or previous.full!=P.values.full or previous["size"]!=P.values["size"] or full!=P.values.full
	P.apply(display)
	var saved:=P.persist()
	if paused and (previous.view!=P.values.view or (previous.rich!=P.values.rich and P.values.view!=0)):
		# Otra vista o calidad es otra escena: guarda y vuelve a entrar en la misma jornada.
		game.save()
		paused=false
		section=-1
		get_tree().paused=false
		launch(false)
		return
	if paused:game.refresh_options(previous.en!=P.values.en or previous["keys"]!=P.values["keys"])
	back()
	var target:=root
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(target) or target!=root:return
	var message:=tr2("Configuración guardada","Settings saved")+"    /    "+display_status()
	if not saved:message=tr2("Ajustes aplicados solo por esta sesión. Error al guardar.","Applied for this session only. Could not save settings.")
	var toast:=label(root,message,16,MINT if saved else Color("ff958c"))
	toast.add_theme_stylebox_override("normal",UI.box("screen",10))
	toast.position=Vector2(20,16)
	toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var timer:=get_tree().create_timer(4.0)
	timer.timeout.connect(toast.queue_free)

func cancel() -> void:
	P.values=previous
	P.apply()
	back()

func back() -> void:
	if paused:pause_view()
	else:show_home()

func _input(event:InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:return
	var code:int=event.keycode
	if pending>=0:
		get_viewport().set_input_as_handled()
		if code!=KEY_ESCAPE:
			if code in [KEY_NONE,KEY_ALT,KEY_META,KEY_ENTER,KEY_TAB,KEY_SPACE,KEY_LEFT,KEY_DOWN,KEY_UP,KEY_RIGHT]:
				capture.text=tr2("Reservada · otra tecla","Reserved · retry")
				return
			var bindings:Array=P.values["keys"]
			var other:=bindings.find(code)
			if other>=0:bindings[other]=bindings[pending]
			bindings[pending]=code
		options(4)
		return
	if guide_page>=0 and code in [KEY_LEFT,KEY_RIGHT]:
		get_viewport().set_input_as_handled()
		var target:=guide_page+(1 if code==KEY_RIGHT else -1)
		if target in range(Guide.COUNT):guide(target)
		return
	if code!=KEY_ESCAPE:return
	if section>=0:cancel()
	elif paused:resume()
	elif home:show_home()
	else:
		var current=get_tree().current_scene
		if current==null or current.scene_file_path not in GAMES or current.terminal_open:return
		pause_game(current)
	get_viewport().set_input_as_handled()
