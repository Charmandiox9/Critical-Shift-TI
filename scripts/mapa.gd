extends Control
# Plano de la sede, girado igual que la cámara. Chico en la esquina o grande con nombres (tecla M).
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const HERE=Color("72f0cd")
const GOAL=Color("ffcb68")
const ROOM=Color("3b4a70")
const LOCKED=Color("1d2338")
const PATH=Color("6f7c9c")
var game
var big:=false

func setup(host,large:bool) -> void:
	game=host
	big=large
	if not big:
		mouse_filter=Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND

func _process(_delta:float) -> void:
	if is_visible_in_tree():queue_redraw()

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if big:game.close_terminal()
		else:game.open_map()
		accept_event()

# Área donde cabe la planta, sin títulos ni leyenda.
func _area() -> Rect2:
	return Rect2(28,64,size.x-56,size.y-120) if big else Rect2(8,8,size.x-16,size.y-28)

func _scale() -> float:
	var span:Vector2i=game.plan.size()
	var total:=float(span.x+span.y)
	return minf(_area().size.x/total,_area().size.y/(total*0.5))

# De casillas a píxeles del mapa.
func _at(c:Vector2) -> Vector2:
	var span:Vector2i=game.plan.size()
	var middle:=Vector2(span)/2.0-Vector2(0.5,0.5)
	var d:=c-middle
	return _area().get_center()+Vector2(d.x-d.y,(d.x+d.y)*0.5)*_scale()

func _block(from:Vector2,to:Vector2,color:Color) -> void:
	draw_colored_polygon(PackedVector2Array([_at(from),_at(Vector2(to.x,from.y)),_at(to),_at(Vector2(from.x,to.y))]),color)

func _text(at:Vector2,text:String,px:int,color:Color) -> void:
	var font:=UI.font("bold") if px>=16 else get_theme_default_font()
	var width:=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	draw_string_outline(font,at-Vector2(width/2,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,5,Color("10162a"))
	draw_string(font,at-Vector2(width/2,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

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
		var corner:=Vector2(plan.center(room))-Vector2.ONE*int(side/2)-Vector2(0.5,0.5)
		_block(corner,corner+Vector2.ONE*side,PATH)
		var open:bool=plan.is_open(room)
		var color:=ROOM if open else LOCKED
		if room==here:color=Color("2b7f74")
		elif room==game.destination and not game.reviewing:color=Color("8a6a35")
		_block(corner+Vector2.ONE,corner+Vector2.ONE*(side-1),color)
	# Equipos con ticket abierto, con el color de su urgencia.
	for i in range(game.closed,game.queue.size()):
		var key:int=game.queue[i]
		if not game.shift.arrived(key):continue
		var ticket:Array=game.Tickets.CASES[key]
		draw_circle(_at(plan.item_cell(ticket[0],ticket[1])),6.0 if big else 2.5,game.shift.color(key))
	var pulse:=0.5+0.5*sin(Time.get_ticks_msec()*0.006) if P.values.motion else 0.5
	var target:=_at(game.origin)
	draw_arc(target,(9.0 if big else 4.5)+pulse*(4.0 if big else 2.0),0,TAU,20,GOAL,3.0 if big else 1.5,true)
	var me:=_at(game.world.where())
	# En primera persona un cono indica hacia dónde mira Alex.
	if game.world.has_method("look_dir"):
		var here_at:Vector2=game.world.where()
		var far:Vector2=game.world.look_dir()*(2.2 if big else 3.2)
		draw_colored_polygon(PackedVector2Array([me,_at(here_at+far.rotated(-0.45)),_at(here_at+far.rotated(0.45))]),Color(HERE,0.45))
	draw_circle(me,8.0 if big else 4.5,UI.INK)
	draw_circle(me,6.0 if big else 3.2,HERE)
	if not big:
		_text(Vector2(size.x/2,size.y-7),"%s  ·  %s"%[game.title(here) if here>=0 else "",P.key(15)],12,UI.WHITE)
		return
	for room in plan.firm().rooms.size():
		var at:=_at(plan.center(room))
		var open:bool=plan.is_open(room)
		_text(at+Vector2(0,34 if open else 16),game.title(room),16,HERE if room==here else (UI.WHITE if open else Color("8a95b0")))
		if not open:_text(at+Vector2(0,32),game.tx("Abre el día %d","Opens on day %d")%plan.firm().days[room],13,Color("8a95b0"))
	var head:String=game.tx("%s   ·   Día %d/5   ·   Ciclo %d   ·   %s CLP al mes","%s   ·   Day %d/5   ·   Cycle %d   ·   %s CLP a month")%[plan.firm().name,game.day,game.cycle+1,game.performance.money(game.salary)]
	_text(Vector2(size.x/2,38),head,18,HERE)
	_text(Vector2(size.x/2,size.y-24),game.tx("● Alex      ○ Destino      Puntos: equipos con ticket, rojo si es urgente      %s o Esc para cerrar","● Alex      ○ Goal      Dots: equipment with a ticket, red if urgent      %s or Esc to close")%P.key(15),14,Color("b4c4df"))
