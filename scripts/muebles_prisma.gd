extends "res://scripts/muebles_3d.gd"
# Muebles del estudio audiovisual Prisma Digital.
const VIOLET=Color("8d5bd6")
const VIOLET_DARK=Color("553380")
const LILAC=Color("c793ea")
const PINK=Color("ff62ad")
const CYAN=Color("57d8ff")
const NIGHT=Color("20203a")
const METAL=Color("8e9ab5")

# Devuelve si el mueble existe aquí.
static func build(root:Node3D,asset:String) -> bool:
	match asset:
		"prisma_mesa":edit_desk(root)
		"prisma_camara":camera(root)
		"prisma_foco":softbox(root)
		"prisma_altavoz":speaker(root)
		"prisma_mezcla":mixer(root)
		"prisma_neon":neon_sign(root)
		"prisma_sofa":couch(root)
		"prisma_panel":acoustic_panel(root)
		_:return false
	return true

# Aro hecho con tramos rectos, de cara a +Z.
static func ring(root:Node3D,at:Vector3,radius:float,thick:float,deep:float,color:Color,glow:=false,sides:=12) -> void:
	var group:=Node3D.new()
	group.position=at
	root.add_child(group)
	var size:=Vector3(TAU*radius/sides*1.12,thick,deep)
	for i in sides:
		var turn:=i*TAU/sides
		var place:=Vector3(-sin(turn),cos(turn),0)*radius
		if glow:lit(group,size,place,color)
		else:box(group,size,place,color)
		(group.get_child(i) as Node3D).rotation.z=turn

# Disco relleno con cajas giradas.
static func disc(root:Node3D,at:Vector3,radius:float,deep:float,color:Color) -> void:
	for i in 4:box(root,Vector3(radius*1.84,radius*0.76,deep),at,color).rotation.z=i*PI/4

static func tripod(root:Node3D,tall:float) -> void:
	box(root,Vector3(0.07,tall-0.3,0.07),Vector3(0,(tall+0.3)/2,0),INK)
	box(root,Vector3(0.12,0.07,0.12),Vector3(0,tall*0.62,0),METAL)
	for i in 3:
		var leg:=Node3D.new()
		leg.position.y=tall*0.6
		leg.rotation.y=i*TAU/3+0.5
		root.add_child(leg)
		var long:=tall*0.6/cos(0.5)
		var rod:=box(leg,Vector3(0.045,long,0.045),Vector3(0,-tall*0.3,sin(0.5)*long/2),INK)
		rod.rotation.x=-0.5
		var inner:=box(leg,Vector3(0.02,long*0.5,0.05),Vector3(0,-tall*0.4,sin(0.5)*long*0.667),METAL)
		inner.rotation.x=-0.5
		box(leg,Vector3(0.07,0.03,0.09),Vector3(0,-tall*0.6+0.015,sin(0.5)*long),INK)

static func edit_desk(root:Node3D) -> void:
	legs(root,1.5,0.82,0.64,INK)
	box(root,Vector3(1.5,0.08,0.82),Vector3(0,0.68,0),VIOLET)
	box(root,Vector3(1.5,0.03,0.7),Vector3(0,0.63,0),VIOLET_DARK)
	lit(root,Vector3(1.5,0.025,0.012),Vector3(0,0.68,0.413),PINK)
	box(root,Vector3(1.3,0.32,0.03),Vector3(0,0.48,-0.34),VIOLET_DARK)
	monitor(root,Vector3(-0.33,0.72,-0.2),0.16)
	monitor(root,Vector3(0.33,0.72,-0.2),-0.16)
	# Teclado de edición: cada grupo de teclas con su color.
	box(root,Vector3(0.6,0.025,0.19),Vector3(-0.1,0.733,0.17),INK)
	for r in 3:
		for k in 9:
			box(root,Vector3(0.05,0.018,0.042),Vector3(-0.348+k*0.062,0.752,0.115+r*0.054),[CYAN,PINK,CREAM][(k/2+r)%3])
	# Tableta con lápiz, audífonos y disco externo.
	box(root,Vector3(0.3,0.018,0.24),Vector3(0.44,0.73,0.17),INK)
	box(root,Vector3(0.24,0.004,0.18),Vector3(0.44,0.741,0.17),Color("3c3d5b"))
	box(root,Vector3(0.15,0.014,0.014),Vector3(0.47,0.751,0.19),PAPER).rotation.y=0.6
	var phones:=Node3D.new()
	phones.position=Vector3(-0.6,0.75,0.14)
	phones.rotation=Vector3(-PI/2,0,0.3)
	root.add_child(phones)
	for i in 5:
		var turn:=-PI/2+i*PI/4
		box(phones,Vector3(0.075,0.022,0.03),Vector3(-sin(turn),cos(turn),0)*0.085,INK).rotation.z=turn
	for side in [-1,1]:box(phones,Vector3(0.04,0.09,0.06),Vector3(side*0.085,-0.04,0),PINK)
	box(root,Vector3(0.12,0.04,0.17),Vector3(0.64,0.74,-0.14),METAL)
	lit(root,Vector3(0.02,0.006,0.02),Vector3(0.62,0.763,-0.08),CYAN)

static func camera(root:Node3D) -> void:
	tripod(root,1.12)
	box(root,Vector3(0.24,0.05,0.2),Vector3(0,1.14,0),METAL)
	# El cuerpo apunta hacia +X, como en el dibujo.
	box(root,Vector3(0.66,0.28,0.26),Vector3(-0.06,1.31,0),Color("3a3b57"))
	box(root,Vector3(0.5,0.16,0.012),Vector3(-0.08,1.32,0.134),INK)
	box(root,Vector3(0.28,0.06,0.13),Vector3(-0.02,1.53,0),VIOLET)
	for x in [-0.12,0.08]:box(root,Vector3(0.04,0.06,0.06),Vector3(x,1.47,0),INK)
	box(root,Vector3(0.18,0.2,0.2),Vector3(0.34,1.31,0),INK)
	box(root,Vector3(0.16,0.26,0.3),Vector3(0.49,1.31,0),VIOLET)
	box(root,Vector3(0.012,0.2,0.24),Vector3(0.573,1.31,0),INK)
	lit(root,Vector3(0.012,0.12,0.12),Vector3(0.58,1.31,0),CYAN)
	box(root,Vector3(0.18,0.02,0.34),Vector3(0.5,1.45,0),INK)
	# Visor, pantalla lateral, batería y piloto rojo de grabación.
	box(root,Vector3(0.14,0.09,0.09),Vector3(-0.42,1.4,0.02),INK)
	box(root,Vector3(0.1,0.18,0.18),Vector3(-0.43,1.26,0),VIOLET_DARK)
	box(root,Vector3(0.24,0.16,0.02),Vector3(0.0,1.36,0.25),INK)
	lit(root,Vector3(0.2,0.12,0.006),Vector3(0.0,1.36,0.263),Color("3f86a8"))
	box(root,Vector3(0.03,0.03,0.12),Vector3(0.0,1.4,0.18),INK)
	lit(root,Vector3(0.035,0.035,0.012),Vector3(-0.33,1.41,0.134),Color("ff4f4f"))
	box(root,Vector3(0.34,0.03,0.03),Vector3(-0.28,1.13,0.1),INK).rotation.z=0.35

static func softbox(root:Node3D) -> void:
	tripod(root,1.15)
	var head:=Node3D.new()
	head.position=Vector3(0,1.42,0.02)
	head.rotation.x=0.14
	root.add_child(head)
	# Hexágono: marco violeta, tela blanca y centro cálido.
	for i in 3:
		var turn:=i*PI/3
		box(head,Vector3(0.86,0.5,0.1),Vector3.ZERO,VIOLET).rotation.z=turn
		lit(head,Vector3(0.74,0.43,0.012),Vector3(0,0,0.052+i*0.0004),Color("fbe6fb"))
		(head.get_child(-1) as Node3D).rotation.z=turn
		lit(head,Vector3(0.5,0.29,0.012),Vector3(0,0,0.06+i*0.0004),Color("fff1d2"))
		(head.get_child(-1) as Node3D).rotation.z=turn
		box(head,Vector3(0.56,0.32,0.12),Vector3(0,0,-0.1),VIOLET_DARK).rotation.z=turn
	box(head,Vector3(0.2,0.2,0.24),Vector3(0,0,-0.26),INK)
	for i in 3:box(head,Vector3(0.21,0.015,0.03),Vector3(0,0.05-i*0.05,-0.33),METAL)
	box(head,Vector3(0.06,0.2,0.08),Vector3(0,-0.2,-0.2),INK)
	# Cable que baja hasta el suelo.
	box(root,Vector3(0.02,1.05,0.02),Vector3(0.05,0.62,-0.14),INK).rotation.x=0.1

static func speaker(root:Node3D) -> void:
	for x in [-0.26,0.26]:
		for z in [-0.2,0.2]:box(root,Vector3(0.09,0.05,0.09),Vector3(x,0.025,z),INK)
	box(root,Vector3(0.72,1.14,0.6),Vector3(0,0.62,0),VIOLET)
	box(root,Vector3(0.74,0.04,0.62),Vector3(0,1.2,0),VIOLET.lightened(0.15))
	box(root,Vector3(0.62,1.02,0.02),Vector3(0,0.62,0.305),NIGHT)
	# Parlante grande y agudo, con sus aros encendidos.
	disc(root,Vector3(0,0.42,0.32),0.2,0.015,Color("3f4262"))
	disc(root,Vector3(0,0.42,0.33),0.07,0.03,NIGHT)
	ring(root,Vector3(0,0.42,0.325),0.23,0.035,0.03,PINK,true)
	disc(root,Vector3(0,0.9,0.32),0.09,0.015,Color("3f4262"))
	disc(root,Vector3(0,0.9,0.33),0.035,0.03,NIGHT)
	ring(root,Vector3(0,0.9,0.325),0.11,0.028,0.03,PINK,true)
	for x in [-0.28,0.28]:
		for y in [0.15,1.09]:box(root,Vector3(0.025,0.025,0.012),Vector3(x,y,0.318),METAL)
	# Panel trasero con disipador, conectores y asas a los lados.
	box(root,Vector3(0.44,0.5,0.015),Vector3(0,0.5,-0.305),INK)
	for i in 7:box(root,Vector3(0.36,0.02,0.03),Vector3(0,0.46+i*0.045,-0.318),METAL.darkened(0.4))
	for i in 3:box(root,Vector3(0.05,0.05,0.02),Vector3(-0.1+i*0.1,0.34,-0.318),METAL)
	for x in [-0.363,0.363]:box(root,Vector3(0.015,0.06,0.24),Vector3(x,0.86,0),VIOLET_DARK)

static func mixer(root:Node3D) -> void:
	legs(root,1.5,0.8,0.6,INK)
	box(root,Vector3(1.5,0.14,0.8),Vector3(0,0.67,0),VIOLET)
	box(root,Vector3(1.4,0.015,0.7),Vector3(0,0.745,0),NIGHT)
	var knobs:=[Color("ffb347"),MINT,PINK]
	for k in 11:
		var x:=-0.62+k*0.124
		# Tres perillas, silencio y un deslizador por canal.
		for r in 3:
			box(root,Vector3(0.05,0.035,0.05),Vector3(x,0.77,-0.2+r*0.085),knobs[r])
			box(root,Vector3(0.01,0.006,0.03),Vector3(x,0.79,-0.21+r*0.085),PAPER)
		if k%3==0:lit(root,Vector3(0.04,0.015,0.025),Vector3(x,0.757,0.045),Color("ff5b5b"))
		else:box(root,Vector3(0.04,0.015,0.025),Vector3(x,0.757,0.045),Color("5b5d7c"))
		box(root,Vector3(0.016,0.005,0.24),Vector3(x,0.754,0.2),METAL)
		box(root,Vector3(0.055,0.03,0.035),Vector3(x,0.768,0.13+0.14*fmod(k*0.37,1.0)),PAPER)
	# Puente de medidores.
	box(root,Vector3(1.44,0.3,0.1),Vector3(0,0.89,-0.35),Color("3a3b57"))
	box(root,Vector3(1.46,0.03,0.13),Vector3(0,1.05,-0.35),INK)
	for k in 11:
		var level:int=[3,5,6,2,4,6,3,5,4,2,5][k]
		for i in 6:
			var spot:=Vector3(-0.62+k*0.124,0.8+i*0.036,-0.297)
			if i<level:lit(root,Vector3(0.05,0.024,0.008),spot,Color("ffb347") if i==5 else MINT)
			else:box(root,Vector3(0.05,0.024,0.008),spot,NIGHT)
	for i in 5:box(root,Vector3(0.05,0.05,0.02),Vector3(-0.4+i*0.2,0.9,-0.408),METAL)

static func neon_sign(root:Node3D) -> void:
	box(root,Vector3(1.24,0.16,0.4),Vector3(0,0.08,0),VIOLET)
	box(root,Vector3(1.16,0.02,0.32),Vector3(0,0.17,0),VIOLET.lightened(0.15))
	box(root,Vector3(1.16,1.24,0.08),Vector3(0,0.8,-0.04),Color("2c1d45"))
	box(root,Vector3(1.2,0.04,0.1),Vector3(0,1.43,-0.04),VIOLET_DARK)
	for x in [-0.59,0.59]:box(root,Vector3(0.03,1.24,0.1),Vector3(x,0.8,-0.04),VIOLET_DARK)
	# Dos triángulos de neón cruzados, el logo de Prisma.
	var strokes:=[
		[Vector2(-0.38,1.18),Vector2(-0.38,0.78),PINK],[Vector2(-0.38,0.84),Vector2(0.36,0.84),PINK],[Vector2(-0.38,1.18),Vector2(0.02,0.86),PINK],
		[Vector2(-0.34,0.76),Vector2(0.38,0.76),CYAN],[Vector2(0.38,0.8),Vector2(0.38,0.42),CYAN],[Vector2(0.38,0.42),Vector2(-0.02,0.74),CYAN]]
	for s in strokes:
		var gap:Vector2=s[1]-s[0]
		var middle:Vector2=(s[0]+s[1])/2
		lit(root,Vector3(gap.length()+0.035,0.04,0.035),Vector3(middle.x,middle.y,0.045),s[2])
		(root.get_child(-1) as Node3D).rotation.z=gap.angle()
	for p in [Vector2(-0.38,1.0),Vector2(0.15,0.84),Vector2(-0.15,0.76),Vector2(0.38,0.58)]:
		box(root,Vector3(0.03,0.06,0.05),Vector3(p.x,p.y,0.02),METAL)
	# Transformador y cable por detrás.
	box(root,Vector3(0.3,0.16,0.1),Vector3(0.25,0.3,-0.13),INK)
	box(root,Vector3(0.02,0.5,0.02),Vector3(0.25,0.6,-0.09),METAL)
	for x in [-0.4,0.4]:box(root,Vector3(0.05,1.0,0.04),Vector3(x,0.68,-0.1),VIOLET_DARK)

static func couch(root:Node3D) -> void:
	for x in [-0.6,0.6]:
		for z in [-0.3,0.3]:box(root,Vector3(0.08,0.07,0.08),Vector3(x,0.035,z),INK)
	box(root,Vector3(1.44,0.26,0.84),Vector3(0,0.2,0),VIOLET_DARK)
	lit(root,Vector3(1.42,0.025,0.012),Vector3(0,0.16,0.424),CYAN)
	for x in [-0.29,0.29]:
		box(root,Vector3(0.56,0.14,0.62),Vector3(x,0.4,0.1),LILAC)
		box(root,Vector3(0.52,0.02,0.02),Vector3(x,0.34,0.412),VIOLET)
		var pad:=box(root,Vector3(0.54,0.36,0.13),Vector3(x,0.64,-0.24),LILAC.darkened(0.12))
		pad.rotation.x=-0.12
	box(root,Vector3(1.4,0.6,0.16),Vector3(0,0.56,-0.37),VIOLET)
	box(root,Vector3(1.42,0.05,0.2),Vector3(0,0.87,-0.37),Color("a973ea"))
	for x in [-0.64,0.64]:
		box(root,Vector3(0.17,0.36,0.78),Vector3(x,0.45,0.04),VIOLET)
		box(root,Vector3(0.2,0.05,0.82),Vector3(x,0.645,0.04),Color("a973ea"))
	var cushion:=box(root,Vector3(0.32,0.3,0.11),Vector3(-0.32,0.62,-0.08),PINK)
	cushion.rotation=Vector3(-0.32,0.15,-0.1)
	# Control olvidado en el asiento.
	box(root,Vector3(0.05,0.02,0.16),Vector3(0.34,0.48,0.2),INK).rotation.y=0.5

static func acoustic_panel(root:Node3D) -> void:
	box(root,Vector3(1.2,0.1,0.44),Vector3(0,0.05,0),INK)
	box(root,Vector3(1.14,1.5,0.07),Vector3(0,0.85,-0.05),NIGHT)
	# Espuma en cuñas: cada bloque alterna el sentido.
	var tones:=[VIOLET_DARK,Color("7a4bb5"),Color("84549c")]
	for r in 8:
		for k in 6:
			var at:=Vector3(-0.45+k*0.18,0.2+r*0.18,0.0)
			var tone:Color=tones[(r+k*2)%3]
			box(root,Vector3(0.172,0.172,0.05),at+Vector3(0,0,0.01),tone)
			var flat:=(r+k)%2==0
			for i in 3:
				var shift:=(i-1)*0.057
				box(root,Vector3(0.168,0.03,0.05) if flat else Vector3(0.03,0.168,0.05),at+(Vector3(0,shift,0.055) if flat else Vector3(shift,0,0.055)),tone.lightened(0.1))
	box(root,Vector3(1.18,0.04,0.12),Vector3(0,1.62,-0.02),VIOLET)
	for x in [-0.4,0.4]:
		box(root,Vector3(0.06,1.4,0.04),Vector3(x,0.8,-0.1),METAL.darkened(0.35))
		box(root,Vector3(0.05,0.5,0.05),Vector3(x,0.3,-0.15),METAL.darkened(0.35)).rotation.x=0.25
