extends "res://scripts/muebles_3d.gd"
# Muebles del centro de datos Nodo Austral.
const NAVY=Color("3a4d70")
const NAVY_DARK=Color("253148")
const SLATE=Color("56758d")
const SLATE_DARK=Color("3a4f5c")
const NIGHT=Color("1f2038")
const METAL=Color("8e9ab5")
const CYAN=Color("57d8ff")
const AMBER=Color("ffb347")
const RED=Color("f0605c")

# Devuelve si el mueble existe aquí.
static func build(root:Node3D,asset:String) -> bool:
	match asset:
		"nodo_rack":server_rack(root)
		"nodo_fibra":fiber(root)
		"nodo_disco":storage(root)
		"nodo_noc":noc_desk(root)
		"nodo_ups":ups(root)
		"nodo_aire":cooler(root)
		"nodo_baliza":beacon(root)
		"nodo_red":network_map(root)
		_:return false
	return true

# Gabinete vacío: el frente interior queda en z=0.36 y el marco sobresale.
static func cabinet(root:Node3D,tall:float,body:Color,dark:Color,strip:Color) -> void:
	box(root,Vector3(0.86,0.07,0.8),Vector3(0,0.035,0),INK)
	box(root,Vector3(0.86,tall-0.07,0.74),Vector3(0,(tall+0.07)/2,-0.03),dark)
	box(root,Vector3(0.9,0.05,0.86),Vector3(0,tall+0.02,0),body)
	box(root,Vector3(0.76,tall-0.16,0.02),Vector3(0,tall/2+0.02,0.345),NIGHT)
	for x in [-0.41,0.41]:box(root,Vector3(0.06,tall-0.07,0.1),Vector3(x,(tall+0.07)/2,0.37),body)
	box(root,Vector3(0.88,0.06,0.1),Vector3(0,0.1,0.37),body)
	lit(root,Vector3(0.88,0.025,0.015),Vector3(0,tall-0.03,0.415),strip)
	# Rejillas laterales, puerta trasera con manilla y cables hacia el techo.
	for i in int((tall-0.4)/0.1):
		for x in [-0.432,0.432]:box(root,Vector3(0.008,0.025,0.44),Vector3(x,0.25+i*0.1,-0.05),INK)
	box(root,Vector3(0.74,tall-0.2,0.015),Vector3(0,tall/2+0.02,-0.405),body)
	box(root,Vector3(0.03,0.2,0.03),Vector3(0.3,tall*0.55,-0.42),METAL)
	for i in 4:box(root,Vector3(0.5,0.02,0.01),Vector3(-0.05,tall-0.25-i*0.06,-0.415),INK)

static func server_rack(root:Node3D) -> void:
	cabinet(root,1.95,NAVY,NAVY_DARK,MINT)
	lit(root,Vector3(0.02,1.78,0.015),Vector3(0.41,1.0,0.425),CYAN)
	for i in 12:
		var y:=0.22+i*0.139
		box(root,Vector3(0.72,0.115,0.03),Vector3(0,y,0.36),Color("465a80") if i%4 else Color("2f3d5c"))
		for k in 3:lit(root,Vector3(0.025,0.03,0.01),Vector3(-0.31+k*0.055,y,0.378),MINT if (i+k)%3 else CYAN)
		# Rejilla de ventilación; cada cuarto equipo lleva discos.
		if i%4:
			for r in 3:box(root,Vector3(0.36,0.012,0.008),Vector3(0.1,y-0.03+r*0.03,0.377),NIGHT)
		else:
			for k in 6:box(root,Vector3(0.055,0.085,0.012),Vector3(-0.08+k*0.066,y,0.378),METAL)
		box(root,Vector3(0.015,0.07,0.03),Vector3(0.335,y,0.385),METAL)

static func fiber(root:Node3D) -> void:
	cabinet(root,1.5,NAVY,NAVY_DARK,MINT)
	var tones:=[CYAN,MINT,AMBER,RED,CYAN,AMBER]
	for r in 4:
		var y:=1.28-r*0.24
		box(root,Vector3(0.72,0.15,0.025),Vector3(0,y,0.36),Color("343a58"))
		for k in 8:
			box(root,Vector3(0.06,0.07,0.012),Vector3(-0.3+k*0.086,y,0.376),METAL)
			box(root,Vector3(0.036,0.045,0.014),Vector3(-0.3+k*0.086,y-0.005,0.377),NIGHT)
			if (k+r)%3==0:lit(root,Vector3(0.016,0.012,0.012),Vector3(-0.3+k*0.086,y+0.052,0.374),MINT)
	# Cordones: salen de arriba, caen con holgura y entran a otra fila.
	for i in 6:
		var x:=-0.3+i*0.086*1.0
		var down:=0.48+0.24*(i%2)
		var far:=0.4+i*0.006
		var tone:Color=tones[i]
		box(root,Vector3(0.022,0.022,0.05),Vector3(x,1.275,0.4),tone)
		box(root,Vector3(0.022,down,0.022),Vector3(x,1.275-down/2,far+0.025),tone)
		box(root,Vector3(0.172,0.022,0.022),Vector3(x+0.086,1.275-down,far+0.025),tone)
		box(root,Vector3(0.022,0.022,0.05),Vector3(x+0.172,1.275-down,0.4),tone)
	# Organizador y sobrante enrollado abajo.
	box(root,Vector3(0.72,0.06,0.06),Vector3(0,0.42,0.375),INK)
	for k in 5:box(root,Vector3(0.02,0.09,0.08),Vector3(-0.3+k*0.15,0.42,0.39),METAL)
	for c in 2:
		for i in 8:
			var turn:=i*TAU/8
			box(root,Vector3(0.07,0.025,0.03),Vector3(-0.16+c*0.32-sin(turn)*0.075,0.26+cos(turn)*0.075,0.385),[AMBER,CYAN][c]).rotation.z=turn

static func storage(root:Node3D) -> void:
	cabinet(root,1.25,SLATE,SLATE_DARK,MINT)
	for c in 2:
		for r in 7:
			var at:=Vector3(-0.185+c*0.37,0.23+r*0.138,0.36)
			box(root,Vector3(0.34,0.118,0.03),at,Color("66749a"))
			box(root,Vector3(0.2,0.075,0.008),at+Vector3(0.035,0,0.017),Color("4a5578"))
			for k in 4:box(root,Vector3(0.012,0.06,0.01),at+Vector3(-0.03+k*0.04,0,0.02),NIGHT)
			box(root,Vector3(0.02,0.09,0.03),at+Vector3(0.152,0,0.025),METAL)
			lit(root,Vector3(0.025,0.025,0.01),at+Vector3(-0.135,0.025,0.017),AMBER if c==1 and r==3 else MINT)
			lit(root,Vector3(0.025,0.012,0.01),at+Vector3(-0.135,-0.025,0.017),CYAN)

static func noc_desk(root:Node3D) -> void:
	legs(root,1.5,0.82,0.64,INK)
	box(root,Vector3(1.5,0.08,0.82),Vector3(0,0.68,0),NAVY)
	lit(root,Vector3(1.5,0.025,0.012),Vector3(0,0.68,0.413),CYAN)
	box(root,Vector3(1.3,0.36,0.03),Vector3(0,0.46,-0.34),NAVY_DARK)
	# Muro de cuatro pantallas con sus gráficos.
	for x in [-0.45,0.45]:box(root,Vector3(0.08,0.2,0.08),Vector3(x,0.8,-0.3),INK)
	box(root,Vector3(1.44,0.86,0.07),Vector3(0,1.28,-0.3),INK)
	for c in 2:
		for r in 2:
			var at:=Vector3(-0.35+c*0.7,1.08+r*0.4,-0.262)
			box(root,Vector3(0.66,0.36,0.01),at,Color("18425c"))
			for i in 3:box(root,Vector3(0.6,0.004,0.004),at+Vector3(0,-0.08+i*0.09,0.006),Color("2a5d7a"))
			var tone:=CYAN if r else MINT
			for k in 8:
				var h:float=[0.09,0.16,0.11,0.2,0.13,0.08,0.18,0.12][(k+c*3+r*2)%8]
				lit(root,Vector3(0.045,h,0.006),at+Vector3(-0.25+k*0.071,-0.14+h/2,0.008),tone)
			lit(root,Vector3(0.16,0.018,0.006),at+Vector3(-0.22,0.145,0.008),PAPER)
	lit(root,Vector3(0.045,0.045,0.008),Vector3(0.62,1.62,-0.252),AMBER)
	# Por detrás, soporte y ventilación.
	box(root,Vector3(0.9,0.4,0.04),Vector3(0,1.28,-0.35),NAVY_DARK)
	for i in 5:box(root,Vector3(0.7,0.015,0.01),Vector3(0,1.16+i*0.06,-0.373),INK)
	box(root,Vector3(0.62,0.03,0.2),Vector3(-0.16,0.735,0.14),METAL)
	for r in 3:box(root,Vector3(0.56,0.012,0.042),Vector3(-0.16,0.756,0.085+r*0.055),Color("c3cbdc"))
	box(root,Vector3(0.08,0.03,0.11),Vector3(0.26,0.735,0.16),PAPER)
	# Teléfono de guardia, libreta y café.
	box(root,Vector3(0.18,0.05,0.2),Vector3(0.54,0.745,0.1),INK)
	box(root,Vector3(0.05,0.04,0.2),Vector3(0.48,0.79,0.1),RED)
	for i in 3:box(root,Vector3(0.07,0.01,0.02),Vector3(0.58,0.775,0.06+i*0.04),METAL)
	box(root,Vector3(0.16,0.015,0.22),Vector3(-0.62,0.728,0.18),PAPER).rotation.y=0.2
	cup(root,Vector3(-0.62,0.72,-0.1),CYAN)

static func ups(root:Node3D) -> void:
	cabinet(root,1.25,SLATE,SLATE_DARK,AMBER)
	# Tres módulos de batería con su nivel de carga.
	for r in 3:
		var y:=0.29+r*0.27
		box(root,Vector3(0.7,0.22,0.03),Vector3(0,y,0.36),NAVY)
		for k in 6:
			var spot:=Vector3(-0.27+k*0.082,y,0.378)
			if k<5-r%2:lit(root,Vector3(0.045,0.12,0.01),spot,MINT)
			else:box(root,Vector3(0.045,0.12,0.01),spot,METAL)
		box(root,Vector3(0.03,0.14,0.04),Vector3(0.28,y,0.385),METAL)
	box(root,Vector3(0.34,0.14,0.02),Vector3(-0.16,1.1,0.355),INK)
	lit(root,Vector3(0.28,0.08,0.01),Vector3(-0.16,1.1,0.368),Color("3f86a8"))
	box(root,Vector3(0.07,0.07,0.03),Vector3(0.16,1.1,0.36),RED)
	# Aviso de alto voltaje.
	box(root,Vector3(0.11,0.11,0.01),Vector3(0.29,1.1,0.36),AMBER).rotation.z=PI/4
	box(root,Vector3(0.018,0.06,0.012),Vector3(0.29,1.11,0.362),INK)
	box(root,Vector3(0.018,0.016,0.012),Vector3(0.29,1.062,0.362),INK)

static func cooler(root:Node3D) -> void:
	var shell:=Color("a9c9cf")
	var shade:=Color("7c9a9e")
	box(root,Vector3(0.82,0.08,0.76),Vector3(0,0.04,0),INK)
	box(root,Vector3(0.86,1.62,0.78),Vector3(0,0.88,-0.02),shade)
	box(root,Vector3(0.9,0.05,0.84),Vector3(0,1.71,0),shell)
	box(root,Vector3(0.74,1.4,0.015),Vector3(0,0.86,0.375),NIGHT)
	for x in [-0.41,0.41]:box(root,Vector3(0.07,1.62,0.05),Vector3(x,0.88,0.385),shell)
	box(root,Vector3(0.88,0.06,0.05),Vector3(0,0.13,0.385),shell)
	lit(root,Vector3(0.88,0.025,0.012),Vector3(0,1.65,0.416),MINT)
	# Dos ventiladores con su aro y protección.
	for y in [0.52,1.2]:
		for i in 12:
			var turn:=i*TAU/12
			box(root,Vector3(0.17,0.03,0.04),Vector3(-sin(turn)*0.29,y+cos(turn)*0.29,0.39),shell).rotation.z=turn
		for i in 3:box(root,Vector3(0.5,0.085,0.012),Vector3(0,y,0.388+i*0.001),METAL).rotation.z=i*PI/3
		box(root,Vector3(0.12,0.12,0.03),Vector3(0,y,0.398),SLATE_DARK)
		for s in [-0.16,0.16]:box(root,Vector3(0.5,0.008,0.008),Vector3(0,y+s,0.412),shell)
	# Rejilla superior, mandos laterales y tubos por detrás.
	box(root,Vector3(0.74,0.01,0.66),Vector3(0,1.737,0),NIGHT)
	for i in 9:box(root,Vector3(0.72,0.02,0.025),Vector3(0,1.745,-0.28+i*0.07),SLATE)
	box(root,Vector3(0.015,0.24,0.3),Vector3(0.435,1.3,0.05),INK)
	lit(root,Vector3(0.01,0.09,0.2),Vector3(0.445,1.34,0.05),CYAN)
	for i in 3:box(root,Vector3(0.012,0.03,0.04),Vector3(0.445,1.23,-0.02+i*0.07),PAPER)
	for i in 2:box(root,Vector3(0.07,1.3,0.07),Vector3(-0.2+i*0.16,0.72,-0.44),[CYAN.darkened(0.25),RED.darkened(0.15)][i])

static func beacon(root:Node3D) -> void:
	box(root,Vector3(0.62,0.1,0.62),Vector3(0,0.05,0),SLATE)
	box(root,Vector3(0.54,0.02,0.54),Vector3(0,0.11,0),SLATE_DARK)
	for x in [-0.24,0.24]:
		for z in [-0.24,0.24]:box(root,Vector3(0.05,0.03,0.05),Vector3(x,0.125,z),METAL)
	box(root,Vector3(0.22,0.94,0.22),Vector3(0,0.58,0),NAVY_DARK)
	box(root,Vector3(0.14,0.24,0.01),Vector3(0,0.72,0.113),INK)
	for i in 3:box(root,Vector3(0.08,0.02,0.012),Vector3(0,0.66+i*0.05,0.115),METAL)
	box(root,Vector3(0.1,0.1,0.02),Vector3(0,0.46,0.115),AMBER)
	box(root,Vector3(0.06,0.06,0.03),Vector3(0,0.46,0.122),RED)
	# Tres luces: verde encendida, azul y roja en espera.
	box(root,Vector3(0.34,0.03,0.34),Vector3(0,1.06,0),INK)
	lit(root,Vector3(0.32,0.16,0.32),Vector3(0,1.155,0),Color("45c48f"))
	box(root,Vector3(0.34,0.02,0.34),Vector3(0,1.245,0),INK)
	box(root,Vector3(0.32,0.16,0.32),Vector3(0,1.335,0),Color("3f9dba"))
	box(root,Vector3(0.34,0.02,0.34),Vector3(0,1.425,0),INK)
	box(root,Vector3(0.32,0.16,0.32),Vector3(0,1.515,0),Color("a33a40"))
	box(root,Vector3(0.35,0.06,0.35),Vector3(0,1.625,0),NAVY)
	for y in [1.155,1.335,1.515]:box(root,Vector3(0.03,0.09,0.005),Vector3(-0.1,y,0.163),PAPER)

static func network_map(root:Node3D) -> void:
	var frame:=Color("43a3c2")
	for x in [-0.5,0.5]:
		box(root,Vector3(0.1,1.6,0.08),Vector3(x,0.8,-0.07),SLATE)
		box(root,Vector3(0.16,0.05,0.34),Vector3(x,0.025,0),SLATE_DARK)
	box(root,Vector3(1.34,0.94,0.09),Vector3(0,1.16,0.02),frame)
	box(root,Vector3(1.36,0.04,0.11),Vector3(0,1.64,0.02),CYAN)
	box(root,Vector3(1.2,0.8,0.01),Vector3(0,1.16,0.07),NAVY)
	# Un nodo central y los demás unidos a él; uno está en alerta.
	var hub:=Vector2(0.0,1.16)
	var nodes:=[Vector2(-0.44,1.42),Vector2(-0.48,1.06),Vector2(-0.24,0.86),Vector2(0.22,0.88),Vector2(0.47,1.1),Vector2(0.38,1.44),Vector2(-0.06,1.47)]
	for i in nodes.size():
		var p:Vector2=nodes[i]
		for pair in [[hub,p],[p,nodes[(i+1)%nodes.size()]]]:
			if pair[0]!=hub and i%2:continue
			var gap:Vector2=pair[1]-pair[0]
			var middle:Vector2=(pair[0]+pair[1])/2
			box(root,Vector3(gap.length(),0.014,0.005),Vector3(middle.x,middle.y,0.078),PAPER if pair[0]==hub else METAL).rotation.z=gap.angle()
		box(root,Vector3(0.1,0.1,0.014),Vector3(p.x,p.y,0.082),NIGHT)
		lit(root,Vector3(0.07,0.07,0.012),Vector3(p.x,p.y,0.086),RED if i==4 else MINT)
	box(root,Vector3(0.18,0.18,0.016),Vector3(hub.x,hub.y,0.084),NIGHT)
	lit(root,Vector3(0.13,0.13,0.014),Vector3(hub.x,hub.y,0.088),CYAN)
	box(root,Vector3(0.24,0.06,0.006),Vector3(0.44,0.81,0.078),PAPER)
	box(root,Vector3(0.16,0.015,0.008),Vector3(0.44,0.81,0.079),INK)
	box(root,Vector3(0.7,0.05,0.04),Vector3(0,1.16,-0.045),SLATE_DARK)
