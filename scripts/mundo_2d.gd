extends Node2D
# Dibuja la sede y mueve a Alex. No conoce tickets, puntos ni plazos.
# carrera.gd solo usa las funciones de este archivo sin guion bajo y siempre en casillas,
# así que otro mundo con las mismas funciones puede reemplazarlo.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Equipment=preload("res://scripts/equipo.gd")
const BASE="res://assets/oficina/"
const PERSONAS=preload("res://scripts/plano.gd").PEOPLE
const REACH=55.0
const WALK=134.0
const RUN=224.0
const PUSH=1216.0
const BRAKE=1536.0
var plan
var _props:Node2D
var _player:=CharacterBody2D.new()
var _anim:=AnimatedSprite2D.new()
var _camera:=Camera2D.new()
var _marker:=Label.new()
var _facing:="sureste"
var _speed:=Vector2.ZERO
var _target:=Vector2i.ZERO
var _gear:Dictionary={}
var _people:Dictionary={}
var _walls:Array[Sprite2D]=[]
var _furniture:Array[Sprite2D]=[]
var _guest:AnimatedSprite2D
var _guest_home:=Vector2.ZERO

func _ready() -> void:
 $Objetos.add_child(_player)
 _hit(_player,Vector2(12,6))
 _player.add_child(_anim)
 _anim.position.y=-20
 _anim.sprite_frames=load(BASE+PERSONAS[0]+".tres")
 _player.add_child(_camera)
 _camera.position_smoothing_enabled=true
 _camera.position_smoothing_speed=9.0
 set_zoom(P.values.zoom)
 add_child(_marker)
 _marker.add_theme_font_size_override("font_size",17)
 _marker.add_theme_color_override("font_color",UI.INK)
 _marker.add_theme_stylebox_override("normal",UI.box("active",6))
 _marker.z_index=10
 _marker.scale=Vector2(0.7,0.7)

# --- Sede ---

func build(new_plan) -> void:
 plan=new_plan
 _gear.clear()
 _people.clear()
 _walls.clear()
 _furniture.clear()
 _guest=null
 if is_instance_valid(_props):
  $Objetos.remove_child(_props)
  _props.queue_free()
 _props=Node2D.new()
 _props.y_sort_enabled=true
 $Objetos.add_child(_props)
 $Piso.clear()
 var area:Vector2i=plan.size()
 for x in area.x:
  for y in area.y:
   var c:=Vector2i(x,y)
   if plan.zone(c)<0:continue
   var tile:int=plan.floor_kind(c)
   $Piso.set_cell(c,0,Vector2i(tile%4,int(tile/4)))
 for piece in plan.pieces():_add_piece(piece[0],piece[1],piece[2])
 for room in plan.firm().rooms.size():
  if plan.staff(room)>0 and plan.is_open(room):_add_person(plan.staff(room),plan.staff_cell(room))
 # El ascensor, en la orilla de atrás de cada piso.
 for level in plan.levels():
  for x in [-1,0]:_add_piece("puerta",plan.lift(level)+Vector2i(x,-1),false)
 put_player(plan.center(0))

func near(c:Vector2i) -> bool:
 return reaches(c)

func neighbor() -> int:
 for id in _people:
  if _people[id]!=_guest and _people[id].position.distance_to(_player.position)<62:return id
 return -1

func attend(_id:int,_gesture:="hablar") -> void:
 pass

# El dibujo 2D no cambia con la hora.
func set_hour(_hour:float) -> void:
 pass

func set_zoom(value:float) -> void:
 _camera.zoom=Vector2.ONE*value

# --- Alex ---

func put_player(c:Vector2i) -> void:
 _player.position=_point(c)
 _camera.reset_smoothing()

# Posición exacta, para volver al mismo punto después de reconstruir.
func spot() -> Variant:
 return _player.position

func return_to(place:Variant) -> void:
 _player.position=place

func room() -> int:
 return plan.zone($Piso.local_to_map(_player.position))

func reaches(c:Vector2i) -> bool:
 return _player.position.distance_to(_point(c))<=REACH

func meters(c:Vector2i) -> int:
 return int(_player.position.distance_to(_point(c))/32)

func pose(action:String) -> void:
 if action=="teclear":_speed=Vector2.ZERO
 _anim.play(action+"_"+_facing)

# v llega en direcciones de pantalla: arriba es arriba. En casillas eso es una diagonal.
func _heading(v:Vector2) -> Vector2:
 return Vector2(v.x+v.y,v.y-v.x)*0.70711

# Los dibujos solo miran en diagonal: al ir recto se conserva el último lado.
func _face(v:Vector2) -> void:
 var south:=_facing.begins_with("sur") if absf(v.y)<0.1 else v.y>0
 var east:=_facing.ends_with("este") and not _facing.ends_with("oeste") if absf(v.x)<0.1 else v.x>0
 _facing=("sur" if south else "nor")+("este" if east else "oeste")

# Un paso de movimiento. Devuelve si Alex avanzó.
func walk(v:Vector2,running:bool,busy:bool) -> bool:
 var before:=_player.position
 if v!=Vector2.ZERO:_face(v)
 _anim.speed_scale=1.5 if running else 1.0
 pose("usar" if busy else ("caminar" if v!=Vector2.ZERO else "reposo"))
 var goal:=_heading(v)*(RUN if running else WALK)
 _speed=_speed.move_toward(goal,(BRAKE if v==Vector2.ZERO else PUSH)*get_physics_process_delta_time())
 _player.velocity=Vector2(_speed.x-_speed.y,(_speed.x+_speed.y)*0.5)
 _player.move_and_slide()
 if not plan.walkable($Piso.local_to_map(_player.position)):_slide(before)
 return _player.position.distance_to(before)>0.3

# Junto a una sala cerrada sigue avanzando por el eje que esté libre.
func _slide(before:Vector2) -> void:
 var d:=_player.position-before
 var along:=Vector2(d.x/2+d.y,d.y-d.x/2)
 for option in [Vector2(along.x,along.x/2),Vector2(-along.y,along.y/2)]:
  if plan.walkable($Piso.local_to_map(before+option)):
   _player.position=before+option
   return
 _player.position=before

# Casilla con decimales, para el mapa.
func where() -> Vector2:
 var d:=_player.position-_point(Vector2i.ZERO)
 return Vector2(d.x/64+d.y/32,d.y/32-d.x/64)

# Transparenta lo que tapa a Alex y mueve la marca de destino.
func refresh() -> void:
 for wall in _walls:
  var gap:=wall.global_position-_player.global_position
  wall.modulate.a=0.22 if absf(gap.x)<46 and gap.y>=0 and gap.y<95 else 0.82
 for object in _furniture:
  var offset:=object.global_position-_player.global_position
  object.modulate.a=0.32 if absf(offset.x)<34 and offset.y>=0 and offset.y<56 else 1.0
 var goal:=_point(_target)
 var y:=goal.y-88.0
 if absf(goal.x-_player.position.x)<38 and absf(goal.y-_player.position.y)<72:
  y=minf(y,_player.position.y-78.0)
 var bob:=sin(Time.get_ticks_msec()*0.005)*3.0 if P.values.motion else 0.0
 _marker.position=Vector2(goal.x-_marker.size.x*_marker.scale.x/2.0,y+bob)

func point_to(c:Vector2i,key:String) -> void:
 _target=c
 _marker.text=" "+key+" "
 _marker.position=_point(c)-Vector2(16,88)

# --- Equipos y personas ---

func break_down(c:Vector2i) -> void:
 _gear[c].break_down()

func suspend_alarm(c:Vector2i) -> void:
 _gear[c].suspend_alarm()

func reject(c:Vector2i) -> void:
 _gear[c].reject()

func restore(c:Vector2i) -> void:
 _gear[c].restore()

func has_person(id:int) -> bool:
 return _people.has(id)

func bring(id:int,c:Vector2i) -> void:
 send_back()
 _guest=_people[id]
 _guest_home=_guest.position
 _guest.position=_point(c)-Vector2(0,20)

func send_back() -> void:
 if is_instance_valid(_guest):_guest.position=_guest_home
 _guest=null

# --- Interno ---

func _point(c:Vector2i) -> Vector2:
 return $Piso.map_to_local(c)

func _hit(body:PhysicsBody2D,area:Vector2) -> void:
 var shape:=CollisionShape2D.new()
 shape.shape=RectangleShape2D.new()
 shape.shape.size=area
 body.add_child(shape)

func _add_piece(asset:String,c:Vector2i,is_wall:bool) -> void:
 var body:=StaticBody2D.new()
 _props.add_child(body)
 body.position=_point(c)
 var sprite:=Equipment.new()
 sprite.configure(asset)
 body.add_child(sprite)
 _hit(body,Vector2(34,14))
 _gear[c]=sprite
 if is_wall:_walls.append(sprite)
 else:_furniture.append(sprite)

func _add_person(id:int,c:Vector2i) -> void:
 var person:=AnimatedSprite2D.new()
 _props.add_child(person)
 _people[id]=person
 person.position=_point(c)-Vector2(0,20)
 person.sprite_frames=load(BASE+PERSONAS[id]+".tres")
 person.play("reposo_suroeste")
