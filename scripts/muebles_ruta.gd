extends "res://scripts/muebles_3d.gd"
# Muebles de Ruta Sur y los de taller y red que comparten las demás sedes.
const ORANGE=Color("f08a2c")
const ORANGE_DARK=Color("b5661f")
const SLATE=Color("54748c")
const SLATE_DARK=Color("3b5263")
const NIGHT=Color("191a2b")
const AMBER=Color("ffb347")

# Devuelve si el mueble existe aquí.
static func build(root:Node3D,asset:String) -> bool:
	match asset:
		"ruta_palet":pallet(root)
		"ruta_cinta":conveyor(root)
		"ruta_estante":shelving(root)
		"ruta_carro":trolley(root)
		"ruta_bascula":floor_scale(root)
		"ruta_control":control_desk(root)
		"ruta_barrera":barrier(root)
		"ruta_mapa":route_map(root)
		"banco":workbench(root)
		"impresora":printer(root)
		"rack":cabinet(root,1.85,11)
		"switch":cabinet(root,0.85,4)
		_:return false
	return true

static func pallet(root:Node3D) -> void:
	for z in [-0.5,0.0,0.5]:
		box(root,Vector3(1.3,0.03,0.12),Vector3(0,0.015,z),OAK_DARK)
		for x in [-0.58,0.0,0.58]:box(root,Vector3(0.13,0.09,0.12),Vector3(x,0.07,z),Color("8d5f3a"))
	for i in 7:box(root,Vector3(0.15,0.03,1.14),Vector3(-0.57+i*0.19,0.13,0),Color("e0b07a") if i%2 else OAK)
	carton(root,Vector3(0.56,0.4,0.5),Vector3(-0.3,0.145,-0.27),0.0)
	carton(root,Vector3(0.56,0.4,0.5),Vector3(0.3,0.145,-0.26),0.02)
	carton(root,Vector3(0.56,0.36,0.5),Vector3(-0.29,0.145,0.27),-0.02)
	carton(root,Vector3(0.56,0.4,0.5),Vector3(0.3,0.145,0.27),0.0)
	carton(root,Vector3(0.6,0.38,0.52),Vector3(0.05,0.56,-0.1),0.12)

static func conveyor(root:Node3D) -> void:
	for x in [-0.66,0.66]:
		for z in [-0.3,0.3]:
			box(root,Vector3(0.09,0.56,0.09),Vector3(x,0.28,z),INK)
			box(root,Vector3(0.15,0.03,0.15),Vector3(x,0.015,z),SLATE_DARK)
		box(root,Vector3(0.05,0.05,0.56),Vector3(x,0.2,0),INK)
	box(root,Vector3(1.6,0.1,0.7),Vector3(0,0.58,0),SLATE_DARK)
	for i in 13:box(root,Vector3(0.085,0.05,0.68),Vector3(-0.72+i*0.12,0.65,0),Color("9aa7c0"))
	for z in [-0.4,0.4]:
		box(root,Vector3(1.66,0.16,0.06),Vector3(0,0.66,z),ORANGE)
		box(root,Vector3(1.66,0.02,0.07),Vector3(0,0.575,z),ORANGE_DARK)
		for i in 7:box(root,Vector3(0.03,0.03,0.08),Vector3(-0.72+i*0.24,0.65,z),INK)
	# Motor y parada de emergencia.
	box(root,Vector3(0.34,0.2,0.34),Vector3(0.2,0.43,0),SLATE)
	box(root,Vector3(0.14,0.18,0.08),Vector3(0.6,0.49,0.45),INK)
	box(root,Vector3(0.07,0.07,0.05),Vector3(0.6,0.51,0.51),Color("e0463c"))
	carton(root,Vector3(0.46,0.32,0.42),Vector3(-0.1,0.68,-0.02),0.06)

static func shelving(root:Node3D) -> void:
	for x in [-0.63,0.63]:
		for z in [-0.28,0.28]:
			box(root,Vector3(0.07,1.95,0.07),Vector3(x,0.975,z),SLATE)
			box(root,Vector3(0.12,0.02,0.12),Vector3(x,0.01,z),SLATE_DARK)
		for i in 3:
			box(root,Vector3(0.03,0.03,0.5),Vector3(x,0.55+i*0.6,0),SLATE_DARK)
			var brace:=box(root,Vector3(0.025,0.025,0.7),Vector3(x,0.33+i*0.6,0),SLATE_DARK)
			brace.rotation.x=0.65 if i%2 else -0.65
	var left:=[Vector3(0.5,0.4,0.46),Vector3(0.44,0.34,0.46),Vector3(0.52,0.38,0.46)]
	var right:=[Vector3(0.46,0.32,0.44),Vector3(0.54,0.42,0.44),Vector3(0.42,0.3,0.44)]
	for s in 3:
		var y:=0.14+s*0.6
		for z in [-0.28,0.28]:box(root,Vector3(1.26,0.09,0.05),Vector3(0,y,z),ORANGE)
		box(root,Vector3(1.24,0.03,0.54),Vector3(0,y+0.05,0),Color("c9a071"))
		box(root,Vector3(0.14,0.05,0.01),Vector3(-0.3+s*0.25,y,0.31),PAPER)
		carton(root,left[s],Vector3(-0.31,y+0.065,0),[0.03,-0.08,0.0][s])
		carton(root,right[s],Vector3(0.3,y+0.065,0.01),[-0.05,0.02,0.12][s])

static func trolley(root:Node3D) -> void:
	for x in [-0.46,0.46]:
		for z in [-0.25,0.25]:
			var wheel:=Vector3(x,0.11,z)
			# Rueda de ocho lados con dos cajas cruzadas.
			box(root,Vector3(0.2,0.2,0.07),wheel,INK)
			box(root,Vector3(0.2,0.2,0.068),wheel,INK).rotation.z=PI/4
			box(root,Vector3(0.07,0.07,0.09),wheel,Color("9aa7c0"))
			box(root,Vector3(0.1,0.06,0.1),wheel+Vector3(0,0.12,0),SLATE_DARK)
	box(root,Vector3(1.24,0.08,0.7),Vector3(0,0.28,0),ORANGE)
	box(root,Vector3(1.16,0.012,0.62),Vector3(0,0.325,0),ORANGE_DARK)
	for z in [-0.28,0.28]:box(root,Vector3(0.06,0.72,0.06),Vector3(-0.58,0.66,z),INK)
	box(root,Vector3(0.05,0.05,0.5),Vector3(-0.58,0.6,0),INK)
	box(root,Vector3(0.09,0.09,0.66),Vector3(-0.58,1.03,0),ORANGE)
	carton(root,Vector3(0.48,0.36,0.5),Vector3(-0.25,0.332,0),0.04)
	carton(root,Vector3(0.46,0.28,0.48),Vector3(0.28,0.332,0.01),-0.06)
	carton(root,Vector3(0.32,0.22,0.34),Vector3(-0.22,0.7,0),0.3)

static func floor_scale(root:Node3D) -> void:
	box(root,Vector3(0.98,0.1,0.98),Vector3(0,0.06,0),ORANGE)
	box(root,Vector3(0.9,0.03,0.9),Vector3(0,0.12,0),INK)
	box(root,Vector3(0.84,0.04,0.84),Vector3(0,0.15,0),SLATE)
	for i in 5:box(root,Vector3(0.76,0.006,0.02),Vector3(0,0.172,-0.3+i*0.15),SLATE_DARK)
	box(root,Vector3(0.12,1.0,0.1),Vector3(0.2,0.62,-0.4),INK)
	box(root,Vector3(0.52,0.28,0.16),Vector3(0.2,1.2,-0.38),ORANGE)
	box(root,Vector3(0.54,0.03,0.18),Vector3(0.2,1.35,-0.38),ORANGE_DARK)
	box(root,Vector3(0.42,0.18,0.01),Vector3(0.2,1.22,-0.297),INK)
	# Marca 12 kilos.
	for i in 2:
		var group:=Node3D.new()
		group.position=Vector3(0.14+i*0.13,1.22,-0.288)
		group.scale=Vector3(0.55,0.55,1)
		root.add_child(group)
		digit(group,Vector3.ZERO,i+1,MINT)
	for i in 3:box(root,Vector3(0.05,0.025,0.01),Vector3(0.1+i*0.09,1.095,-0.297),Color("e0463c") if i==2 else PAPER)
	carton(root,Vector3(0.46,0.34,0.42),Vector3(-0.14,0.175,0.08),0.1)

static func control_desk(root:Node3D) -> void:
	legs(root,1.5,0.8,0.64,INK)
	box(root,Vector3(1.5,0.08,0.8),Vector3(0,0.68,0),SLATE)
	# Franja de seguridad en el canto.
	box(root,Vector3(1.5,0.07,0.01),Vector3(0,0.68,0.403),ORANGE)
	for i in 9:box(root,Vector3(0.07,0.068,0.012),Vector3(-0.667+i*0.1667,0.68,0.405),INK)
	box(root,Vector3(1.3,0.4,0.03),Vector3(0,0.44,-0.34),SLATE_DARK)
	monitor(root,Vector3(-0.12,0.72,-0.2),0.1)
	keyboard(root,Vector3(-0.14,0.735,0.16))
	box(root,Vector3(0.08,0.03,0.11),Vector3(0.17,0.735,0.18),CREAM)
	# Bandeja de guías, lector de códigos y radio.
	box(root,Vector3(0.34,0.06,0.42),Vector3(0.5,0.75,0.08),ORANGE)
	for i in 3:box(root,Vector3(0.26,0.008,0.34),Vector3(0.5,0.785+i*0.008,0.08),PAPER).rotation.y=i*0.05
	for i in 4:box(root,Vector3(0.16,0.003,0.012),Vector3(0.5,0.807,-0.02+i*0.05),Color("8e9ab5"))
	box(root,Vector3(0.07,0.14,0.07),Vector3(-0.6,0.79,0.16),INK)
	box(root,Vector3(0.09,0.06,0.15),Vector3(-0.6,0.88,0.18),ORANGE)
	box(root,Vector3(0.1,0.2,0.07),Vector3(-0.58,0.82,-0.2),INK)
	box(root,Vector3(0.015,0.16,0.015),Vector3(-0.61,0.98,-0.2),INK)
	lit(root,Vector3(0.05,0.03,0.005),Vector3(-0.58,0.87,-0.163),MINT)
	cup(root,Vector3(0.58,0.72,-0.24),ORANGE)

static func barrier(root:Node3D) -> void:
	for x in [-0.58,0.58]:
		box(root,Vector3(0.38,0.14,0.34),Vector3(x,0.07,0),SLATE)
		box(root,Vector3(0.3,0.03,0.26),Vector3(x,0.155,0),SLATE_DARK)
		box(root,Vector3(0.14,0.62,0.13),Vector3(x,0.46,0),ORANGE_DARK)
	box(root,Vector3(1.5,0.24,0.14),Vector3(0,0.82,0),ORANGE)
	box(root,Vector3(1.4,0.1,0.06),Vector3(0,0.42,0),ORANGE)
	for side in [-1,1]:
		for i in 6:box(root,Vector3(0.1,0.24,0.012),Vector3(-0.62+i*0.25,0.82,side*0.072),INK)
	box(root,Vector3(0.16,0.03,0.14),Vector3(-0.6,0.955,0),INK)
	lit(root,Vector3(0.12,0.12,0.1),Vector3(-0.6,1.03,0),Color("f0544c"))

static func route_map(root:Node3D) -> void:
	for x in [-0.5,0.5]:
		box(root,Vector3(0.1,1.6,0.08),Vector3(x,0.8,-0.07),SLATE)
		box(root,Vector3(0.16,0.05,0.34),Vector3(x,0.025,0),SLATE_DARK)
	box(root,Vector3(1.34,0.94,0.09),Vector3(0,1.16,0.02),ORANGE)
	box(root,Vector3(1.2,0.8,0.01),Vector3(0,1.16,0.07),Color("34456b"))
	# Cuadrícula, costa y una ruta con sus paradas.
	for i in 5:box(root,Vector3(0.006,0.8,0.004),Vector3(-0.4+i*0.2,1.16,0.077),Color("475a85"))
	for i in 3:box(root,Vector3(1.2,0.006,0.004),Vector3(0,0.96+i*0.2,0.077),Color("475a85"))
	for i in 6:
		var wide:=0.1+0.03*(i%3)
		box(root,Vector3(wide,0.134,0.004),Vector3(0.6-wide/2,0.827+i*0.133,0.078),Color("4f8f8a"))
	var stops:=[Vector2(-0.46,0.95),Vector2(-0.22,0.95),Vector2(-0.22,1.38),Vector2(0.04,1.38),Vector2(0.04,1.08),Vector2(0.34,1.08),Vector2(0.34,1.3)]
	for i in stops.size()-1:
		var a:Vector2=stops[i]
		var b:Vector2=stops[i+1]
		box(root,Vector3(absf(a.x-b.x)+0.025,absf(a.y-b.y)+0.025,0.008),Vector3((a.x+b.x)/2,(a.y+b.y)/2,0.08),PAPER)
	for i in [0,2,4,6]:box(root,Vector3(0.08,0.08,0.02),Vector3(stops[i].x,stops[i].y,0.084),AMBER)
	lit(root,Vector3(0.07,0.07,0.024),Vector3(stops[5].x,stops[5].y,0.084),MINT)
	box(root,Vector3(0.3,0.1,0.01),Vector3(-0.4,1.48,0.08),PAPER)
	box(root,Vector3(0.2,0.02,0.012),Vector3(-0.4,1.48,0.082),INK)

static func workbench(root:Node3D) -> void:
	legs(root,1.55,0.8,0.66,INK)
	box(root,Vector3(1.55,0.09,0.8),Vector3(0,0.7,0),Color("7f95b5"))
	box(root,Vector3(1.4,0.03,0.6),Vector3(0,0.22,0),SLATE_DARK)
	box(root,Vector3(0.42,0.2,0.3),Vector3(-0.4,0.335,0),Color("d9574f"))
	box(root,Vector3(0.2,0.03,0.04),Vector3(-0.4,0.46,0),INK)
	# Equipo abierto sobre una alfombrilla antiestática.
	box(root,Vector3(0.84,0.01,0.6),Vector3(-0.24,0.75,0),Color("3f6f86"))
	box(root,Vector3(0.66,0.1,0.48),Vector3(-0.26,0.805,-0.02),Color("3c3d5b"))
	box(root,Vector3(0.58,0.01,0.4),Vector3(-0.26,0.858,-0.02),Color("2f7a5d"))
	for p in [Vector2(-0.42,-0.1),Vector2(-0.2,-0.12),Vector2(-0.3,0.08),Vector2(-0.08,0.06)]:
		box(root,Vector3(0.1,0.025,0.08),Vector3(p.x,0.872,p.y),INK)
	box(root,Vector3(0.05,0.03,0.2),Vector3(-0.49,0.875,0.03),Color("ffcb71"))
	lit(root,Vector3(0.02,0.012,0.02),Vector3(-0.02,0.868,-0.15),MINT)
	# Destornillador, tornillos y multímetro.
	var driver:=Node3D.new()
	driver.position=Vector3(0.36,0.765,0.2)
	driver.rotation.y=0.35
	root.add_child(driver)
	box(driver,Vector3(0.16,0.04,0.04),Vector3(-0.08,0,0),AMBER)
	box(driver,Vector3(0.18,0.014,0.014),Vector3(0.09,0,0),Color("c8d0de"))
	for i in 4:box(root,Vector3(0.018,0.012,0.018),Vector3(0.28+i*0.05,0.752,0.3-0.02*(i%2)),Color("c8d0de"))
	box(root,Vector3(0.16,0.05,0.24),Vector3(0.56,0.77,-0.16),AMBER)
	box(root,Vector3(0.12,0.01,0.07),Vector3(0.56,0.797,-0.22),INK)
	box(root,Vector3(0.06,0.015,0.06),Vector3(0.56,0.797,-0.1),INK)

static func printer(root:Node3D) -> void:
	# Mueble bajo para que la bandeja quede a la altura de la mano.
	box(root,Vector3(0.78,0.44,0.62),Vector3(0,0.24,0),SLATE_DARK)
	box(root,Vector3(0.7,0.04,0.54),Vector3(0,0.02,0),INK)
	for x in [-0.19,0.19]:
		box(root,Vector3(0.35,0.36,0.015),Vector3(x,0.25,0.315),SLATE)
		box(root,Vector3(0.02,0.1,0.02),Vector3(x-signf(x)*0.13,0.3,0.33),PAPER)
	box(root,Vector3(0.74,0.36,0.58),Vector3(0,0.64,0),Color("aab5bd"))
	box(root,Vector3(0.78,0.04,0.62),Vector3(0,0.83,0),Color("d2dce6"))
	box(root,Vector3(0.5,0.1,0.02),Vector3(-0.04,0.7,0.29),INK)
	box(root,Vector3(0.4,0.012,0.3),Vector3(-0.04,0.665,0.38),PAPER).rotation.x=0.08
	box(root,Vector3(0.6,0.1,0.015),Vector3(0,0.53,0.293),Color("93a0aa"))
	box(root,Vector3(0.2,0.02,0.02),Vector3(0,0.54,0.303),INK)
	box(root,Vector3(0.62,0.06,0.48),Vector3(0,0.88,-0.03),Color("3c3d5b"))
	box(root,Vector3(0.42,0.015,0.34),Vector3(0,0.917,-0.04),PAPER)
	box(root,Vector3(0.14,0.03,0.05),Vector3(0.28,0.86,0.27),INK)
	lit(root,Vector3(0.03,0.01,0.02),Vector3(0.25,0.878,0.27),MINT)

# Gabinete de red: alto para el rack y bajo para el switch.
static func cabinet(root:Node3D,tall:float,units:int) -> void:
	var metal:=Color("4a5570")
	box(root,Vector3(0.78,tall,0.72),Vector3(0,tall/2+0.03,-0.03),metal.darkened(0.25))
	box(root,Vector3(0.82,0.05,0.86),Vector3(0,tall+0.04,0),metal.lightened(0.12))
	box(root,Vector3(0.82,0.07,0.86),Vector3(0,0.035,0),INK)
	for x in [-0.385,0.385]:box(root,Vector3(0.05,tall,0.08),Vector3(x,tall/2+0.03,0.37),metal)
	box(root,Vector3(0.72,tall-0.06,0.02),Vector3(0,tall/2+0.03,0.335),NIGHT)
	var step:=(tall-0.14)/units
	for i in units:
		var y:=0.13+step*(i+0.5)
		box(root,Vector3(0.68,step*0.82,0.03),Vector3(0,y,0.35),Color("2a2c44") if i%3 else Color("343852"))
		box(root,Vector3(0.02,step*0.5,0.03),Vector3(0.31,y,0.37),Color("8e9ab5"))
		for k in 5:lit(root,Vector3(0.022,0.022,0.01),Vector3(-0.29+k*0.055,y+0.015,0.368),AMBER if (k+i*2)%4==0 else MINT)
		for k in 6:
			if i%3==1:box(root,Vector3(0.03,0.03,0.01),Vector3(0.03+k*0.042,y,0.368),INK)
			else:box(root,Vector3(0.018,step*0.45,0.008),Vector3(0.03+k*0.042,y,0.368),NIGHT)
		if i%3==1:
			# Cables entre puertos vecinos.
			box(root,Vector3(0.018,step*1.1,0.018),Vector3(0.072,y-step*0.5,0.385),Color("4d82c4"))
			box(root,Vector3(0.018,step*0.9,0.018),Vector3(0.156,y-step*0.4,0.385),AMBER)
	# Rejillas a los lados y por detrás.
	for i in int((tall-0.2)/0.14):
		for x in [-0.392,0.392]:box(root,Vector3(0.008,0.02,0.46),Vector3(x,0.2+i*0.14,-0.05),INK)
		box(root,Vector3(0.56,0.02,0.008),Vector3(0,0.2+i*0.14,-0.393),INK)
