extends Control
# Plano de la sede, girado igual que la cámara. Chico en la esquina, con el piso de Alex; grande (tecla M), con todos los pisos.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const HERE=Color("72f0cd")
const GOAL=Color("ffcb68")
const ROOM=Color("3b4a70")
const LOCKED=Color("1d2338")
const PATH=Color("6f7c9c")
var game
var big:=false
var _walls:=Control.new()
var _marks:=Control.new()
var _drawn:Variant=null
const CHORE=Color("8fc7ff")
const COFFEE=Color("d79a6b")

func setup(host,large:bool) -> void:
	game=host
	big=large
	for part in [_walls,_marks]:
		part.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(part)
	_walls.draw.connect(_draw_walls)
	_marks.draw.connect(_draw_marks)
	if not big:
		mouse_filter=Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND

func _process(_delta:float) -> void:
	if not is_visible_in_tree():return
	queue_redraw()
	_marks.queue_redraw()
	# Las paredes cambian con la sede y, en el chico, con el piso.
	var now:=[game.plan,_floor()]
	if _drawn!=now:
		_drawn=now
		_walls.queue_redraw()

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if big:game.close_terminal()
		else:game.open_map()
		accept_event()

# Piso de Alex.
func _floor() -> int:
	return maxi(0,game.level())

func _shows(level:int) -> bool:
	return level>=0 and (big or level==_floor())

# Recuadro de un piso, sin títulos ni leyenda. En el grande van de a tres por fila; cuatro pisos caben mejor de a dos.
func _area(level:int) -> Rect2:
	if not big:return Rect2(8,8,size.x-16,size.y-28)
	var many:int=game.plan.levels()
	var wide:=2 if many==4 else 3
	var rows:=ceili(many/float(wide))
	var row:=int(level/wide)
	var here:=mini(wide,many-row*wide)
	var cell:=Vector2((size.x-40)/float(wide),(size.y-122)/rows)
	var left:=(size.x-cell.x*here)/2
	return Rect2(Vector2(left+(level%wide)*cell.x,62+row*cell.y)+Vector2(8,26),cell-Vector2(16,32))

func _scale() -> float:
	var total:float=game.plan.span()*2
	return minf(_area(0).size.x/total,_area(0).size.y/(total*0.5))

# De casillas a píxeles del mapa. level evita dudas en los bordes de un piso.
func _at(c:Vector2,level:=-1) -> Vector2:
	var plan=game.plan
	if level<0:level=clampi(floori((c.x+0.5)/(plan.span()+plan.GAP)),0,plan.levels()-1)
	var d:Vector2=c-Vector2(plan.base(level))-Vector2.ONE*(plan.span()/2.0-0.5)
	return _area(level).get_center()+Vector2(d.x-d.y,(d.x+d.y)*0.5)*_scale()

func _block(from:Vector2,to:Vector2,color:Color,level:int,on:CanvasItem=self) -> void:
	on.draw_colored_polygon(PackedVector2Array([_at(from,level),_at(Vector2(to.x,from.y),level),_at(to,level),_at(Vector2(from.x,to.y),level)]),color)

func _text(at:Vector2,text:String,px:int,color:Color) -> void:
	var font:=UI.font("bold") if px>=16 else get_theme_default_font()
	var width:=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	_marks.draw_string_outline(font,at-Vector2(width/2,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,5,Color("10162a"))
	_marks.draw_string(font,at-Vector2(width/2,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _draw() -> void:
	if game==null:return
	var plan=game.plan
	var frame:=Rect2(Vector2.ZERO,size)
	if big:
		# Apaga la partida detrás del mapa.
		draw_rect(Rect2(-size*2,size*5),Color("080c18b8"))
		draw_style_box(UI.box("screen"),frame)
	else:draw_style_box(UI.solid(Color("10162ac8")),frame)
	var side:int=plan.firm().size_cells
	var here:int=game.world.room()
	for room in plan.firm().rooms.size():
		var level:int=plan.room_level(room)
		if not _shows(level):continue
		var corner:=Vector2(plan.center(room))-Vector2.ONE*int(side/2)-Vector2(0.5,0.5)
		_block(corner,corner+Vector2.ONE*side,PATH,level)
		var open:bool=plan.is_open(room)
		var color:=ROOM if open else LOCKED
		if room==here:color=Color("2b7f74")
		elif room==game.destination and not game.reviewing:color=Color("8a6a35")
		_block(corner+Vector2.ONE,corner+Vector2.ONE*(side-1),color,level)
# Paredes y, en el grande, muebles. Son cientos de piezas que no cambian: se dibujan solo al armar la sede.
func _draw_walls() -> void:
	if game==null or not "blocks" in game.world:return
	for block in game.world.blocks:
		var thin:bool=minf(block.size.x,block.size.y)<0.35 and maxf(block.size.x,block.size.y)>0.9
		if not big and not thin:continue
		var level:int=game.plan.level(Vector2i(block.get_center().round()))
		if not _shows(level):continue
		_block(block.position,block.end,Color("b9c8e6") if thin else Color(0.72,0.79,0.92,0.34),level,_walls)

# Lo que se mueve o parpadea va encima.
func _draw_marks() -> void:
	if game==null:return
	var plan=game.plan
	var here:int=game.world.room()
	if big and game.world.has_method("crowd"):
		for who in game.world.crowd():_marks.draw_circle(_at(who),3.6,Color("f7b0a3"))
	# Ascensor, café y tareas sin apuro.
	for level in plan.levels():
		if not _shows(level):continue
		var door:=_at(Vector2(plan.lift(level))-Vector2(0.5,0.5),level)
		var half:=Vector2(5,6) if big else Vector2(2.5,3)
		_marks.draw_rect(Rect2(door-half,half*2),UI.WHITE)
		_marks.draw_line(door-Vector2(0,half.y),door+Vector2(0,half.y),UI.INK,1.0)
	if _shows(plan.level(plan.coffee())):_dot(plan.coffee(),COFFEE)
	for task in game.routine.open_tasks():
		var spot:Vector2i=game.routine.cell_of(task)
		if _shows(plan.level(spot)):_dot(spot,CHORE)
	# Equipos con ticket abierto, con el color de su urgencia.
	for i in range(game.closed,game.queue.size()):
		var key:int=game.queue[i]
		if not game.shift.arrived(key):continue
		var ticket:Array=game.Tickets.CASES[key]
		if _shows(plan.room_level(ticket[0])):_dot(plan.item_cell(ticket[0],ticket[1]),game.shift.color(key))
	var pulse:=0.5+0.5*sin(Time.get_ticks_msec()*0.006) if P.values.motion else 0.5
	# El grande señala el destino aunque esté en otro piso; el chico, el ascensor.
	var target:=_at(game.goal if big else game.origin)
	_marks.draw_arc(target,(9.0 if big else 4.5)+pulse*(4.0 if big else 2.0),0,TAU,20,GOAL,3.0 if big else 1.5,true)
	var me:=_at(game.world.where())
	# En primera persona un cono indica hacia dónde mira Alex.
	if game.world.has_method("look_dir"):
		var here_at:Vector2=game.world.where()
		var far:Vector2=game.world.look_dir()*(2.2 if big else 3.2)
		_marks.draw_colored_polygon(PackedVector2Array([me,_at(here_at+far.rotated(-0.45)),_at(here_at+far.rotated(0.45))]),Color(HERE,0.45))
	_marks.draw_circle(me,8.0 if big else 4.5,UI.INK)
	_marks.draw_circle(me,6.0 if big else 3.2,HERE)
	if not big:
		_text(Vector2(size.x/2,size.y-7),"%s  ·  %s"%[game.title(here) if here>=0 else "",P.key(15)],12,UI.WHITE)
		return
	for room in plan.firm().rooms.size():
		var at:=_at(plan.center(room))
		var open:bool=plan.is_open(room)
		_text(at+Vector2(0,20 if open else 2),game.title(room),15,HERE if room==here else (UI.WHITE if open else Color("8a95b0")))
		if not open:_text(at+Vector2(0,16),game.tx("Abre el día %d","Opens on day %d")%plan.firm().days[room],12,Color("8a95b0"))
	for level in plan.levels():
		var box:=_area(level)
		_text(Vector2(box.get_center().x,box.position.y-6),game.routine.floor_name(level),16,HERE if level==_floor() else UI.GOLD)
	var head:String=game.tx("%s   ·   Día %d/5   ·   Ciclo %d   ·   %s CLP al mes","%s   ·   Day %d/5   ·   Cycle %d   ·   %s CLP a month")%[plan.firm().name,game.day,game.cycle+1,game.performance.money(game.salary)]
	_text(Vector2(size.x/2,38),head,18,HERE)
	_legend()
	_text(Vector2(size.x/2,size.y-14),game.tx("%s o Esc para cerrar","%s or Esc to close")%P.key(15),14,Color("b4c4df"))

func _dot(c:Vector2i,color:Color) -> void:
	_marks.draw_circle(_at(c),7.0 if big else 3.6,UI.INK)
	_marks.draw_circle(_at(c),5.5 if big else 2.7,color)

func _legend() -> void:
	var items:=[[HERE,"Alex"],[GOAL,game.tx("Destino","Goal")],[Color("f7b0a3"),game.tx("Compañeros","Coworkers")],[game.shift.COLORS[0],game.tx("Ticket urgente","Urgent ticket")],
		[game.shift.COLORS[1],game.tx("Alto","High")],[game.shift.COLORS[2],"Normal"],[CHORE,game.tx("Tarea sin apuro","No-rush task")],[COFFEE,game.tx("Café","Coffee")],[UI.WHITE,game.tx("Ascensor","Elevator")]]
	var font:=get_theme_default_font()
	var wide:=0.0
	for item in items:wide+=font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+34
	var x:=(size.x-wide)/2
	for item in items:
		_marks.draw_circle(Vector2(x+6,size.y-43),5,item[0])
		_marks.draw_string(font,Vector2(x+16,size.y-38),item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("d5def0"))
		x+=font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+34
