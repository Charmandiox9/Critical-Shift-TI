extends Node3D
# El mismo mundo que mundo_2d.gd, en 3D. Las funciones públicas son idénticas y reciben casillas,
# así que carrera.gd no distingue uno de otro. Una casilla (x, y) está en (x, 0, y).
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Props=preload("res://scripts/muebles_3d.gd")
const Floor=preload("res://assets/oficina/suelo_3d.gdshader")
const BASE="res://assets/oficina/"
const Persona=preload("res://scripts/persona_3d.gd")
const Mirror=preload("res://scripts/espejo.gd")
const Decorado=preload("res://scripts/decorado.gd")
const Life=preload("res://scripts/vida.gd")
const Tools=preload("res://scripts/herramientas_3d.gd")
const Extra=preload("res://scripts/muebles_extra.gd")
const TINTS=["93a9c4","e6b07c","cfdbe2","64749a","e4dfd2","93c4b0","cbd8dc","d99a70"]
# Una casilla son 32 px en horizontal con la cámara a 45°: a esta escala el pixel art calza exacto.
const PIXEL=1.0/45.2548
const REACH=1.55
const WALK=4.2
const RUN=7.0
const PUSH=38.0
const BRAKE=48.0
var plan
var _props:Node3D
var _player:=CharacterBody3D.new()
var _alex:Persona
var _camera:=Camera3D.new()
var _overlay:=CanvasLayer.new()
var _marker:=Label.new()
var _speed:=Vector2.ZERO
var _look:=Vector3.ZERO
var _mirror:SubViewport
var _target:=Vector2i.ZERO
var _gear:Dictionary={}
var _alarms:Dictionary={}
var _people:Dictionary={}
var _walls:Array[Node3D]=[]
var _guest:Node3D
var _guest_home:=Vector3.ZERO
var _life:=Life.new()
var _sun:=DirectionalLight3D.new()
var _holding:=-1
# Lo que ocupa el piso, en metros: por ahí no caminan las personas.
var blocks:Array[Rect2]=[]
# Un nodo por piso: solo se ve el de Alex.
var _levels:Array[Node3D]=[]
var _shown:=-1

func _ready() -> void:
	_light()
	_life.setup(self)
	add_child(_life)
	add_child(_player)
	_player.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
	_hit(_player,Vector3(0.36,1.0,0.36))
	_alex=_person(_player,0)
	_alex.heading=PI/2
	# La cámara mira 30° hacia abajo desde la esquina cercana: la proporción 2:1 del juego 2D.
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.rotation_degrees=Vector3(-30,45,0)
	_camera.far=120
	add_child(_camera)
	set_zoom(P.values.zoom)
	# La marca vive debajo de la interfaz, con el mismo estilo que en 2D.
	_overlay.layer=0
	add_child(_overlay)
	_overlay.add_child(_marker)
	_marker.add_theme_font_size_override("font_size",20)
	_marker.add_theme_color_override("font_color",UI.INK)
	_marker.add_theme_stylebox_override("normal",UI.box("active",6))

func _light() -> void:
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("101526")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a9b9ea")
	env.ambient_light_energy=0.55
	_finish(env)
	world.environment=env
	add_child(world)
	var sun:=_sun
	sun.rotation_degrees=Vector3(-52,-28,0)
	sun.light_color=Color("ffe3bd")
	sun.light_energy=0.95
	sun.shadow_enabled=true
	_soften(sun)
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=70
	add_child(sun)

# Acabado de la imagen, igual en las dos vistas 3D. «Gráficos: alta» suma luz rebotada y el espejo del piso.
func _finish(env:Environment) -> void:
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.12
	env.tonemap_white=6.0
	# Oclusión: rincones y patas de muebles se oscurecen, también un poco bajo luz directa.
	env.ssao_enabled=true
	env.ssao_radius=0.8
	env.ssao_intensity=3.2
	env.ssao_light_affect=0.2
	env.ssil_enabled=P.values.rich
	env.ssil_radius=2.5
	env.ssil_intensity=0.8
	# Resplandor solo de lo que emite luz.
	env.glow_enabled=true
	env.glow_normalized=true
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_intensity=0.3
	env.glow_bloom=0.0
	env.glow_hdr_threshold=1.15
	env.glow_hdr_scale=1.0
	env.glow_hdr_luminance_cap=2.5
	for level in 7:env.set_glow_level(level,[0.0,0.6,1.0,0.7,0.35,0.0,0.0][level])
	RenderingServer.sub_surface_scattering_set_quality(RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_HIGH if P.values.rich else RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_LOW)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if P.values.rich else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	# Bordes sin dientes de sierra.
	get_viewport().msaa_3d=Viewport.MSAA_4X if P.values.rich else Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED if P.values.rich else Viewport.SCREEN_SPACE_AA_FXAA
	if P.values.rich:
		_mirror=Mirror.new()
		_mirror.setup(_camera,env)
		add_child(_mirror)

# Sombra nítida junto al objeto y más difusa a medida que se aleja, como la del sol.
func _soften(sun:DirectionalLight3D) -> void:
	sun.light_angular_distance=1.6
	sun.shadow_blur=1.3

# --- Sede ---

func build(new_plan) -> void:
	plan=new_plan
	_life.reset()
	blocks.clear()
	_gear.clear()
	_alarms.clear()
	_people.clear()
	_walls.clear()
	_guest=null
	if is_instance_valid(_props):
		remove_child(_props)
		_props.queue_free()
	_props=Node3D.new()
	add_child(_props)
	_add_floor()
	for piece in plan.pieces():_add_piece(piece[0],piece[1],piece[2])
	for room in plan.firm().rooms.size():
		if plan.is_open(room):_furnish(Decorado.of(plan,room))
		if plan.staff(room)>0 and plan.is_open(room):_add_person(plan.staff(room),plan.staff_cell(room))
	for person in plan.extras():_add_person(person[0],person[2])
	for level in plan.levels():
		_furnish(Decorado.halls(plan,level))
		_add_lift(level)
	# Lámpara cálida sobre Soporte TI.
	var lamp:=OmniLight3D.new()
	lamp.position=_point(plan.center(0))+Vector3(0,3.2,0)
	lamp.light_color=Color("ffc98a")
	lamp.light_energy=0.55
	lamp.omni_range=6.5
	_props.add_child(lamp)
	_split_levels()
	put_player(plan.center(0))

# Reparte lo construido en un nodo por piso. Las personas quedan aparte: un ticket puede llevarlas a otro piso.
func _split_levels() -> void:
	_levels.clear()
	_shown=-1
	for level in plan.levels():
		var node:=Node3D.new()
		node.visible=false
		_levels.append(node)
	var people:=_people.values()
	var step:float=plan.span()+plan.GAP
	for child in _props.get_children():
		if child in people:continue
		var level:int=child.get_meta("level",clampi(roundi((child.position.x-plan.span()/2.0)/step),0,plan.levels()-1))
		_props.remove_child(child)
		_levels[level].add_child(child)
	for node in _levels:_props.add_child(node)

func _show_level() -> void:
	var level:int=plan.level(_cell(_player.position))
	if level>=0 and level!=_shown:
		_shown=level
		for i in _levels.size():_levels[i].visible=i==level
	for holder in _people.values():
		holder.visible=_in_sight(holder)
		holder.process_mode=Node.PROCESS_MODE_INHERIT if plan.level(_cell(holder.position))==_shown else Node.PROCESS_MODE_DISABLED

func _in_sight(holder:Node3D) -> bool:
	return plan.level(_cell(holder.position))==_shown

# El ascensor ocupa el centro de la fachada norte en todos los pisos.
func _add_lift(level:int) -> void:
	var tall:=_lift_height()
	var body:=StaticBody3D.new()
	_props.add_child(body)
	body.position=_point(plan.lift(level))+Vector3(-0.5,0,-0.5)
	body.add_child(Props.once("ascensor %d %d %s"%[level,plan.levels(),tall],Extra.elevator.bind(tall,level,plan.levels())))
	_hit(body,Vector3(2.0,tall,0.3))
	_block(body.position,Vector2(2.0,0.3))

func _lift_height() -> float:
	return 1.75

# La hora del día cambia la luz: 8 es la entrada y 18 la salida.
func set_hour(hour:float) -> void:
	var warm:=smoothstep(15.0,18.5,hour)+0.4*(1.0-smoothstep(8.0,10.0,hour))
	_sun.light_color=Color("ffe9cb").lerp(Color("ffb27c"),minf(warm,1.0))
	_sun.rotation_degrees=Vector3(-52,lerpf(-8,-48,clampf((hour-8)/10.0,0,1)),0)

func set_zoom(value:float) -> void:
	_camera.size=720.0/value*PIXEL

# --- Alex ---

func put_player(c:Vector2i) -> void:
	_player.position=_point(c)
	_follow()

func spot() -> Variant:
	return _player.position

func return_to(place:Variant) -> void:
	_player.position=place
	_follow()

func room() -> int:
	return plan.zone(_cell(_player.position))

func reaches(c:Vector2i) -> bool:
	return _player.position.distance_to(_point(c))<=REACH

# Si Alex puede usar algo que no es su destino: el ascensor, la cafetera o una tarea.
func near(c:Vector2i) -> bool:
	return _player.position.distance_to(_point(c))<=REACH

# Compañero con quien se puede conversar, o -1. Quien espera a Alex por un ticket no cuenta.
func neighbor() -> int:
	var best:=-1
	var far:=1.7
	for id in _people:
		var gap:float=_people[id].position.distance_to(_player.position)
		if _people[id]!=_guest and gap<far and _faces(_people[id].position):
			best=id
			far=gap
	return best

func _faces(_at:Vector3) -> bool:
	return true

# La persona deja lo que hacía y atiende a Alex; con -1 todos siguen en lo suyo.
func attend(id:int,gesture:="hablar") -> void:
	_life.attend(id,gesture)

func meters(c:Vector2i) -> int:
	return int(_player.position.distance_to(_point(c)))

func pose(action:String) -> void:
	if action=="teclear":_speed=Vector2.ZERO
	# Al trabajar mira el equipo; el escritorio propio está donde apunta la marca.
	if action in ["usar","teclear"] and _alex.action!=action:_alex.turn_to(_player.position,_point(_target))
	_alex.act(action)

# v llega en direcciones de pantalla: arriba es arriba. En casillas eso es una diagonal.
func _heading(v:Vector2) -> Vector2:
	return Vector2(v.x+v.y,v.y-v.x)*0.70711

func walk(v:Vector2,running:bool,busy:bool) -> bool:
	var before:=_player.position
	var delta:=get_physics_process_delta_time()
	if v!=Vector2.ZERO:
		var way:=_heading(v)
		_alex.heading=atan2(way.x,way.y)
	_alex.speed_scale=1.5 if running else 1.0
	pose("usar" if busy else ("caminar" if v!=Vector2.ZERO else "reposo"))
	var goal:=_heading(v)*(RUN if running else WALK)
	_speed=_speed.move_toward(goal,(BRAKE if v==Vector2.ZERO else PUSH)*delta)
	_player.velocity=Vector3(_speed.x,0,_speed.y)
	_player.move_and_slide()
	_player.position.y=0
	if not plan.walkable(_cell(_player.position)):_slide(before)
	_follow(delta)
	return _player.position.distance_to(before)>0.01

# Junto a una sala cerrada sigue avanzando por el eje que esté libre.
func _slide(before:Vector3) -> void:
	var after:=_player.position
	for option in [Vector3(after.x,0,before.z),Vector3(before.x,0,after.z)]:
		if plan.walkable(_cell(option)):
			_player.position=option
			return
	_player.position=before

func where() -> Vector2:
	return Vector2(_player.position.x,_player.position.z)

func refresh() -> void:
	# Las paredes entre la cámara y Alex se aclaran.
	for wall in _walls:
		var gap:=wall.position-_player.position
		var side:=absf(gap.x-gap.z)
		var near:=gap.x+gap.z
		_fade(wall,0.75 if near>0 and near<4.2 and side<1.7 else 0.0)
	var goal:=_camera.unproject_position(_point(_target))
	var me:=_camera.unproject_position(_player.position)
	var zoom:float=P.values.zoom
	var y:=goal.y-88.0*zoom
	if absf(goal.x-me.x)<38*zoom and absf(goal.y-me.y)<72*zoom:y=minf(y,me.y-78.0*zoom)
	var bob:=sin(Time.get_ticks_msec()*0.005)*5.0 if P.values.motion else 0.0
	_marker.position=Vector2(goal.x-_marker.size.x/2.0,y+bob)
	for alarm in _alarms.values():
		alarm.light_energy=0.8+sin(Time.get_ticks_msec()*0.006)*(0.5 if P.values.motion else 0.0)

func point_to(c:Vector2i,key:String) -> void:
	_target=c
	_marker.text=" "+key+" "

# --- Equipos y personas ---

func break_down(c:Vector2i) -> void:
	suspend_alarm(c)
	var light:=OmniLight3D.new()
	light.light_color=Color("ff4b3e")
	light.omni_range=3.2
	light.position=Vector3(0,1.5,0.4)
	_gear[c].add_child(light)
	var sign:=Label3D.new()
	sign.text="!"
	sign.font_size=96
	sign.outline_size=22
	sign.modulate=Color("ffb74d")
	sign.outline_modulate=Color("41132d")
	sign.pixel_size=PIXEL/3.0
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.no_depth_test=true
	sign.position=Vector3(0,0.35,-0.4)
	light.add_child(sign)
	_alarms[c]=light

func suspend_alarm(c:Vector2i) -> void:
	if _alarms.has(c):_alarms[c].queue_free()
	_alarms.erase(c)

func reject(c:Vector2i) -> void:
	var node:Node3D=_gear[c]
	var home:=_point(c)
	var shake:=create_tween()
	for x in [-0.08,0.08,-0.05,0.0]:shake.tween_property(node,"position",home+Vector3(x,0,0),0.055)

func restore(c:Vector2i) -> void:
	suspend_alarm(c)
	var flash:=OmniLight3D.new()
	flash.light_color=Color("7dffc4")
	flash.light_energy=4.0
	flash.omni_range=3.5
	flash.position=Vector3(0,1.5,0.4)
	_gear[c].add_child(flash)
	var fade:=flash.create_tween()
	fade.tween_property(flash,"light_energy",0.0,0.9)
	fade.tween_callback(flash.queue_free)
	for k in 7:
		var spark:=Props.box(flash,Vector3(0.09,0.09,0.09),Vector3.ZERO,Color("83ffcd"))
		var fly:=spark.create_tween()
		fly.tween_property(spark,"position",Vector3(cos(k*TAU/7.0)*0.8,0.7,sin(k*TAU/7.0)*0.8),0.5)
		fly.parallel().tween_property(spark,"scale",Vector3.ONE*0.05,0.5)

func has_person(id:int) -> bool:
	return _people.has(id)

func bring(id:int,c:Vector2i) -> void:
	send_back()
	_life.summon(id)
	_guest=_people[id]
	_guest_home=_guest.position
	_guest.position=_point(c)

func send_back() -> void:
	if is_instance_valid(_guest):_guest.position=_guest_home
	_guest=null

# --- Interno ---

func _point(c:Vector2i) -> Vector3:
	return Vector3(c.x,0,c.y)

func _cell(at:Vector3) -> Vector2i:
	return Vector2i(roundi(at.x),roundi(at.z))

# La cámara alcanza a Alex con suavidad; sin delta salta directo.
func _follow(delta:=0.0) -> void:
	_look=_player.position if delta<=0.0 else _look.lerp(_player.position,1.0-exp(-9.0*delta))
	_show_level()
	_camera.position=_look+Vector3(0,0.45,0)+_camera.basis.z*50.0

func _hit(body:PhysicsBody3D,area:Vector3) -> void:
	var shape:=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=area
	shape.position.y=area.y/2
	body.add_child(shape)

# Muebles y adornos de una sala o de un pasillo, según decorado.gd.
func _furnish(pieces:Array,solid:=true) -> void:
	for piece in pieces:
		var kind:String=piece[0]
		var model:=Props.make(kind)
		var at:=Vector3(piece[1].x,_hang_height(kind),piece[1].y)
		if at.y<0:continue
		if piece[3]==Vector2.ZERO or not solid:
			model.position=at
			model.rotation.y=piece[2]
			# En las sedes de salas más anchas el tapete y las líneas también crecen.
			if kind.begins_with("t_") and plan.firm().size_cells>10:model.scale=Vector3(1.35,1,1.35)
			_props.add_child(model)
			# Lo colgado se aclara junto con su pared.
			if kind.begins_with("w_"):_walls.append(model)
			continue
		var body:=StaticBody3D.new()
		_props.add_child(body)
		body.position=at
		body.rotation.y=piece[2]
		body.add_child(model)
		var size:Vector2=piece[3]
		_hit(body,Vector3(size.x,1.0,size.y))
		_block(at,size if absf(sin(piece[2]))<0.5 else Vector2(size.y,size.x))

# Altura del centro de un adorno. Aquí las paredes miden 1,5: el reloj no cabe.
func _hang_height(kind:String) -> float:
	if not kind.begins_with("w_"):return 0.0
	return -1.0 if kind.begins_with("w_reloj") else 0.95

func _block(at:Vector3,size:Vector2) -> void:
	blocks.append(Rect2(Vector2(at.x,at.z)-size/2,size))

# Herramienta que Alex lleva en la mano; la 7 es un vaso de café.
func hold(i:int) -> void:
	if i==_holding:return
	_holding=i
	_alex.hold(Tools.tool(i,true) if i>=0 else null)

# Si se ve un punto sobre alguien, para mostrar lo que dice.
func sees(at:Vector3,_person:Node3D) -> bool:
	return get_viewport().get_visible_rect().grow(-20).has_point(_camera.unproject_position(at))

# Casillas donde está la gente, para el mapa.
func crowd() -> Array:
	return _people.values().map(func(holder):return Vector2(holder.position.x,holder.position.z))

func _floor_kind(c:Vector2i) -> int:
	return plan.floor_kind(c)

func _add_floor() -> void:
	var groups:={}
	var area:Vector2i=plan.size()
	for x in area.x:
		for y in area.y:
			var c:=Vector2i(x,y)
			if plan.zone(c)<0:continue
			var kind:=Vector2i(_floor_kind(c),plan.level(c))
			if not groups.has(kind):groups[kind]=[]
			groups[kind].append(c)
	var slab:=BoxMesh.new()
	slab.size=Vector3(1,0.3,1)
	for kind in groups:
		var many:=MultiMesh.new()
		many.transform_format=MultiMesh.TRANSFORM_3D
		many.mesh=slab
		many.instance_count=groups[kind].size()
		for i in groups[kind].size():
			many.set_instance_transform(i,Transform3D(Basis.IDENTITY,_point(groups[kind][i])-Vector3(0,0.15,0)))
		var material:=ShaderMaterial.new()
		material.shader=Floor
		material.set_shader_parameter("kind",kind.x)
		material.set_shader_parameter("tint",Color(TINTS[kind.x]))
		var node:=MultiMeshInstance3D.new()
		node.set_meta("level",kind.y)
		node.multimesh=many
		node.material_override=material
		node.layers=Mirror.FLOOR_LAYER
		if _mirror!=null:
			material.set_shader_parameter("mirrored",true)
			material.set_shader_parameter("mirror",_mirror.get_texture())
		_props.add_child(node)

func _add_piece(asset:String,c:Vector2i,is_wall:bool) -> void:
	var body:=StaticBody3D.new()
	_props.add_child(body)
	body.position=_point(c)
	var model:=Props.make(asset)
	body.add_child(model)
	_gear[c]=body
	if is_wall:
		var along_x:bool=asset.ends_with("izq")
		_hit(body,Vector3(1.0,1.5,0.3) if along_x else Vector3(0.3,1.5,1.0))
		_block(body.position,Vector2(1.0,0.3) if along_x else Vector2(0.3,1.0))
		_walls.append(body)
		# En la esquina se juntan dos paneles: cada uno cubre solo su lado para no cruzarse.
		var half:=int(plan.firm().size_cells/2)
		if c==plan.center(plan.zone(c))+Vector2i(1-half,1-half):
			model.scale.x=0.57
			model.position=Vector3(0.215,0,0) if along_x else Vector3(0,0,0.215)
	else:
		var foot:Vector2=Props.FEET.get(asset,Vector2(0.9,0.9))
		_hit(body,Vector3(foot.x,1.0,foot.y))
		_block(body.position,foot)

func _fade(wall:Node3D,amount:float) -> void:
	if wall.get_meta("fade",0.0)==amount:return
	wall.set_meta("fade",amount)
	for mesh in wall.find_children("*","MeshInstance3D",true,false):mesh.transparency=amount

func _add_person(id:int,c:Vector2i) -> void:
	var holder:=Node3D.new()
	_props.add_child(holder)
	# Un poco a la izquierda para no pisar el mueble de al lado.
	holder.position=_point(c)+Vector3(-0.15,0,0)
	_people[id]=holder
	_person(holder,id)

func _person(holder:Node3D,id:int) -> Persona:
	var person:=Persona.new()
	person.name="Persona"
	person.setup(id)
	# Algo más grande que los muebles: desde arriba se reconoce a cada quien.
	person.scale=Vector3.ONE*1.3
	holder.add_child(person)
	return person
