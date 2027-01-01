extends Node
# Vida de la oficina: cada persona trabaja sentada, camina, va por agua y conversa con quien encuentra.
# No cambia reglas ni tickets. A quien espera a Alex (el invitado del mundo) no lo toca.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Talk=preload("res://scripts/charlas.gd")
const Decorado=preload("res://scripts/decorado.gd")
const NAMES=preload("res://scripts/diagnostico.gd").NAMES
# Puntos de la cuadrícula por casilla.
const FINE=2
const PACE=1.25
const PAIRS=5
# Qué se hace delante de cada mueble.
const VISITS={"d_agua":"beber","d_maquina":"usar","d_gabinete":"usar","d_archivador":"usar","d_atril":"mirar","d_estante":"usar","d_tv":"mirar","d_mesita":"beber","d_carro":"usar","d_barra":"beber","d_nevera":"usar","d_impresora":"usar","d_librero":"mirar","d_arcade":"usar","d_futbolin":"usar","d_bistro":"beber","d_sofa":"sofa","d_butaca":"sofa","d_expo":"mirar","d_torre":"usar"}
var world
var folk:={}
var _grid:AStarGrid2D
var _spots:=[]
var _talks:=[]
var _bubbles:={}
var _dice:=RandomNumberGenerator.new()
var _last_talk:=-1

func setup(host) -> void:
	world=host
	# Después de mover la cámara, para que los globos no vayan un cuadro atrás.
	process_priority=50
	_dice.randomize()

func reset() -> void:
	for bubble in _bubbles.values():bubble.queue_free()
	_bubbles.clear()
	folk.clear()
	_talks.clear()
	_spots.clear()
	_grid=null

# Arma la cuadrícula de paso con todo lo que el mundo ya puso.
func begin() -> void:
	var plan=world.plan
	var area:Vector2i=plan.size()
	_grid=AStarGrid2D.new()
	_grid.region=Rect2i(-1,-1,area.x*FINE+1,area.y*FINE+1)
	_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for x in range(-1,area.x*FINE):
		for y in range(-1,area.y*FINE):
			if not plan.walkable(Vector2i((Vector2(x,y)/FINE).round())):_grid.set_point_solid(Vector2i(x,y))
	for block in world.blocks:
		var wide:Rect2=block.grow(0.2)
		var from:=Vector2i((wide.position*FINE).ceil())
		var to:=Vector2i((wide.end*FINE).floor())
		_grid.fill_solid_region(Rect2i(from,to-from+Vector2i.ONE).intersection(_grid.region))
	var guests:Array=plan.extras()
	for room in plan.firm().rooms.size():
		if not plan.is_open(room):continue
		var seats:=[]
		for piece in Decorado.of(plan,room):
			var kind:String=piece[0].get_slice(":",0)
			var at:=Vector3(piece[1].x,0,piece[1].y)
			if kind=="d_silla" and room!=0:seats.append([at,piece[2]])
			elif VISITS.has(kind):
				var out:=Vector3(sin(piece[2]),0,cos(piece[2]))
				var front:Vector3=at+out*(piece[3].y/2+0.5)
				if _free(front):_spots.append([front,piece[2]+PI,VISITS[kind],room])
		for id in [plan.staff(room)]+guests.filter(func(e):return e[1]==room).map(func(e):return e[0]):
			if id>0 and world.has_person(id):_enroll(id,room,seats)

func _enroll(id:int,room:int,seats:Array) -> void:
	var node:Node3D=world._people[id]
	var someone:={"id":id,"node":node,"person":node.get_node("Persona"),"home":node.position,"seat":null,"room":room,"state":"idle","wait":_dice.randf_range(2.0,14.0),"path":[],"next":"","mate":null,"held":false,"stuck":0.0,"hello":_dice.randf_range(0.0,8.0),"turn":0.0,"wave":0.0}
	if not seats.is_empty():
		seats.sort_custom(func(a,b):return a[0].distance_to(node.position)<b[0].distance_to(node.position))
		someone.seat=seats.pop_front()
	folk[id]=someone
	if node!=world._guest and someone.seat!=null and _dice.randf()<0.65:_sit(someone)

func _process(delta:float) -> void:
	if world.plan==null:return
	if _grid==null:begin()
	for someone in folk.values():_live(someone,delta)
	for talk in _talks.duplicate():_converse(talk,delta)
	_place_bubbles(delta)

# Una persona pedida por un ticket deja lo que hacía y vuelve a su lugar antes de que el mundo la mueva.
func summon(id:int) -> void:
	if _grid==null:begin()
	if not folk.has(id):return
	var someone:Dictionary=folk[id]
	_drop(someone)
	_stand(someone)
	someone.node.position=someone.home

# Alex le habla: se detiene y lo mira hasta que termine la conversación.
func attend(id:int,gesture:="hablar") -> void:
	if _grid==null:begin()
	for someone in folk.values():
		if someone.id==id:
			if someone.state!="chat":_drop(someone)
			someone.state="chat"
			someone.wave=0.0
			someone.person.act(gesture)
		elif someone.state=="chat":
			someone.state="idle"
			someone.wait=_dice.randf_range(3.0,7.0)
			someone.person.gaze=NAN
			someone.person.act("teclear" if someone.person.seated else "reposo")

# --- Una persona ---

func _live(someone:Dictionary,delta:float) -> void:
	var node:Node3D=someone.node
	var person=someone.person
	var near:float=node.position.distance_to(world._player.position)
	someone.hello-=delta
	if node==world._guest:
		if someone.state!="guest":
			_drop(someone)
			_stand(someone)
			someone.state="guest"
		if near<2.6:person.turn_to(node.position,world._player.position)
		else:person.heading=0.0
		person.act("hablar" if near<1.9 and _busy() else "reposo")
		return
	if someone.state=="guest":
		someone.state="idle"
		someone.wait=_dice.randf_range(2.0,5.0)
	if someone.state=="walk":
		_step(someone,delta)
		return
	if someone.state=="talk":return
	if someone.state=="chat":
		var toward:=_angle(node.position,world._player.position)
		person.gaze=toward
		if not person.seated:person.heading=toward
		return
	if someone.wave>0:
		someone.wave-=delta
		if someone.wave<=0:person.act("teclear" if person.seated else "reposo")
		return
	# Saluda a Alex cuando pasa cerca.
	if near<2.3:
		person.gaze=_angle(node.position,world._player.position)
		if someone.hello<=0 and near<1.9 and not _busy():
			someone.hello=_dice.randf_range(40.0,70.0)
			_say(someone,_line(Talk.HELLOS[_dice.randi()%Talk.HELLOS.size()]),2.4)
			# Lo que lleve en la mano sigue ahí: saluda solo con las manos libres.
			if person.action in ["reposo","teclear"]:
				person.act("saludar")
				someone.wave=1.8
	else:person.gaze=NAN
	if someone.held:return
	someone.wait-=delta
	if someone.wait<=0 and P.values.motion:_decide(someone)

func _decide(someone:Dictionary) -> void:
	var luck:=_dice.randf()
	someone.wait=_dice.randf_range(4.0,9.0)
	if luck<0.55 and _talks.size()+folk.values().filter(func(f):return f.next=="talk").size()<PAIRS:
		var others:=folk.values().filter(func(f):return f!=someone and f.state=="idle" and not f.held and f.node!=world._guest and f.node.position.distance_to(someone.node.position)<24.0)
		others.sort_custom(func(a,b):return a.node.position.distance_to(someone.node.position)<b.node.position.distance_to(someone.node.position))
		if not others.is_empty():
			var mate:Dictionary=others[_dice.randi()%mini(3,others.size())]
			var best:Variant=null
			for k in 8:
				var at:Vector3=mate.node.position+Vector3(sin(k*TAU/8),0,cos(k*TAU/8))*1.05
				if _free(at) and world.plan.zone(_cell(at))==world.plan.zone(_cell(mate.node.position)) and (best==null or at.distance_to(someone.node.position)<best.distance_to(someone.node.position)):best=at
			if best!=null and _go(someone,best,"talk"):
				someone.mate=mate
				mate.held=true
				return
	if luck<0.8:
		var near:=_spots.filter(func(s):return s[0].distance_to(someone.home)<14.0 and not folk.values().any(func(f):return f!=someone and f.node.position.distance_to(s[0])<0.8))
		if not near.is_empty():
			var spot:Array=near[_dice.randi()%near.size()]
			if _go(someone,spot[0],spot[2]):
				someone.turn=spot[1]
				return
	if someone.seat!=null:_go(someone,someone.seat[0],"sit")
	else:_go(someone,someone.home,"home")

func _go(someone:Dictionary,goal:Vector3,next:String) -> bool:
	var from:=_open_point(someone.node.position)
	var to:=_open_point(goal)
	if from.x==-99 or to.x==-99:return false
	var route:=_grid.get_id_path(from,to)
	if route.is_empty():return false
	_stand(someone)
	someone.path=route.map(func(p):return Vector3(p.x,0,p.y)/FINE)
	someone.next=next
	someone.state="walk"
	someone.stuck=0.0
	return true

func _step(someone:Dictionary,delta:float) -> void:
	var node:Node3D=someone.node
	var person=someone.person
	if someone.next=="talk" and someone.mate.state!="idle":
		_drop(someone)
		return
	if someone.path.is_empty():
		_arrive(someone)
		return
	var goal:Vector3=someone.path[0]
	var gap:=goal-node.position
	# Cede el paso a Alex; si no se mueve, busca otro camino.
	var ahead:Vector3=world._player.position-node.position
	if ahead.length()<0.85 and ahead.normalized().dot(gap.normalized())>0.2:
		person.act("reposo")
		person.gaze=atan2(ahead.x,ahead.z)
		someone.stuck+=delta
		if someone.stuck>1.4:_detour(someone)
		return
	person.gaze=NAN
	person.act("caminar")
	person.speed_scale=0.72
	person.heading=atan2(gap.x,gap.z)
	node.position=node.position.move_toward(goal,PACE*delta)
	if node.position.distance_to(goal)<0.04:someone.path.pop_front()

func _detour(someone:Dictionary) -> void:
	var middle:=_id(world._player.position)
	var closed:=[]
	for x in range(-1,2):
		for y in range(-1,2):
			var p:=middle+Vector2i(x,y)
			if _grid.is_in_boundsv(p) and not _grid.is_point_solid(p):
				_grid.set_point_solid(p)
				closed.append(p)
	if not _go(someone,someone.path[-1],someone.next):someone.stuck=0.0
	for p in closed:_grid.set_point_solid(p,false)

func _arrive(someone:Dictionary) -> void:
	var person=someone.person
	var next:String=someone.next
	someone.state="idle"
	someone.next=""
	person.act("reposo")
	match next:
		"talk":
			var mate:Dictionary=someone.mate
			_talks.append({"a":someone,"b":mate,"lines":Talk.TALKS[_topic()],"at":-1,"time":0.0})
			someone.state="talk"
			mate.state="talk"
		"sit":_sit(someone)
		"sofa":
			# El asiento queda detrás del punto donde se detuvo.
			someone.node.position-=Vector3(sin(someone.turn+PI),0,cos(someone.turn+PI))*0.86
			person.heading=someone.turn+PI
			person.rotation.y=person.heading
			person.position.y=person.seat_lift(0.47)
			person.seated=true
			person.act("reposo")
			someone.wait=_dice.randf_range(10.0,22.0)
		"home":
			someone.node.position=someone.home
			person.heading=0.0
			someone.wait=_dice.randf_range(6.0,14.0)
		_:
			person.heading=someone.turn
			person.act(next if next!="mirar" else "reposo")
			if next=="beber":person.hold(load("res://scripts/herramientas_3d.gd").cup_of_water())
			someone.wait=_dice.randf_range(4.0,8.0)

func _topic() -> int:
	var pick:=_dice.randi()%Talk.TALKS.size()
	if pick==_last_talk:pick=(pick+1)%Talk.TALKS.size()
	_last_talk=pick
	return pick

func _sit(someone:Dictionary) -> void:
	var person=someone.person
	someone.node.position=someone.seat[0]
	person.heading=someone.seat[1]
	person.rotation.y=someone.seat[1]
	# El asiento está a medio metro: sube a la persona hasta apoyar los muslos.
	person.position.y=person.seat_lift(0.5)
	person.seated=true
	person.act("teclear")
	someone.wait=_dice.randf_range(14.0,34.0)

func _stand(someone:Dictionary) -> void:
	var person=someone.person
	person.hold(null)
	person.gaze=NAN
	person.act("reposo")
	if not person.seated:return
	person.seated=false
	person.position.y=0.0
	var out:=_open_point(someone.node.position)
	if out.x!=-99:someone.node.position=Vector3(out.x,0,out.y)/FINE

# Corta caminata y charla, y suelta a quien la esperaba.
func _drop(someone:Dictionary) -> void:
	_hush(someone)
	for talk in _talks.duplicate():
		if someone in [talk.a,talk.b]:_finish(talk)
	if someone.mate!=null:
		someone.mate.held=false
		someone.mate=null
	# Si alguien venía a hablar con esta persona, _step lo nota porque ya no está libre.
	someone.held=false
	someone.path=[]
	someone.next=""
	someone.state="idle"
	someone.wait=_dice.randf_range(1.5,4.0)
	someone.person.act("teclear" if someone.person.seated else "reposo")

# --- Conversar ---

func _converse(talk:Dictionary,delta:float) -> void:
	var a:Dictionary=talk.a
	var b:Dictionary=talk.b
	for pair in [[a,b],[b,a]]:
		var me:Dictionary=pair[0]
		var toward:=_angle(me.node.position,pair[1].node.position)
		me.person.gaze=toward
		if not me.person.seated:me.person.heading=toward
	talk.time-=delta
	if talk.time>0:return
	talk.at+=1
	if talk.at>=talk.lines.size():
		_finish(talk)
		return
	var speaker:Dictionary=a if talk.at%2==0 else b
	var listener:Dictionary=b if talk.at%2==0 else a
	var text:=_line(talk.lines[talk.at])
	talk.time=1.5+text.length()*0.055
	speaker.person.act("hablar")
	listener.person.act("escuchar")
	_hush(listener)
	_say(speaker,text,talk.time-0.15)

func _finish(talk:Dictionary) -> void:
	_talks.erase(talk)
	for someone in [talk.a,talk.b]:
		_hush(someone)
		someone.state="idle"
		someone.held=false
		someone.mate=null
		someone.person.gaze=NAN
		someone.person.act("teclear" if someone.person.seated else "reposo")
		someone.wait=_dice.randf_range(2.0,6.0) if someone==talk.a else _dice.randf_range(5.0,12.0)

func _line(pair:Array) -> String:
	return pair[1] if P.values.en else pair[0]

# --- Globos ---

func _say(someone:Dictionary,text:String,seconds:float) -> void:
	_hush(someone)
	var bubble:=PanelContainer.new()
	bubble.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var paper:=UI.card(Color("f7f1e3f2"),8,10,Color("2b2d45"))
	paper.content_margin_left=12
	paper.content_margin_right=12
	paper.set_border_width_all(2)
	bubble.add_theme_stylebox_override("panel",paper)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",0)
	bubble.add_child(column)
	UI.text(column,NAMES[someone.id],13,Color("1f6a53"),"bold")
	var words:=UI.text(column,text,16,Color("2b2d45"))
	if text.length()>30:
		words.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size.x=230
	var tail:=Polygon2D.new()
	tail.name="Cola"
	tail.polygon=PackedVector2Array([Vector2(-8,-2),Vector2(8,-2),Vector2(0,11)])
	tail.color=Color("f7f1e3")
	bubble.add_child(tail)
	bubble.hide()
	world._overlay.add_child(bubble)
	bubble.set_meta("left",seconds)
	_bubbles[someone.id]=bubble

func _hush(someone:Dictionary) -> void:
	if not _bubbles.has(someone.id):return
	_bubbles[someone.id].queue_free()
	_bubbles.erase(someone.id)

func _place_bubbles(delta:float) -> void:
	var view:Vector2=world.get_viewport().get_visible_rect().size
	for id in _bubbles.keys():
		var someone:Dictionary=folk[id]
		var bubble:PanelContainer=_bubbles[id]
		bubble.set_meta("left",bubble.get_meta("left")-delta)
		if bubble.get_meta("left")<=0:
			_hush(someone)
			continue
		var person=someone.person
		var top:Vector3=person.global_position+Vector3(0,person.scale.y*1.16,0)
		bubble.visible=not _busy() and world.sees(top,person)
		if not bubble.visible:continue
		bubble.reset_size()
		var at:Vector2=world._camera.unproject_position(top)
		bubble.position=Vector2(clampf(at.x-bubble.size.x/2,8,view.x-bubble.size.x-8),clampf(at.y-bubble.size.y-14,8,view.y-250)).round()
		bubble.get_node("Cola").position=Vector2(clampf(at.x-bubble.position.x,18,bubble.size.x-18),bubble.size.y)

func _busy() -> bool:
	var host:Node=world.get_parent()
	return host.has_method("occupied") and host.occupied()

# --- Cuadrícula ---

func _angle(from:Vector3,to:Vector3) -> float:
	return atan2(to.x-from.x,to.z-from.z)

func _cell(at:Vector3) -> Vector2i:
	return Vector2i(roundi(at.x),roundi(at.z))

func _id(at:Vector3) -> Vector2i:
	return Vector2i(roundi(at.x*FINE),roundi(at.z*FINE))

func _free(at:Vector3) -> bool:
	var p:=_id(at)
	return _grid.is_in_boundsv(p) and not _grid.is_point_solid(p)

# El punto libre más cercano, o (-99,-99) si no hay ninguno al lado.
func _open_point(at:Vector3) -> Vector2i:
	var middle:=_id(at)
	var best:=Vector2i(-99,-99)
	var far:=99.0
	for x in range(-3,4):
		for y in range(-3,4):
			var p:=middle+Vector2i(x,y)
			if not _grid.is_in_boundsv(p) or _grid.is_point_solid(p):continue
			var d:=(Vector2(p)/FINE).distance_to(Vector2(at.x,at.z))
			if d<far:
				far=d
				best=p
	return best
