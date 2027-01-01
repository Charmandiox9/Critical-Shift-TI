extends SceneTree
# Juega los 100 casos con todas sus causas y comprueba las reglas de la jornada.
# Escribe una partida, así que solo corre con una carpeta de datos aparte. Ver pruebas/correr.sh.
# Partes: 0 a 3 juegan los casos de cada empresa y "reglas" comprueba mochila, pruebas y provisionales.
var g
var failures:=0
var finished:=false
var scene:="res://scenes/carrera.tscn"

func _initialize() -> void:
	if not OS.get_user_data_dir().contains("prueba-shift"):
		print("No se ejecutó: usa una carpeta de datos llamada prueba-shift.")
		quit(2)
		return
	run()

func check(ok:bool,what:String) -> void:
	if ok:return
	failures+=1
	print("FALLA  ",what)

func open_game() -> void:
	g=load(scene).instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)

func close_game() -> void:
	root.remove_child(g)
	g.free()

func start(company:int,day:int,queue:Array) -> void:
	g.close_terminal()
	g.company=company
	g.day=day
	g.cycle=1
	g.closed=0
	g.mistakes=0
	g.reviewing=false
	g.performance.restore(null)
	g.reset_inquiry()
	g.queue=queue.duplicate()
	g.shift.begin(g.queue,0)
	g.build()

func others(key:int) -> Array:
	var result:=[key]
	for k in 5:
		var n:int=int(key/5)*5+k
		if n!=key and result.size()<3:result.append(n)
	return result

func force(cause:int) -> void:
	g.cause=cause
	g.command=cause if cause>=0 else -1
	g.tool=maxi(0,-cause-1)

func use() -> void:
	g.world.put_player(g.origin)
	g.cooldown=0
	g.interact()

func solve(key:int,cause:int) -> void:
	if g.remote:
		g.cause=cause
		g.desktop.enter(g)
		g.desk.ask(0)
		g.desk.ask(1)
		g.desk.logs()
		g.desk.console()
		g.desk.execute(g.P.row(g.desk.DATA[cause])[1])
		g.desk.confirm(cause)
		g.desk.apply_fix(cause)
		g.close_terminal()
		return
	force(cause)
	use()
	check(g.terminal_open,"caso %d: el usuario no responde"%(key+1))
	g.ask(0)
	g.ask(1)
	g.begin_test()
	use()
	g.diagnose(cause)
	g.confirm_cause(cause)
	g.close_terminal()
	if cause<0:
		g.bag=[g.tool]
		g.selected=g.tool
		use()
	else:
		use()
		g.submit(g.P.row(g.COMMANDS[cause])[0])

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	var part:String="reglas" if args.is_empty() else args[0]
	if "3d" in args:scene="res://scenes/carrera_3d.tscn"
	if "fp" in args:scene="res://scenes/carrera_fp.tscn"
	await open_game()
	if part=="reglas":await rules()
	else:await cases(int(part))
	check(finished,"la parte se cortó antes de terminar")
	close_game()
	DirAccess.remove_absolute("user://carrera_1.json")
	print("PRUEBA ",part," ",args[1].to_upper() if args.size()>1 else "2D","  ","PASA" if failures==0 else "NO PASA (%d)"%failures)
	quit(0 if failures==0 else 1)

func cases(firm:int) -> void:
	var played:=0
	for key in range(firm*25,firm*25+25):
		var company:=int(key/25)
		var day:=int(key%25/5)+1
		var options:Array=g.desk.CASES[key] if key in g.Guide.REMOTE else g.Guide.CAUSES[key]
		for cause in options:
			# Un cuadro entre casos, como al jugar: si no, Godot nunca borra las oficinas anteriores.
			await process_frame
			start(company,day,others(key))
			solve(key,cause)
			played+=1
			check(g.closed==1 and g.mistakes==0,"caso %d, causa %d: no se resuelve limpio"%[key+1,cause])
			check(g.shift.record(key).get("rating",0)==100,"caso %d, causa %d: valoración %s"%[key+1,cause,g.shift.record(key).get("rating")])
		check(key in g.Guide.REMOTE or g.world.has_person(g.requester(key)),"caso %d: la persona no está en la sede"%(key+1))
	print("Casos y causas jugados: ",played)
	finished=true

func rules() -> void:
	# Probar gasta plazo, fallar una hipótesis resta puntos.
	start(0,1,[0,1,2])
	force(-1)
	g.questions=3
	g.phase=g.Step.TEST
	var before:float=g.shift.elapsed
	g.diagnose(-1)
	check(g.shift.elapsed==before+g.TEST_SECONDS,"la prueba no gasta plazo")
	g.confirm_cause(-2)
	check(g.mistakes==1,"la hipótesis equivocada no resta")
	g.reset_inquiry()
	g.phase=g.Step.TEST
	g.incident=0
	force(-1)
	g.confirm_cause(-1)
	check(g.phase==g.Step.FIX,"no permite diagnosticar solo con las pistas")

	# Cambiar en TI es gratis, pedir desde otra sala gasta plazo y sin la herramienta no hay intento ni castigo.
	start(0,5,[20,23,24])
	g.bag=[0,1,2]
	g.selected=1
	before=g.shift.elapsed
	g.world.put_player(g.plan.center(0))
	g.select_tool(4)
	check(g.bag==[0,4,2] and g.selected==4 and g.shift.elapsed==before,"la mochila no cambió gratis en TI")
	g.world.put_player(g.plan.center(1))
	g.select_tool(5)
	check(g.bag==[0,5,2] and g.shift.elapsed==before+g.FETCH_SECONDS,"pedir una herramienta no funciona o no gasta plazo")
	g.select_tool(0)
	check(g.shift.elapsed==before+g.FETCH_SECONDS,"usar algo de la mochila gastó plazo")
	start(0,2,[6,5,7])
	force(-4)
	g.bag=[0,1]
	g.selected=0
	g.questions=3
	g.phase=g.Step.FIX
	g.point_to_step()
	use()
	check(g.terminal_open and g.mistakes==0 and g.closed==0,"falta la herramienta y no avisa")
	g.fetch(3)
	check(3 in g.bag and g.selected==3 and not g.terminal_open,"no trae la herramienta pedida desde el aviso")

	# El arreglo provisional vuelve al día siguiente como cuarto caso, con la misma causa.
	g.patch()
	check(g.closed==1 and g.shift.record(6).patched,"el arreglo provisional no cierra el caso")
	check(g.shift.record(6).rating==85,"valoración provisional %s"%g.shift.record(6).rating)
	g.questions=1
	check(not g.can_patch(),"permite dos arreglos provisionales en un día")
	g.shift.record(6).back=true
	g.closed=3
	g.end_shift()
	g.advance_report()
	check(g.day==3 and g.total()==4 and g.queue[0]==6,"el caso no volvió: %s"%[g.queue])
	check(g.cause==-4 and g.ticket_id==6,"el caso volvió con otra causa")
	g.questions=1
	check(not g.can_patch(),"permite otro provisional en un caso reabierto")
	var saved:Array=g.queue.duplicate()
	var bag:Array=g.bag.duplicate()
	g.save()
	close_game()
	await open_game()
	check(g.queue==saved and g.bag==bag and g.cause==-4,"la partida no recupera cola, mochila o causa")
	check(g.shift.record(6).get("returned",false),"la partida olvida que el caso volvió")
	g.shift.elapsed=100
	for i in 4:g.finish_case("")
	check(g.closed==4,"la jornada de cuatro casos no termina")
	g.end_shift()
	check(g.reviewing,"no abre el informe de cuatro casos")
	g.advance_report()
	check(g.day==4 and g.total()==3,"un caso resuelto volvió otra vez")
	g.day=5
	g.questions=1
	check(not g.can_patch(),"permite provisional el último día")

	# Una partida anterior a la mochila sigue cargando.
	g.day=4
	var old:Array=g.snapshot().slice(0,21)
	g.restore_state(old)
	check(g.bag.size()==3 and g.selected in g.bag,"partida antigua: mochila %s"%[g.bag])
	await controls()
	if "blocks" in g.world:office()
	finished=true

# Camina un rato en una dirección de pantalla y devuelve cuántas casillas avanzó.
func stroll(v:Vector2,frames:=20) -> Vector2:
	var from:Vector2=g.world.where()
	for i in frames:
		await physics_frame
		g.world.walk(v,false,false)
	return g.world.where()-from

func press(code:int) -> InputEventKey:
	var key:=InputEventKey.new()
	key.keycode=code
	key.physical_keycode=code
	key.pressed=true
	return key

func controls() -> void:
	# Las teclas siguen la pantalla: arriba resta columna y fila por igual; derecha suma una y resta la otra.
	start(0,1,[0,1,2])
	var door:Vector2i=g.plan.center(1)+Vector2i(0,1)
	g.world.put_player(door)
	check(g.world.where().distance_to(Vector2(door))<0.1,"el mapa no sabe dónde está Alex: %s"%g.world.where())
	if g.world.has_method("look_dir"):await eyes(door)
	var moved:=await stroll(Vector2.RIGHT)
	check(moved.x>0.3 and absf(moved.x+moved.y)<0.15,"derecha no va a la derecha: %s"%moved)
	await stroll(Vector2.ZERO)
	check((await stroll(Vector2.ZERO)).length()<0.01,"Alex no se detiene al soltar")
	g.world.put_player(door)
	moved=await stroll(Vector2.DOWN)
	check(moved.y>0.2 and moved.x>0.2,"abajo no va hacia abajo: %s"%moved)

	# Nunca entra a una sala cerrada, aunque empuje en todas direcciones desde el borde.
	for room in g.plan.firm().rooms.size():
		if g.plan.is_open(room):continue
		for side in [Vector2i(3,0),Vector2i(-3,0),Vector2i(0,3),Vector2i(0,-3)]:
			var at:Vector2i=g.plan.center(room)+side
			if not g.plan.walkable(at):continue
			for v in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
				g.world.put_player(at)
				await stroll(v.normalized(),12)
				check(g.plan.walkable(Vector2i(g.world.where().round())),"entró a la sala cerrada %d"%room)

	# M abre y cierra el mapa; con el mapa abierto no se interactúa.
	g.close_terminal()
	var key:=InputEventKey.new()
	key.keycode=KEY_M
	key.pressed=true
	g._unhandled_key_input(key)
	check(g.big_map.visible and g.terminal_open,"M no abre el mapa")
	g._unhandled_key_input(key)
	check(not g.big_map.visible and not g.terminal_open,"M no cierra el mapa")

	# Las respuestas se eligen con su número, en el diálogo y en el PC, y Esc sale.
	start(0,1,[0,1,2])
	g.contact()
	g._input(press(KEY_2))
	check(g.questions==2,"la tecla 2 no elige la segunda pregunta: %d"%g.questions)
	g._input(press(KEY_9))
	check(g.questions==2 and g.terminal_open,"una tecla sin respuesta hizo algo")
	g._input(press(KEY_ESCAPE))
	check(not g.terminal_open,"Esc no cierra el diálogo")
	start(0,1,[2,0,1])
	g.desktop.enter(g)
	g.desk.chat()
	g.desktop._input(press(KEY_1))
	check(g.questions==1,"la tecla 1 no pregunta en el chat del PC: %d"%g.questions)
	g.close_terminal()

	# Las teclas guardadas antes de existir el mapa se conservan.
	var old:Array=g.P.DEFAULT.slice(0,15)
	old[0]=KEY_I
	old[7]=KEY_M
	var fixed:Array=g.P.upgrade_keys(old)
	check(fixed.size()==16 and fixed[0]==KEY_I and fixed[7]==KEY_M and fixed[15]==KEY_N,"no conserva las teclas guardadas: %s"%[fixed])

# Primera persona: se avanza hacia donde se mira y hay que mirar el equipo para usarlo.
# Con todos los muebles puestos se llega a cada equipo y la gente circula sin meterse en paredes ni muebles.
func office() -> void:
	for firm in 4:
		start(firm,5,[firm*25+20,firm*25+21,firm*25+22])
		var life=g.world._life
		life._process(0.0)
		var home:Vector2i=life._open_point(g.world._point(g.plan.center(0)))
		for room in g.plan.firm().rooms.size():
			for j in g.plan.firm().items[room].size():
				var c:Vector2i=g.plan.item_cell(room,j)
				var spot:Vector2i=life._open_point(g.world._point(c))
				check(spot.x!=-99 and (Vector2(spot)/2.0).distance_to(Vector2(c))<1.5,"empresa %d sala %d: el equipo %d quedó encerrado"%[firm,room,j])
				check(not life._grid.get_id_path(home,spot).is_empty(),"empresa %d sala %d: no hay camino al equipo %d"%[firm,room,j])
			var middle:Vector2i=g.plan.center(room)
			check(life._free(g.world._point(middle)),"empresa %d sala %d: el centro está ocupado"%[firm,room])
		# Cinco minutos de oficina.
		life._dice.seed=firm+1
		var talked:={}
		var walked:=0
		for i in 3000:
			life._process(0.1)
			for talk in life._talks:talked[talk.a.id]=true
			for someone in life.folk.values():
				if someone.state!="walk":continue
				walked+=1
				check(g.plan.walkable(Vector2i(roundi(someone.node.position.x),roundi(someone.node.position.z))),"empresa %d: %d camina por una pared"%[firm,someone.id])
		check(talked.size()>=3,"empresa %d: casi nadie conversa: %d"%[firm,talked.size()])
		check(walked>300,"empresa %d: casi nadie camina: %d"%[firm,walked])
		# Quien tiene el ticket espera en su puesto aunque estuviera conversando.
		for id in life.folk.keys():
			g.world.bring(id,g.plan.center(1))
			life._process(0.1)
			check(g.world._people[id].position.distance_to(g.world._point(g.plan.center(1)))<0.1,"empresa %d: %d no espera a Alex"%[firm,id])
		if g.world.has_method("face"):
			for room in g.plan.firm().rooms.size():
				g.world.put_player(g.plan.center(room))
				g.world.bring(life.folk.keys()[0],g.plan.center(room))
				var apart:float=g.world._guest.position.distance_to(g.world._player.position)
				check(apart>0.9 and apart<1.6,"empresa %d sala %d: la persona aparece encima de Alex"%[firm,room])
		g.world.send_back()
		life._process(0.1)
		for someone in life.folk.values():check(someone.node!=g.world._guest and someone.state!="guest","empresa %d: %d sigue esperando"%[firm,someone.id])

func eyes(from:Vector2i) -> void:
	for look in [Vector2i(0,-4),Vector2i(4,0),Vector2i(0,4),Vector2i(-4,0)]:
		g.world.put_player(from)
		g.world.face(from+look)
		var ahead:=await stroll(Vector2.UP)
		check(ahead.length()>0.5 and ahead.normalized().dot(Vector2(look)/4)>0.98,"adelante no sigue la mirada: %s con %s"%[ahead,look])
		await stroll(Vector2.ZERO,10)
	var desk:Vector2i=g.plan.desk()
	g.world.put_player(desk+Vector2i(0,1))
	g.world.face(desk)
	check(g.world.reaches(desk),"no alcanza el PC que tiene enfrente")
	g.world.face(desk+Vector2i(0,5))
	check(not g.world.reaches(desk),"usa el PC de espaldas")
	var place=g.world.spot()
	g.world.face(desk)
	g.world.return_to(place)
	check(not g.world.reaches(desk),"no recupera hacia dónde miraba")
	# El resto de la prueba usa las direcciones de la vista desde arriba.
	g.world.put_player(from)
	g.world.face(from+Vector2i(-4,-4))
