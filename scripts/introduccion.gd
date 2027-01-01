extends RefCounted
# Páginas de «Cómo se juega». Los números salen de las reglas, así la guía no queda atrasada.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Career=preload("res://scripts/carrera.gd")
const Portrait=preload("res://scripts/retrato.gd")
const Plan=preload("res://scripts/plano.gd")
const Shift=preload("res://scripts/turno.gd")
const Routine=preload("res://scripts/jornada.gd")
const BASE="res://assets/oficina/"
const SOFT=Color("b4c4df")
const GOLD=Color("ffd17b")
const COUNT=7

static func t(es:String,en:String) -> String:
	return en if P.values.en else es

static func render(page:VBoxContainer,index:int) -> void:
	var data:Dictionary=content(index)
	line(page,data.title,29,UI.WHITE).add_theme_font_override("font",UI.font("bold"))
	stage(page,data.steps)
	for text in data.notes:
		var note:=line(page,text,18,SOFT)
		note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

static func line(parent:Control,text:String,size:int,color:Color) -> Label:
	var label:=Label.new()
	label.text=text
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

# Cada paso: [dibujo, título, detalle]. El dibujo es una persona con su animación o un PNG.
static func content(index:int) -> Dictionary:
	var move:="%s %s %s %s"%[P.key(0),P.key(2),P.key(1),P.key(3)]
	match index:
		0:return {
			"title":t("Eres Alex, de soporte TI","You are Alex from IT support"),
			"steps":[
				["icono_ticket",t("Recibe","Receive"),t("5 tickets por jornada, de 8:00 a 18:00","5 tickets per shift, 8:00 to 18:00")],
				["alex_ti:usar_sureste",t("Resuelve","Resolve"),t("En la oficina o desde tu PC","On site or from your PC")],
				["icono_listo",t("Avanza","Move up"),t("Cada 5 días negocias tu contrato","Negotiate your contract every 5 days")]],
			"notes":[t("Empiezas en Nexo Norte. Con buen puntaje recibes ofertas de tres empresas más, con mejor sueldo y casos más difíciles.","You start at Nexo Norte. A good score brings offers from three more companies, with better pay and harder cases.")]}
		1:return {
			"title":t("Muévete por la oficina","Get around the office"),
			"steps":[
				["alex_ti:caminar_sureste",move,t("Caminar. También con las flechas","Walk. Arrow keys work too")],
				["alex_ti:caminar_suroeste",P.key(4),t("Mantén para correr","Hold to run")],
				["nexo_mesa",P.key(5),t("Hablar, revisar o usar el PC","Talk, inspect or use the PC")]],
			"notes":[t("Sigue la marca %s que flota sobre tu destino. El minimapa muestra dónde estás y %s abre el mapa completo."%[P.key(5),P.key(15)],"Follow the floating %s marker to your goal. The minimap shows where you are, and %s opens the full map."%[P.key(5),P.key(15)]),
				t("Los casos remotos se atienden en el PC de Alex: pregunta por chat, revisa los registros y elige la causa.","Remote cases are handled at Alex's PC: ask in chat, check the logs and pick the cause.")]}
		2:return {
			"title":t("Un caso en la oficina","An on-site case"),
			"steps":[
				["nico_ventas:reposo_suroeste",t("1. Pregunta","1. Ask"),t("Lo que observó es fiable. Lo que sospecha puede ser falso","What they saw is reliable. What they suspect may be wrong")],
				["soporte",t("2. Diagnostica","2. Diagnose"),t("Busca el equipo con la alerta y elige la causa","Find the equipment with the alert and pick the cause")],
				["icono_cable",t("3. Repara","3. Repair"),t("Ten en la mano la herramienta correcta y pulsa %s"%P.key(5),"Hold the right tool and press %s"%P.key(5))]],
			"notes":[t("Ejemplo: «Si sujeto la ficha con la mano, vuelve por un rato». El conector está roto, así que necesitas el cable.","Example: “If I hold the plug, it works for a bit.” The connector is broken, so you need the cable.")]}
		3:return {
			"title":t("¿Pruebas o te arriesgas?","Test it or risk it?"),
			"steps":[
				["icono_probador",t("Probar","Test"),t("Gasta %d min del plazo y da una respuesta segura"%Career.TEST_MINUTES,"Takes %d min and gives a sure answer"%Career.TEST_MINUTES)],
				["icono_listo",t("Diagnosticar ya","Diagnose now"),t("No gasta tiempo. Si fallas, pierdes 5 puntos","Takes no time. If wrong, you lose 5 points")]],
			"notes":[t("Si la pista es clara, arriésgate. Si dos causas encajan, prueba.","If the clue is clear, take the risk. If two causes fit, run a test."),
				t("%s abre tus notas y %s el manual."%[P.key(7),P.key(6)],"%s opens your notes and %s the handbook."%[P.key(7),P.key(6)])]}
		4:return {
			"title":t("Mochila y arreglo provisional","Backpack and temporary fix"),
			"steps":[
				["icono_mochila",t("%d herramientas"%Career.BAG,"%d tools"%Career.BAG),t("Elige con %s a %s. En Soporte TI el cambio es gratis"%[P.key(8),P.key(14)],"Choose with %s to %s. Swapping is free in IT Support"%[P.key(8),P.key(14)])],
				["omar_operaciones:caminar_sureste",t("Te la traen","Delivery"),t("Desde otra sala, pedir una cuesta %d min"%Career.FETCH_MINUTES,"From another room, asking for one takes %d min"%Career.FETCH_MINUTES)],
				["icono_destornillador",t("Provisional","Temporary"),t("Cierra un caso en %d min, una vez al día"%Career.PATCH_MINUTES,"Closes a case in %d min, once a day"%Career.PATCH_MINUTES)]],
			"notes":[t("El arreglo provisional sirve cuando se te acaba el plazo. Baja la satisfacción y %d de cada 10 vuelven al día siguiente como urgentes."%roundi(Career.RETURN_CHANCE*10),"A temporary fix helps when time runs out. It lowers satisfaction, and %d in 10 come back the next day as urgent."%roundi(Career.RETURN_CHANCE*10))]}
		5:return {
			"title":t("El edificio y el tiempo libre","The building and spare time"),
			"steps":[
				["puerta",t("Ascensor","Elevator"),t("Une los pisos. Si tu destino está en otro, la marca te lleva a él","Links the floors. If your goal is on another one, the marker leads to it")],
				["cafe",t("Café","Coffee"),t("Con uno, las pruebas tardan %d min por dos horas"%Routine.TEST_AWAKE,"After one, tests take %d min for two hours"%Routine.TEST_AWAKE)],
				["eva_gerencia:reposo_suroeste",t("Compañeros","Coworkers"),t("Conversa o regálales un café: con confianza, ayudan en tus casos","Chat or bring them coffee: once they trust you, they help with cases")]],
			"notes":[t("Cada día hay %d tareas sin apuro repartidas por el edificio. Dan un punto cada una y el mapa las muestra en celeste."%Routine.PER_DAY,"Each day there are %d no-rush tasks around the building. They give one point each and show in light blue on the map."%Routine.PER_DAY),
				t("Desde las 18:00 puedes cerrar la jornada en el PC de Alex. Lo normal queda para mañana.","From 18:00 you can end the shift at Alex's PC. Normal tickets move to tomorrow.")]}
		_:return {
			"title":t("Plazos y puntaje","Deadlines and score"),
			"steps":[
				["icono_aviso",t("Urgente","Urgent"),t("%d horas"%int(Shift.LIMITS[0]/60),"%d hours"%int(Shift.LIMITS[0]/60))],
				["icono_ticket",t("Alta","High"),t("%d horas"%int(Shift.LIMITS[1]/60),"%d hours"%int(Shift.LIMITS[1]/60))],
				["icono_listo",t("Normal","Normal"),t("%d horas"%int(Shift.LIMITS[2]/60),"%d hours"%int(Shift.LIMITS[2]/60))]],
			"notes":[t("Un segundo real es un minuto en la oficina. En el PC de Alex puedes cambiar de ticket sin perder tus pistas.","One real second is one office minute. At Alex's PC you can switch tickets without losing your clues."),
				t("Empiezas cada ciclo con 100 puntos. Cada error o atraso resta 5. Haz dos preguntas por caso para cuidar la satisfacción.","Each cycle starts at 100 points. Every mistake or late ticket costs 5. Ask two questions per case to keep users happy.")]}

static func stage(page:VBoxContainer,steps:Array) -> void:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	page.add_child(row)
	for step in steps:
		var card:=PanelContainer.new()
		card.add_theme_stylebox_override("panel",UI.box("slot",14))
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.custom_minimum_size=Vector2(0,286)
		row.add_child(card)
		var column:=VBoxContainer.new()
		column.add_theme_constant_override("separation",8)
		card.add_child(column)
		picture(column,step[0])
		var heading:=line(column,step[1],21,GOLD)
		heading.add_theme_font_override("font",UI.font("bold"))
		heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var detail:=line(column,step[2],17,UI.WHITE)
		detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

static func picture(parent:Control,art:String) -> void:
	if ":" in art and P.values.view!=0:
		var parts:=art.split(":")
		var person:=Portrait.new()
		person.custom_minimum_size=Vector2(0,144)
		parent.add_child(person)
		person.body(Plan.PEOPLE.find(parts[0]),parts[1].get_slice("_",0))
		return
	var image:=TextureRect.new()
	image.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size=Vector2(0,144)
	parent.add_child(image)
	if not ":" in art:
		image.texture=load(BASE+art+".png")
		# Los iconos miden 32 px: a 96 no se ven gigantes junto a las personas.
		if art.begins_with("icono_"):image.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
		if art.begins_with("icono_"):image.texture=enlarged(image.texture)
		return
	var parts:=art.split(":")
	var frames:SpriteFrames=load(BASE+parts[0]+".tres")
	image.texture=frames.get_frame_texture(parts[1],0)
	if not P.values.motion:return
	var clock:=Timer.new()
	clock.wait_time=1.0/maxf(1.0,frames.get_animation_speed(parts[1]))
	clock.autostart=true
	image.add_child(clock)
	var state:=[0]
	clock.timeout.connect(func():
		state[0]=(state[0]+1)%frames.get_frame_count(parts[1])
		image.texture=frames.get_frame_texture(parts[1],state[0]))

static func enlarged(texture:Texture2D) -> ImageTexture:
	var image:=texture.get_image()
	image.resize(96,96,Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)
