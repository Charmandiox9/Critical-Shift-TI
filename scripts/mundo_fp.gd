extends "res://scripts/mundo_3d.gd"
# Prototipo en primera persona: la misma sede que mundo_3d.gd vista desde los ojos de Alex.
# Solo cambia cámara, ratón, paredes y luz. Una casilla mide un metro.
const EYES=1.55
const TALL=2.7
const ARM=1.9
const AIM=0.82
const TURN=0.0024
# Metros entre un piso y otro, para saber a qué altura queda la calle.
const STOREY=3.6
const City=preload("res://scripts/ciudad.gd")
var _yaw:=0.0
var _pitch:=0.0
var _looking:=false
var _stride:=0.0
var _cross:=Panel.new()
var _prompt:=Label.new()
const Hands=preload("res://scripts/manos.gd")
var _hands:=Hands.new()
var _city:=City.new()
var _sky:=ShaderMaterial.new()

func _ready() -> void:
	super()
	_camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	_camera.near=0.05
	_camera.far=420
	add_child(_city)
	set_zoom(P.values.zoom)
	# De Alex solo quedan la sombra y el reflejo: su cámara no ve la capa 3 y la del espejo sí.
	for mesh in _alex.find_children("*","MeshInstance3D",true,false):mesh.layers=4
	_camera.cull_mask&=~4
	_camera.add_child(_hands)
	for node in [_cross,_prompt]:
		node.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_overlay.add_child(node)
	_prompt.add_theme_font_size_override("font_size",16)
	_prompt.add_theme_color_override("font_color",UI.INK)
	_prompt.add_theme_stylebox_override("normal",UI.box("active",6))

func _light() -> void:
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	_sky.shader=preload("res://assets/oficina/cielo.gdshader")
	env.sky=Sky.new()
	env.sky.sky_material=_sky
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.background_mode=Environment.BG_SKY
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e2e0e6")
	env.ambient_light_energy=0.58
	_finish(env)
	world.environment=env
	add_child(world)
	# El sol entra por las ventanas de la fachada; el techo tapa el resto.
	var sun:=_sun
	sun.rotation_degrees=Vector3(-38,-32,0)
	sun.light_color=Color("ffe3bd")
	sun.light_energy=1.1
	sun.shadow_enabled=true
	_soften(sun)
	sun.directional_shadow_max_distance=35
	# Las manos llevan su propia luz: junto a la ventana el sol las quemaba.
	sun.light_cull_mask&=~Hands.LAYER
	add_child(sun)
	set_hour(9.0)

# El sol sale por el este y se pone por el oeste; al final de la tarde se encienden las ventanas de la ciudad.
func set_hour(hour:float) -> void:
	var day:=clampf((hour-8.0)/10.0,0.0,1.0)
	var warm:=clampf(smoothstep(15.0,18.3,hour)+0.45*(1.0-smoothstep(8.0,10.0,hour)),0.0,1.0)
	var dusk:=smoothstep(16.5,18.8,hour)
	_sun.rotation_degrees=Vector3(-16-30*sin(PI*day),lerpf(62,-74,day),0)
	_sun.light_color=Color("fff0d8").lerp(Color("ffa869"),warm)
	_sun.light_energy=lerpf(1.1,0.75,dusk)
	var horizon:=Color("d3e3f0").lerp(Color("f4b585"),warm).lerp(Color("a5739a"),dusk*0.45)
	_sky.set_shader_parameter("top",Color("4a86cf").lerp(Color("35417c"),dusk))
	_sky.set_shader_parameter("horizon",horizon)
	_sky.set_shader_parameter("cloud",Color("ffffff").lerp(Color("ffc7a2"),warm).lerp(Color("b98aa6"),dusk*0.5))
	_sky.set_shader_parameter("sun_color",_sun.light_color)
	_sky.set_shader_parameter("sun_dir",_sun.basis.z)
	_sky.set_shader_parameter("drift",hour*0.35)
	_city.light(dusk,horizon)

# --- Mirar ---

# El ratón queda capturado solo mientras se juega: cualquier ventana abierta lo suelta.
func _process(_delta:float) -> void:
	_grab(not get_parent().occupied() and get_window().has_focus())

func _notification(what:int) -> void:
	if what in [NOTIFICATION_PAUSED,NOTIFICATION_EXIT_TREE]:_grab(false)

func _grab(on:bool) -> void:
	if on==_looking:return
	_looking=on
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE

func _input(event:InputEvent) -> void:
	if not _looking:return
	if event is InputEventMouseMotion:
		# Con más zoom el mismo gesto gira menos.
		var step:float=TURN*P.values.look*_camera.fov/65.0
		_turn(_yaw-event.relative.x*step,_pitch-event.relative.y*step)
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		get_parent().interact()
		get_viewport().set_input_as_handled()

func _turn(yaw:float,pitch:float) -> void:
	_yaw=wrapf(yaw,-PI,PI)
	_pitch=clampf(pitch,-1.35,1.35)
	_camera.rotation=Vector3(_pitch,_yaw,0)

func face(c:Vector2i) -> void:
	var gap:=_point(c)-_player.position
	_turn(atan2(-gap.x,-gap.z),-0.2)

# Hacia dónde mira Alex, en casillas.
func look_dir() -> Vector2:
	return Vector2(0,-1).rotated(-_yaw)

func set_zoom(value:float) -> void:
	_camera.fov=65.0-(value-1.7)*25.0

# --- Alex ---

func spot() -> Variant:
	return [_player.position,_yaw,_pitch]

func return_to(place:Variant) -> void:
	_player.position=place[0]
	_turn(place[1],place[2])
	_follow()

func _heading(v:Vector2) -> Vector2:
	return v.rotated(-_yaw)

func _follow(delta:=0.0) -> void:
	_look=_player.position if delta<=0.0 else _look.lerp(_player.position,1.0-exp(-25.0*delta))
	var sway:=0.0
	if P.values.motion:
		_stride+=_speed.length()*delta
		sway=sin(_stride*4.2)*0.022*minf(_speed.length()/WALK,1.0)
	_camera.position=_look+Vector3(0,EYES+sway,0)
	_show_level()
	_hands.follow(delta,_speed.length(),Vector2(_yaw,_pitch),_camera.fov,_alex.action)

# A quien Alex atraviesa al caminar no se le ve por dentro.
func _in_sight(holder:Node3D) -> bool:
	return super(holder) and Vector2(holder.position.x-_player.position.x,holder.position.z-_player.position.z).length()>0.5

func _show_level() -> void:
	var before:=_shown
	super()
	if before==_shown:return
	# La ciudad se mueve con el edificio: el piso de Alex siempre está en y=0.
	var middle:Vector2=Vector2(plan.base(_shown))+Vector2.ONE*(plan.span()/2.0-0.5)
	_city.position=Vector3(middle.x,-0.35-_shown*STOREY,middle.y)

func near(c:Vector2i) -> bool:
	return _close(c) and _aim(c)>0.6

func _faces(at:Vector3) -> bool:
	return look_dir().dot(Vector2(at.x-_player.position.x,at.z-_player.position.z).normalized())>0.8

func _lift_height() -> float:
	return TALL

# Cuánto apunta la mirada a una casilla, sin contar la altura: 1 es de frente.
func _aim(c:Vector2i) -> float:
	var gap:=Vector2(c)-where()
	return 1.0 if gap.length()<0.6 else look_dir().dot(gap.normalized())

func _close(c:Vector2i) -> bool:
	return where().distance_to(Vector2(c))<=ARM

# Hay que estar cerca y mirarlo. Entre la marca y el PC gana el que esté más al centro.
func reaches(c:Vector2i) -> bool:
	if not _close(c):return false
	if not _gear.has(c) and not _guest_at(c):return true
	if _aim(c)<AIM:return false
	for rival in [_target,plan.desk()]:
		if rival!=c and _close(rival) and _aim(rival)>_aim(c):return false
	return true

func _guest_at(c:Vector2i) -> bool:
	return is_instance_valid(_guest) and _cell(_guest.position)==c

func refresh() -> void:
	var view:=get_viewport().get_visible_rect().size
	var ready:bool=reaches(_target) and room()==plan.zone(_target)
	_cross.size=Vector2.ONE*(10 if ready else 6)
	_cross.position=view/2-_cross.size/2
	_cross.add_theme_stylebox_override("panel",UI.solid(UI.MINT if ready else Color("ffffffb0"),5))
	# En el PC ya aparece el botón «PC de Alex».
	_prompt.visible=ready and _target!=plan.desk() and _target!=plan.lift(maxi(_shown,0))
	if ready:
		var talk:=_guest_at(_target)
		_prompt.text=" %s  ·  %s "%[_marker.get_meta("key",""),("Talk" if talk else "Use") if P.values.en else ("Hablar" if talk else "Usar")]
		_prompt.reset_size()
		_prompt.position=view/2+Vector2(-_prompt.size.x/2,26)
	_marker.visible=not ready
	_place_marker(view)
	for alarm in _alarms.values():
		alarm.light_energy=0.8+sin(Time.get_ticks_msec()*0.006)*(0.5 if P.values.motion else 0.0)

# La marca se ve a través de las paredes; fuera de la vista se pega al borde más cercano.
func _place_marker(view:Vector2) -> void:
	var goal:=_point(_target)+Vector3(0,2.0,0)
	var side:=_camera.to_local(goal).x
	var at:=Vector2(-1,0) if _camera.is_position_behind(goal) else _camera.unproject_position(goal)
	var key:String=_marker.get_meta("key","")
	if at.x<40 or at.x>view.x-40:
		_marker.text=" %s › "%key if side>0 else " ‹ %s "%key
		at=Vector2(view.x-50 if side>0 else 50.0,view.y*0.45)
	else:_marker.text=" %s "%key
	_marker.reset_size()
	var bob:=sin(Time.get_ticks_msec()*0.005)*5.0 if P.values.motion else 0.0
	_marker.position=Vector2(at.x-_marker.size.x/2,clampf(at.y-_marker.size.y+bob,150,view.y-180))

# Aquí el «!» no se ve a través de las paredes: para eso está la marca.
func break_down(c:Vector2i) -> void:
	# Va por encima del mueble, y la luz por delante: dentro de un rack no se verían.
	var top:=1.3
	for mesh in _gear[c].find_children("*","MeshInstance3D",true,false):
		top=maxf(top,(mesh.get_parent().transform*mesh.transform*mesh.get_aabb()).end.y)
	super(c)
	_alarms[c].position.z=0.8
	for sign in _alarms[c].find_children("*","Label3D",true,false):
		sign.no_depth_test=false
		sign.pixel_size*=0.45
		sign.position=Vector3(0,minf(top+0.25,TALL-0.25)-1.5,-0.8)

func point_to(c:Vector2i,key:String) -> void:
	super(c,key)
	_marker.set_meta("key",key)

func hold(i:int) -> void:
	super(i)
	_hands.take(i)

func _hang_height(kind:String) -> float:
	if not kind.begins_with("w_"):return 0.0
	return 2.42 if kind.begins_with("w_reloj") else 1.55

# Cerca y sin una pared de por medio.
func sees(at:Vector3,person:Node3D) -> bool:
	if _camera.is_position_behind(at) or _camera.global_position.distance_to(at)>8.0 or not super(at,person):return false
	var ray:=PhysicsRayQueryParameters3D.create(_camera.global_position,at)
	var skip:Array[RID]=[_player.get_rid()]
	for holder in _people.values():
		for body in holder.find_children("*","StaticBody3D",false,false):skip.append(body.get_rid())
	ray.exclude=skip
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

# --- Sede ---

func build(new_plan) -> void:
	if plan==null or plan.company!=new_plan.company:_city.setup(new_plan.company)
	super(new_plan)
	face(plan.desk())

# Antes de repartir por pisos: techo, fachada y vidrios.
func _split_levels() -> void:
	_add_ceiling()
	_add_edges()
	for room in plan.firm().rooms.size():
		if plan.is_open(room):_add_room(room)
		else:_add_closed(room)
	super()

func _add_piece(asset:String,c:Vector2i,is_wall:bool) -> void:
	# Las salas cerradas las arman _add_edges y _add_closed.
	if not plan.is_open(plan.zone(c)):return
	if not is_wall:
		super(asset,c,false)
		return
	var along_x:=asset.ends_with("izq")
	var body:=_panel(_point(c),along_x,"ventana" if asset.begins_with("ventana") else "muro")
	# En la esquina cada panel cubre solo su lado.
	var half:=int(plan.firm().size_cells/2)
	if c==plan.center(plan.zone(c))+Vector2i(1-half,1-half):
		var model:Node3D=body.get_child(0)
		model.scale.x=0.57
		model.position=Vector3(0.215,0,0) if along_x else Vector3(0,0,0.215)

func _panel(at:Vector3,along_x:bool,kind:String) -> Node3D:
	var body:=StaticBody3D.new()
	_props.add_child(body)
	body.position=at
	body.add_child(Props.once("panel %s %s"%[kind,along_x],Props.panel.bind(not along_x,kind,TALL)))
	if kind not in ["dintel","poste","jamba"]:
		_block(at,Vector2(1.0,0.2) if along_x else Vector2(0.2,1.0))
		_hit(body,Vector3(1.0,TALL,0.2) if along_x else Vector3(0.2,TALL,1.0))
	return body

# Fachada donde termina el edificio y tabique en el borde de cada sala cerrada.
func _add_edges() -> void:
	var area:Vector2i=plan.size()
	var signed:={}
	for x in area.x:
		for y in area.y:
			var c:=Vector2i(x,y)
			if not plan.walkable(c):continue
			for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var beyond:Vector2i=c+step
				if plan.walkable(beyond):continue
				var at:=(_point(c)+_point(beyond))/2
				var along_x:bool=step.x==0
				var room:int=plan.zone(beyond)
				if room<0:
					# Ahí va el ascensor.
					var gap_x:int=c.x-plan.lift(plan.level(c)).x
					if not (step==Vector2i.UP and gap_x in [-1,0]):_panel(at,along_x,"fachada")
					continue
				var middle:Vector2i=plan.center(room)
				var gap:Vector2i=beyond-middle
				# Las hojas de la puerta van donde estará la entrada.
				var door:bool=step.x+step.y>0 and (gap.x if along_x else gap.y) in [-1,0]
				_panel(at,along_x,"puerta" if door else "cristal")
				var id:=[room,step]
				if not signed.has(id) and (c.x==middle.x if along_x else c.y==middle.y):
					signed[id]=true
					var board:=Props.notice(get_parent().title(room),("Opens on day %d" if P.values.en else "Abre el día %d")%plan.firm().days[room])
					_hang(board,at-Vector3(step.x,0,step.y)*0.06+Vector3(0,1.8,0)-(Vector3(0.5,0,0) if along_x else Vector3(0,0,0.5)),-step)

# Cuelga un cartel mirando hacia out.
func _hang(board:Node3D,at:Vector3,out:Vector2i) -> void:
	board.position=at
	board.rotation.y=atan2(out.x,out.y)
	_props.add_child(board)

# Lo que se ve detrás del vidrio: los muebles que tendrá la sala, con la luz casi apagada.
func _add_closed(room:int) -> void:
	for piece in plan.stored(room):
		var model:=Props.make(piece[0])
		model.position+=_point(piece[1])
		_props.add_child(model)
	_furnish(Decorado.of(plan,room),false)
	var half:=int(plan.firm().size_cells/2)
	var c:Vector2i=plan.center(room)
	# Postes donde se juntan dos vidrios. La sala ocupa todo menos el pasillo que la rodea.
	for x in [0.5-half,half-1.5]:
		for z in [0.5-half,half-1.5]:_panel(_point(c)+Vector3(x,0,z),true,"poste")
	_add_lamp(c,false)

func _add_lamp(c:Vector2i,on:bool) -> void:
	var fixture:=Props.once("plafón %s"%on,Props.lamp.bind(on))
	fixture.position=_point(c)+Vector3(0,TALL,0)
	_props.add_child(fixture)
	var lamp:=OmniLight3D.new()
	lamp.position=_point(c)+Vector3(0,TALL-0.85,0)
	lamp.light_color=Color("fff0d6") if on else Color("9fc0ff")
	lamp.light_energy=0.68 if on else 0.3
	# Reparte parejo: ilumina el piso sin quemar el techo.
	lamp.omni_attenuation=0.5
	lamp.omni_range=6.5
	# El reflejo del tubo revela el acabado de pisos y muebles.
	lamp.light_specular=0.4 if on else 0.0
	lamp.light_size=0.3
	# Bajo la lámpara las manos quedan a centímetros y se queman: llevan su propia luz.
	lamp.light_cull_mask&=~Hands.LAYER
	_props.add_child(lamp)

func _floor_kind(c:Vector2i) -> int:
	return super(c) if plan.walkable(c) else int(plan.firm().floor[plan.zone(c)])

# Dinteles sobre las dos entradas, letrero por fuera y luz de techo.
func _add_room(room:int) -> void:
	var half:=int(plan.firm().size_cells/2)
	var c:Vector2i=plan.center(room)
	for k in [-1,0]:
		_panel(_point(c+Vector2i(k,1-half)),true,"dintel")
		_panel(_point(c+Vector2i(1-half,k)),false,"dintel")
	for k in [-1.5,0.5]:
		_panel(_point(c)+Vector3(k,0,1-half),true,"jamba")
		_panel(_point(c)+Vector3(1-half,0,k),false,"jamba")
	var title:String=get_parent().title(room)
	var accent:=Color(TINTS[plan.firm().floor[room]])
	_hang(Props.plate(title,accent),_point(c+Vector2i(0,1-half))+Vector3(-0.5,2.43,-0.07),Vector2i.UP)
	_hang(Props.plate(title,accent),_point(c+Vector2i(1-half,0))+Vector3(-0.07,2.43,-0.5),Vector2i.LEFT)
	_add_lamp(c,true)
	for piece in Decorado.overhead(plan,room):
		var model:=Props.make(piece[0])
		model.position=Vector3(piece[1].x,TALL,piece[1].y)
		model.rotation.y=piece[2]
		_props.add_child(model)

func _add_ceiling() -> void:
	for level in plan.levels():
		var cells:=[]
		for x in plan.span():
			for y in plan.span():
				var c:Vector2i=plan.base(level)+Vector2i(x,y)
				if plan.zone(c)>=0:cells.append(c)
		_cover(cells,level)

func _cover(cells:Array,level:int) -> void:
	var many:=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.mesh=BoxMesh.new()
	many.mesh.size=Vector3(1,0.2,1)
	many.instance_count=cells.size()
	for i in cells.size():many.set_instance_transform(i,Transform3D(Basis.IDENTITY,_point(cells[i])+Vector3(0,TALL+0.1,0)))
	var material:=ShaderMaterial.new()
	material.shader=Floor
	material.set_shader_parameter("kind",8)
	material.set_shader_parameter("tint",Color("e6e8ee"))
	var node:=MultiMeshInstance3D.new()
	node.multimesh=many
	node.material_override=material
	node.set_meta("level",level)
	_props.add_child(node)

# A tamaño real.
func _person(holder:Node3D,id:int) -> Persona:
	var person:=super(holder,id)
	person.scale=Vector3.ONE*1.68
	if id>0:
		var body:=StaticBody3D.new()
		holder.add_child(body)
		_hit(body,Vector3(0.5,1.6,0.5))
	return person

# Si Alex ya está en el centro, quien llega se pone delante y no encima.
func bring(id:int,c:Vector2i) -> void:
	super(id,c)
	if _guest.position.distance_to(_player.position)>0.9:return
	for k in [0,1,-1,2,-2,3,-3,4]:
		var at:Vector3=_player.position+Vector3(0,0,-1.3).rotated(Vector3.UP,_yaw+k*PI/4)
		if _life._free(at):
			_guest.position=at
			return
