extends RefCounted
# Qué decoración lleva cada sala y dónde va. Las reglas no lo conocen: solo se ve en 3D.
# Cada pieza es [modelo, lugar en casillas, giro, espacio que ocupa]. Los de pared y los tapetes no ocupan espacio.
const Decor=preload("res://scripts/muebles_decor.gd")
# Escritorios con silla. El valor dice de qué lado se sienta uno.
const SEATS={"nexo_mesa":1,"soporte":1,"gerencia":1,"ruta_control":1,"prisma_mesa":1,"prisma_mezcla":1,"nodo_noc":1,"nexo_recepcion":-1}
const TYPES={"Soporte TI":"soporte","Recepción":"recepcion","Atención":"recepcion","Reuniones":"reunion","Bodega":"bodega","Finanzas":"oficina",
	"Ventas":"ventas","Gerencia":"gerencia","Archivo":"archivo","Control":"control","Andenes":"anden","Operaciones":"ventas","Redes":"redes",
	"Servidores":"servidores","Despacho":"anden","Flota":"taller","Aduana":"aduana","Inventario":"bodega","Producción":"estudio","Estudio":"estudio",
	"Edición":"edicion","Laboratorio":"taller","Streaming":"estudio","Cabina":"audio","Color":"edicion","Monitoreo":"control","Enlaces":"redes",
	"DNS":"redes","Cableado":"cableado","Respaldos":"archivo","Nodos":"servidores","Almacenaje":"bodega","Réplicas":"servidores",
	"Clúster":"servidores","Fibra":"cableado","SAN":"servidores","Balanceo":"control","Contingencia":"aduana"}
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
	"audio":{"e":"d_estuches","n":[["d_teclado"],"w_espuma"],"n2":[["d_estuches","d_lampara"],"w_espuma"],"o":[[],"w_espuma"],"o2":[["d_teclado"],"w_espuma"],"ne":"d_estuches","se":"d_planta","s":"d_banca","piso":"t_alfombra"}}

static func has_window(firm:int,wall:String) -> bool:
	return (wall=="n2" and firm in [0,2]) or (wall=="o" and firm==2)

static func of(plan,room:int) -> Array:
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
			var size:Vector3=Decor.SIZE[goods[i]]
			var along:=middle if goods.size()==1 else middle+(i-0.5)*(0.66+size.x/2)
			# Frente a una ventana solo va lo bajo.
			if has_window(firm,wall) and size.z>1.0:continue
			result.append([goods[i]+mark,c+(Vector2(along,face+size.y/2) if north else Vector2(face+size.y/2,along)),turn,Vector2(size.x,size.y)])
		if theme[wall][1]!="" and not has_window(firm,wall):
			result.append([theme[wall][1]+mark,c+(Vector2(middle,face) if north else Vector2(face,middle)),turn,Vector2.ZERO])
	var corners:={"ne":[Vector2(edge+0.05,face+0.3),0.0],"se":[Vector2(edge+0.05,edge+0.05),0.0],"e":[Vector2(edge+0.05,0),-PI/2],"s":[Vector2(0,edge+0.05),PI]}
	for spot in corners:
		if not theme.has(spot):continue
		var size:Vector3=Decor.SIZE[theme[spot]]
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
	return result
