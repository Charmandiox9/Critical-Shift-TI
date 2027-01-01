extends RefCounted
# Qué decoración lleva cada sala y dónde va. Las reglas no lo conocen: solo se ve en 3D.
# Cada pieza es [modelo, lugar en casillas, giro, espacio que ocupa]. Los de pared y los tapetes no ocupan espacio.
const Decor=preload("res://scripts/muebles_decor.gd")
const Extra=preload("res://scripts/muebles_extra.gd")
# Escritorios con silla. El valor dice de qué lado se sienta uno.
const SEATS={"nexo_mesa":1,"soporte":1,"gerencia":1,"ruta_control":1,"prisma_mesa":1,"prisma_mezcla":1,"nodo_noc":1,"nexo_recepcion":-1}
const TYPES={"Soporte TI":"soporte","Recepción":"recepcion","Atención":"recepcion","Reuniones":"reunion","Bodega":"bodega","Finanzas":"oficina",
	"Ventas":"ventas","Gerencia":"gerencia","Archivo":"archivo","Control":"control","Andenes":"anden","Operaciones":"ventas","Redes":"redes",
	"Servidores":"servidores","Despacho":"anden","Flota":"taller","Aduana":"aduana","Inventario":"bodega","Producción":"estudio","Estudio":"estudio",
	"Edición":"edicion","Laboratorio":"taller","Streaming":"estudio","Cabina":"audio","Color":"edicion","Monitoreo":"control","Enlaces":"redes",
	"DNS":"redes","Cableado":"cableado","Respaldos":"archivo","Nodos":"servidores","Almacenaje":"bodega","Réplicas":"servidores",
	"Clúster":"servidores","Fibra":"cableado","SAN":"servidores","Balanceo":"control","Contingencia":"aduana",
	"Cafetería":"cafeteria","Descanso":"descanso","Capacitación":"capacitacion"}
# Lo que llena el resto de la sala, por orden de importancia. Se coloca donde quepa sin estorbar el paso.
const MORE={"soporte":["d_torre","d_puesto","d_impresora","d_librero","d_butaca","d_palma"],"recepcion":["d_sofa","d_butaca","d_centro","d_palma","d_expo","d_columna"],
	"reunion":["d_sofa","d_centro","d_librero","d_barra","d_palma"],"bodega":["d_estante","d_cajas","d_carro","d_estante","d_bidones","d_cajas"],
	"oficina":["d_puesto","d_puesto","d_impresora","d_librero","d_biombo","d_palma"],"ventas":["d_puesto","d_puesto","d_expo","d_impresora","d_butaca","d_palma"],
	"gerencia":["d_sofa","d_centro","d_librero","d_expo","d_columna","d_palma"],"archivo":["d_librero","d_puesto","d_archivador","d_librero","d_impresora","d_archivador"],
	"control":["d_puesto","d_puesto","d_torre","d_biombo","d_palma"],"anden":["d_puesto","d_cajas","d_bidones","d_carro","d_estante"],
	"taller":["d_puesto","d_estante","d_neumaticos","d_torre","d_bidones"],"aduana":["d_puesto","d_filas","d_archivador","d_impresora","d_cajas"],
	"redes":["d_torre","d_torre","d_puesto","d_biombo","d_palma"],"cableado":["d_torre","d_puesto","d_bobina","d_estante","d_cajas"],
	"servidores":["d_torre","d_torre","d_puesto","d_torre","d_carro"],"estudio":["d_puesto","d_butaca","d_estuches","d_pufs","d_lampara","d_palma"],
	"edicion":["d_puesto","d_sofa","d_centro","d_biombo","d_palma"],"audio":["d_sofa","d_puesto","d_estuches","d_lampara","d_palma"],
	"cafeteria":["d_bistro","d_bistro","d_bistro","d_banca","d_palma"],"descanso":["d_futbolin","d_sofa","d_pufs","d_centro","d_butaca","d_palma"],
	"capacitacion":["d_filas","d_filas","d_maqueta","d_puesto","d_atril","d_palma"]}
const HALL=["d_banca","d_palma","d_gabinete","d_columna","d_jardinera","d_agua"]
const PICTURES=["w_cuadro1","w_notas","w_cuadro3","w_banderin","w_cuadro2","w_corcho"]
static var _done:={}
# n: pared norte antes de la puerta; n2: después; o: pared oeste antes; o2: después. Cada una, muebles y lo que cuelga.
# ne y se: esquinas del lado abierto; e y s: orillas del lado abierto; piso: tapete o líneas.
const ROOMS={
	"soporte":{"e":"d_gabinete","n":[["d_carro","d_archivador"],""],"n2":[["d_gabinete","d_agua"],"w_pizarra"],"o":[[],"w_cuadro2"],"o2":[["d_cajas","d_basura"],"w_herramientas"],"ne":"d_perchero","se":"d_planta","s":"d_banca","piso":"t_alfombra"},
	"recepcion":{"e":"d_mesita","n":[["d_planta"],"w_cuadro1"],"n2":[["d_mesita","d_gabinete"],"w_corcho"],"o":[[],"w_cuadro3"],"o2":[["d_banca"],"w_mundo"],"ne":"d_agua","se":"d_planta","s":"d_jardinera","piso":"t_alfombra"},
	"reunion":{"n":[["d_gabinete"],"w_pantalla"],"n2":[["d_gabinete"],"w_cuadro1"],"o":[[],"w_cuadro2"],"o2":[["d_atril","d_basura"],""],"ne":"d_planta","se":"d_perchero","e":"d_jardinera","piso":"t_alfombra"},
	"bodega":{"e":"d_estante","n":[["d_estante","d_estante"],""],"n2":[["d_cajas","d_cajas"],"w_corcho"],"o":[[],"w_extintor"],"o2":[["d_estante"],""],"ne":"d_conos","se":"d_cajas","s":"d_cajas","piso":"t_lineas"},
	"oficina":{"e":"d_gabinete","n":[["d_archivador","d_archivador"],""],"n2":[["d_gabinete","d_fuerte"],"w_pizarra"],"o":[[],"w_cuadro3"],"o2":[["d_archivador","d_basura"],"w_repisa"],"ne":"d_perchero","se":"d_planta","s":"d_jardinera","piso":"t_alfombra"},
	"ventas":{"e":"d_gabinete","n":[["d_gabinete"],"w_pantalla"],"n2":[["d_atril","d_mesita"],"w_cuadro1"],"o":[[],"w_cuadro2"],"o2":[["d_gabinete"],"w_mundo"],"ne":"d_agua","se":"d_planta","s":"d_banca","piso":"t_alfombra"},
	"gerencia":{"n":[["d_gabinete"],"w_cuadro1"],"n2":[["d_lampara","d_fuerte"],"w_mundo"],"o":[[],"w_cuadro3"],"o2":[["d_gabinete"],"w_repisa"],"ne":"d_planta","se":"d_planta","e":"d_jardinera","piso":"t_alfombra"},
	"archivo":{"e":"d_archivador","n":[["d_archivador","d_archivador"],""],"n2":[["d_archivador","d_estante"],""],"o":[[],"w_extintor"],"o2":[["d_estante"],""],"ne":"d_cajas","se":"d_lampara","s":"d_cajas","piso":"t_alfombra"},
	"control":{"e":"d_gabinete","n":[["d_gabinete"],"w_pantalla"],"n2":[["d_gabinete","d_agua"],"w_pantalla"],"o":[[],"w_red"],"o2":[["d_archivador","d_basura"],"w_mundo"],"ne":"d_perchero","se":"d_planta","s":"d_tv","piso":"t_alfombra"},
	"anden":{"e":"d_bidones","n":[["d_lockers"],""],"n2":[["d_bidones","d_cajas"],"w_mundo"],"o":[[],"w_extintor"],"o2":[["d_estante"],""],"ne":"d_conos","se":"d_cajas","s":"d_conos","piso":"t_lineas"},
	"taller":{"e":"d_estuches","n":[["d_carro","d_bidones"],""],"n2":[["d_neumaticos","d_carro"],"w_herramientas"],"o":[[],"w_botiquin"],"o2":[["d_lockers"],""],"ne":"d_conos","se":"d_bobina","s":"d_banca","piso":"t_lineas"},
	"aduana":{"e":"d_cajas","n":[["d_archivador","d_fuerte"],""],"n2":[["d_estante","d_cajas"],""],"o":[[],"w_botiquin"],"o2":[["d_cajas"],"w_mundo"],"ne":"d_agua","se":"d_conos","s":"d_banca","piso":"t_lineas"},
	"redes":{"e":"d_lockers","n":[["d_bobina","d_carro"],"w_red"],"n2":[["d_gabinete"],"w_pizarra"],"o":[[],"w_red"],"o2":[["d_archivador","d_basura"],"w_cuadro3"],"ne":"d_cajas","se":"d_planta","s":"d_bobina","piso":"t_alfombra"},
	"cableado":{"e":"d_bobina","n":[["d_bobina","d_bobina"],"w_herramientas"],"n2":[["d_estante","d_carro"],""],"o":[[],"w_red"],"o2":[["d_lockers"],""],"ne":"d_conos","se":"d_bobina","s":"d_cajas","piso":"t_lineas"},
	"servidores":{"e":"d_estuches","n":[["d_carro"],"w_red"],"n2":[["d_bobina","d_archivador"],"w_pantalla"],"o":[[],"w_extintor"],"o2":[["d_lockers"],""],"ne":"d_conos","se":"d_bobina","s":"d_tv","piso":"t_lineas"},
	"estudio":{"e":"d_estuches","n":[["d_estuches"],"w_espuma"],"n2":[["d_estuches","d_perchero"],"w_cuadro2"],"o":[[],"w_espuma"],"o2":[["d_estuches","d_bobina"],"w_espuma"],"ne":"d_lampara","se":"d_planta","s":"d_tv","piso":"t_alfombra"},
	"edicion":{"e":"d_mesita","n":[["d_gabinete"],"w_pantalla"],"n2":[["d_mesita","d_gabinete"],"w_cuadro2"],"o":[[],"w_espuma"],"o2":[["d_lampara","d_basura"],"w_repisa"],"ne":"d_planta","se":"d_perchero","s":"d_banca","piso":"t_alfombra"},
	"audio":{"e":"d_estuches","n":[["d_teclado"],"w_espuma"],"n2":[["d_estuches","d_lampara"],"w_espuma"],"o":[[],"w_espuma"],"o2":[["d_teclado"],"w_espuma"],"ne":"d_estuches","se":"d_planta","s":"d_banca","piso":"t_alfombra"},
	"cafeteria":{"e":"d_gabinete","n":[["d_barra"],"w_menu"],"n2":[["d_nevera","d_maquina"],"w_plantas"],"o":[[],"w_cuadro1"],"o2":[["d_gabinete","d_basura"],"w_plantas"],"ne":"d_planta","se":"d_palma","s":"d_jardinera","piso":"t_alfombra"},
	"descanso":{"e":"d_mesita","n":[["d_librero"],"w_cuadro1"],"n2":[["d_arcade","d_nevera"],"w_plantas"],"o":[[],"w_plantas"],"o2":[["d_librero"],"w_banderin"],"ne":"d_palma","se":"d_lampara","s":"d_tv","piso":"t_alfombra"},
	"capacitacion":{"e":"d_gabinete","n":[["d_atriles"],"w_pantalla"],"n2":[["d_gabinete"],"w_pizarra"],"o":[[],"w_mundo"],"o2":[["d_librero"],"w_notas"],"ne":"d_planta","se":"d_palma","s":"d_jardinera","piso":"t_alfombra"}}

static func size_of(name:String) -> Vector3:
	var kind:=name.get_slice(":",0)
	return Decor.SIZE[kind] if Decor.SIZE.has(kind) else Extra.SIZE[kind]

static func has_window(firm:int,wall:String) -> bool:
	return (wall=="n2" and firm in [0,2]) or (wall=="o" and firm==2)

# Se calcula una vez por sala: el resultado no depende del día.
static func of(plan,room:int) -> Array:
	var key:=Vector2i(plan.company,room)
	if not _done.has(key):_done[key]=_arrange(plan,room)
	return _done[key]

static func _arrange(plan,room:int) -> Array:
	var result:=[]
	var firm:int=plan.company
	var c:=Vector2(plan.center(room))
	var half:=int(plan.firm().size_cells/2)
	var mark:=":%d"%firm
	var theme:Dictionary=ROOMS[TYPES[plan.firm().rooms[room]]]
	# Cara interior de las paredes y orilla del lado abierto.
	var face:=1.0-half+0.08
	var edge:=half-1.85
	var spans:={"n":[(face-1.5)/2,0.0],"n2":[(0.5+half-1.5)/2,0.0],"o":[(face-1.5)/2+0.55,PI/2],"o2":[(0.5+half-1.5)/2,PI/2]}
	var crowded:bool=plan.firm().items[room].size()>4
	for wall in spans:
		var middle:float=spans[wall][0]
		var turn:float=spans[wall][1]
		var north:bool=turn==0.0
		var goods:Array=theme[wall][0]
		if wall=="o2" and crowded:
			# El quinto equipo está contra esta pared: queda solo la parte de atrás.
			goods=goods.slice(0,1)
			middle=half-2.1
		for i in goods.size():
			var size:Vector3=size_of(goods[i])
			var along:=middle if goods.size()==1 else middle+(i-0.5)*(0.66+size.x/2)
			# Frente a una ventana solo va lo bajo.
			if has_window(firm,wall) and size.z>1.0:continue
			result.append([goods[i]+mark,c+(Vector2(along,face+size.y/2) if north else Vector2(face+size.y/2,along)),turn,Vector2(size.x,size.y)])
		if theme[wall][1]!="" and not has_window(firm,wall):
			result.append([theme[wall][1]+mark,c+(Vector2(middle,face) if north else Vector2(face,middle)),turn,Vector2.ZERO])
	var corners:={"ne":[Vector2(edge+0.05,face+0.3),0.0],"se":[Vector2(edge+0.05,edge+0.05),0.0],"e":[Vector2(edge+0.05,0),-PI/2],"s":[Vector2(0,edge+0.05),PI]}
	for spot in corners:
		if not theme.has(spot):continue
		var size:Vector3=size_of(theme[spot])
		result.append([theme[spot]+mark,c+corners[spot][0],corners[spot][1],Vector2(size.x,size.y)])
	result.append([theme.piso+mark,c,0.0,Vector2.ZERO])
	# Sillas. La de Alex queda corrida a un lado para dejarle paso.
	for j in plan.firm().items[room].size():
		var asset:String=plan.asset(plan.firm().items[room][j])
		if not SEATS.has(asset):continue
		var side:float=SEATS[asset]
		var at:=Vector2(plan.item_cell(room,j))
		var mine:bool=room==0 and j==0
		result.append(["d_silla"+mark,at+(Vector2(0.95,0.7) if mine else Vector2(0,0.8*side)),(PI if side>0 else 0.0)+(0.9 if mine else 0.0),Vector2(0.4,0.4)])
	result.append(["w_reloj"+mark,c+Vector2(-0.5,face),0.0,Vector2.ZERO])
	_fill(plan,room,result,MORE[TYPES[plan.firm().rooms[room]]],mark,face,edge+0.33)
	return result

static func _foot(at:Vector2,turn:float,size:Vector2) -> Rect2:
	var area:=size if absf(sin(turn))<0.5 else Vector2(size.y,size.x)
	return Rect2(at-area/2,area)

# Busca lugar para cada mueble: pegado a una orilla si se puede, sin tapar entradas, equipos ni a quien espera en el centro.
static func _fill(plan,room:int,result:Array,more:Array,mark:String,low:float,high:float) -> void:
	var c:=Vector2(plan.center(room))
	var half:=int(plan.firm().size_cells/2)
	var taken:Array[Rect2]=[]
	# Frente de cada equipo, las dos entradas y los lugares donde se para la gente.
	var clear:Array[Rect2]=[Rect2(-1.6,-half,2.2,half-1.0),Rect2(-half,-1.6,half-1.0,2.2),Rect2(-1.15,-1.15,2.3,2.3),Rect2(-0.4,1.6,0.8,0.8),Rect2(0.5,-2.5,1.0,1.0)]
	var goals:=[Vector2(-0.5,1.0-half),Vector2(1.0-half,-0.5),Vector2(0,half-1.0),Vector2(half-1.0,0)]
	for j in plan.firm().items[room].size():
		var at:=Vector2(plan.item_cell(room,j))-c
		var foot:Vector2=Decor.FEET.get(plan.asset(plan.firm().items[room][j]),Vector2(0.9,0.9))
		taken.append(Rect2(at-foot/2,foot))
		clear.append(Rect2(at+Vector2(-0.55,foot.y/2),Vector2(1.1,0.8)))
		goals.append(at+Vector2(0,foot.y/2+0.7))
	for piece in result:
		if piece[3]!=Vector2.ZERO:taken.append(_foot(piece[1]-c,piece[2],piece[3]))
	# Los equipos altos del lado de afuera ya tienen sus propios asientos: una silla no cierra el paso.
	goals=goals.filter(func(goal):return _open(goal,taken))
	for n in more.size():
		var kind:String=more[n]
		var station:=kind=="d_puesto"
		var size3:=size_of(kind)
		var size:=Vector2(1.34,1.3) if station else Vector2(size3.x,size3.y)
		var spots:=[]
		var x:=low+0.2
		while x<high:
			var y:=low+0.2
			while y<high:
				var sides:=[y-low,x-low,high-y,high-x]
				var near:int=sides.find(sides.min())
				var luck:=absf(sin(x*12.9+y*78.2+room*3.7+n*5.1))*0.9
				spots.append([float(sides[near])+luck,Vector2(x,y),[0.0,PI/2,PI,-PI/2][near]])
				y+=0.25
			x+=0.25
		spots.sort_custom(func(a,b):return a[0]<b[0])
		for spot in spots:
			var area:=_foot(spot[1],spot[2],size)
			if area.position.x<low or area.position.y<low or area.end.x>high or area.end.y>high:continue
			var wide:=area.grow(0.1)
			if taken.any(func(r):return r.intersects(wide)) or clear.any(func(r):return r.intersects(area)):continue
			var out:=Vector2(sin(spot[2]),cos(spot[2]))
			var tried:=taken+([area] as Array[Rect2])
			if not _connected(goals,tried,half):continue
			taken=tried
			if station:
				result.append([kind+mark,c+spot[1]-out*0.3,spot[2],Vector2(size3.x,size3.y)])
				result.append(["d_silla"+mark,c+spot[1]+out*0.38,spot[2]+PI,Vector2(0.4,0.4)])
			else:result.append([kind+mark,c+spot[1],spot[2],size])
			break

static func _open(at:Vector2,taken:Array[Rect2]) -> bool:
	return not taken.any(func(r):return r.grow(0.24).has_point(at))

# Desde el centro se llega caminando a todos los puntos.
static func _connected(goals:Array,taken:Array[Rect2],half:int) -> bool:
	var seen:={Vector2i.ZERO:true}
	var edge:=[Vector2i.ZERO]
	while not edge.is_empty():
		var at:Vector2i=edge.pop_back()
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next:Vector2i=at+step
			if seen.has(next) or absi(next.x)>half*2-2 or absi(next.y)>half*2-2 or not _open(Vector2(next)/2,taken):continue
			seen[next]=true
			edge.append(next)
	return goals.all(func(goal):return seen.has(Vector2i((goal*2).round())) or seen.has(Vector2i((goal*2).floor())) or seen.has(Vector2i((goal*2).ceil())))

# Pasillos de un piso: bancas y plantas bajo las ventanas y cuadros por fuera de las salas.
static func halls(plan,level:int) -> Array:
	var result:=[]
	var mark:=":%d"%plan.company
	var base:=Vector2(plan.base(level))
	var side:float=plan.side()
	var end:float=plan.span()-0.5
	var n:=level*2
	for index in 4:
		var room:int=plan.firm().floors[level][index]
		if room<0 or not plan.is_open(room):continue
		var c:=Vector2(plan.center(room))
		for k in [-2.4,2.0]:
			if index>=2:
				var kind:String=HALL[n%HALL.size()]
				var size:=size_of(kind)
				result.append([kind+mark,Vector2(c.x+k,base.y+end-0.12-size.y/2),PI,Vector2(size.x,size.y)])
				n+=1
			if index%2==1:
				var kind:String=HALL[n%HALL.size()]
				var size:=size_of(kind)
				result.append([kind+mark,Vector2(base.x+end-0.12-size.y/2,c.y+k),-PI/2,Vector2(size.x,size.y)])
				n+=1
			# El vidrio de una ventana interior no lleva cuadros.
			if index<2 and not (k>0 and has_window(plan.company,"n2")):
				result.append([PICTURES[n%PICTURES.size()]+mark,Vector2(c.x+k,base.y+0.91),PI,Vector2.ZERO])
				n+=1
			if index%2==0 and not (k<0 and has_window(plan.company,"o")):
				result.append([PICTURES[n%PICTURES.size()]+mark,Vector2(base.x+0.91,c.y+k),-PI/2,Vector2.ZERO])
				n+=1
	for x in [-1.5,1.5]:result.append(["d_columna"+mark,Vector2(base.x+side-0.5+x,base.y-0.14),0.0,Vector2(0.44,0.44)])
	return result

# Lo que cuelga del techo de una sala, para la primera persona.
static func overhead(plan,room:int) -> Array:
	var c:=Vector2(plan.center(room))
	var type:String=TYPES[plan.firm().rooms[room]]
	var mark:=":%d"%plan.company
	var far:=int(plan.firm().size_cells/2)-2.6
	var result:=[["c_detector",c+Vector2(1.2,1.2),0.0]]
	if type in ["servidores","redes","cableado","control","soporte"]:result.append_array([["c_bandeja"+mark,c+Vector2(0,-far),0.0],["c_ducto",c+Vector2(0,far),0.0]])
	elif type in ["bodega","anden","taller","aduana","estudio"]:result.append_array([["c_ducto",c+Vector2(0,-far),0.0],["c_ducto",c+Vector2(far,0),PI/2]])
	elif type in ["cafeteria","descanso","reunion","recepcion","gerencia"]:
		for at in [Vector2(far,-far),Vector2(far,far),Vector2(-far,far),Vector2(-far,-far)]:result.append(["c_colgante"+mark,c+at,0.0])
	else:
		for at in [Vector2(far,-far),Vector2(-far,far)]:result.append(["c_rejilla",c+at,0.0])
	return result
