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
const WALK=123.0
const RUN=205.0
var plan
var _props:Node2D
var _player:=CharacterBody2D.new()
var _anim:=AnimatedSprite2D.new()
var _camera:=Camera2D.new()
var _marker:=Label.new()
var _facing:="sureste"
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
 set_zoom(P.values.zoom)
 add_child(_marker)
 _marker.add_theme_font_size_override("font_size",17)
 _marker.add_theme_color_override("font_color",UI.INK)
 _marker.add_theme_stylebox_override("normal",UI.box("active",6))
 _marker.z_index=10
 _marker.scale=Vector2(0.7,0.7)

# --- Sede ---

func build(new_plan,signs:Array) -> void:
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
 for room in signs.size():
  var sign:=Label.new()
  _props.add_child(sign)
  sign.position=_point(plan.center(room))+Vector2(-62,-120)
  sign.z_index=3
  sign.text=signs[room]
  sign.add_theme_color_override("font_outline_color",Color("141526"))
  sign.add_theme_constant_override("outline_size",5)
  if plan.staff(room)>0 and plan.is_open(room):_add_person(plan.staff(room),plan.staff_cell(room))
 put_player(plan.center(0))

func set_zoom(value:float) -> void:
 _camera.zoom=Vector2.ONE*value

# --- Alex ---

func put_player(c:Vector2i) -> void:
 _player.position=_point(c)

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
 _anim.play(action+"_"+_facing)

# Un paso de movimiento. Devuelve si Alex avanzó.
func walk(v:Vector2,running:bool,busy:bool) -> bool:
 var before:=_player.position
 if v!=Vector2.ZERO:_facing=("sur" if v.x+v.y>=0 else "nor")+("este" if v.x>=v.y else "oeste")
 pose("usar" if busy else ("caminar" if v!=Vector2.ZERO else "reposo"))
 _player.velocity=Vector2(v.x-v.y,(v.x+v.y)*0.5)*(RUN if running else WALK)
 _player.move_and_slide()
 if not plan.walkable($Piso.local_to_map(_player.position)):_player.position=before
 return _player.position.distance_to(before)>0.1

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
