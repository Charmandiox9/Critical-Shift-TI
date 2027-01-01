extends "res://scripts/muebles_3d.gd"
# Las siete herramientas de la mochila, en el orden de carrera.gd TOOLS. Centradas en el punto por donde se toman.
const YELLOW=Color("ffcb71")
const TEAL=Color("2f9fa6")
const GREY=Color("8e9ab5")
# Cómo descansa cada una en la mano derecha en primera persona: [lugar, giro].
const GRIP=[[Vector3(0,0.035,-0.05),Vector3(0.25,0.15,0)],[Vector3(-0.1,0.05,-0.07),Vector3(0.75,0.25,0.1)],[Vector3(0,0.02,-0.06),Vector3(-0.95,0.15,0)],
	[Vector3(-0.01,0.05,-0.08),Vector3(0.35,0.3,0.1)],[Vector3(-0.01,0.08,-0.05),Vector3(-0.25,0.2,0)],[Vector3(0,0.05,-0.09),Vector3(0.5,0.35,0)],[Vector3(-0.05,0.08,-0.07),Vector3(1.0,0.2,0.05)],[Vector3(0,0.085,-0.05),Vector3(-0.1,0.2,0)]]

static func tool(i:int,held:=false) -> Node3D:
	var key:="herramienta %d %s"%[i,held]
	return once(key,_make.bind(i),held)

static func cup_of_water() -> Node3D:
	return once("vaso",func(root):
		tube(root,0.028,0.036,0.1,Vector3(0,0.02,0),PAPER)
		tube(root,0.032,0.032,0.004,Vector3(0,0.07,0),Color("7cc4ea")),true)

static func coffee_cup(root:Node3D) -> void:
	tube(root,0.03,0.041,0.11,Vector3.ZERO,PAPER)
	tube(root,0.037,0.04,0.045,Vector3(0,0.002,0),Color("a8633a"))
	tube(root,0.043,0.043,0.012,Vector3(0,0.06,0),INK)
	tube(root,0.034,0.039,0.012,Vector3(0,0.071,0),INK)
	box(root,Vector3(0.012,0.004,0.006),Vector3(0,0.079,-0.024),PAPER)

static func _make(root:Node3D,i:int) -> void:
	match i:
		0:mouse(root)
		1:board(root)
		2:driver(root)
		3:cable(root)
		4:tester(root)
		5:stick(root)
		6:book(root)
		7:coffee_cup(root)

static func mouse(root:Node3D) -> void:
	round_box(root,Vector3(0.074,0.03,0.122),Vector3(0,0.01,0),TEAL,3.5)
	round_box(root,Vector3(0.07,0.056,0.118),Vector3(0,0.018,0),PAPER,2.5)
	# Separación de los botones y rueda.
	box(root,Vector3(0.003,0.02,0.036),Vector3(0,0.034,-0.034),INK).rotation.x=-0.3
	round_box(root,Vector3(0.011,0.022,0.026),Vector3(0,0.039,-0.03),INK)
	for k in 5:round_box(root,Vector3(0.008,0.008,0.034),Vector3(0.004*(k%2)-0.002,0.012,-0.068-k*0.025),INK).rotation.y=0.22*(1 if k%2 else -1)

static func board(root:Node3D) -> void:
	box(root,Vector3(0.37,0.02,0.15),Vector3.ZERO,INK)
	box(root,Vector3(0.375,0.008,0.155),Vector3(0,-0.008,0),TEAL)
	for r in 4:
		for k in 12:
			if r==3 and k in range(3,9):continue
			box(root,Vector3(0.024,0.012,0.026),Vector3(-0.16+k*0.029,0.015,-0.05+r*0.033),PAPER if (k+r)%7 else MINT)
	box(root,Vector3(0.168,0.012,0.026),Vector3(-0.001,0.015,0.049),PAPER)

static func driver(root:Node3D) -> void:
	for k in 2:box(root,Vector3(0.036,0.12,0.036),Vector3(0,-0.01,0),Color("e8684a")).rotation.y=k*PI/4
	for y in [-0.05,-0.01,0.03]:box(root,Vector3(0.043,0.01,0.043),Vector3(0,y,0),INK)
	box(root,Vector3(0.026,0.02,0.026),Vector3(0,0.058,0),YELLOW)
	box(root,Vector3(0.012,0.14,0.012),Vector3(0,0.135,0),GREY)
	box(root,Vector3(0.02,0.022,0.006),Vector3(0,0.212,0),GREY)

static func cable(root:Node3D) -> void:
	var blue:=Color("4d9be0")
	for turn in 3:
		for k in 14:
			var a:=k*TAU/14
			box(root,Vector3(0.034,0.012,0.012),Vector3(sin(a)*(0.068+turn*0.003),-0.012+turn*0.013,cos(a)*(0.068+turn*0.003)),blue if turn%2==0 else blue.darkened(0.15)).rotation.y=a
	for side in [-1,1]:
		box(root,Vector3(0.012,0.012,0.06),Vector3(side*0.03,0.03,0.085),blue).rotation.y=side*0.3
		box(root,Vector3(0.024,0.02,0.032),Vector3(side*0.04,0.03,0.125),PAPER).rotation.y=side*0.3
		box(root,Vector3(0.018,0.006,0.02),Vector3(side*0.045,0.042,0.132),YELLOW).rotation.y=side*0.3
	box(root,Vector3(0.03,0.05,0.03),Vector3(0,0,-0.07),INK)

static func tester(root:Node3D) -> void:
	box(root,Vector3(0.09,0.17,0.034),Vector3.ZERO,YELLOW)
	for y in [-0.08,0.08]:box(root,Vector3(0.098,0.024,0.042),Vector3(0,y,0),INK)
	box(root,Vector3(0.07,0.055,0.006),Vector3(0,0.035,0.018),INK)
	for k in 5:lit(root,Vector3(0.007,0.01+0.006*k,0.003),Vector3(-0.022+k*0.011,0.022+0.003*k,0.0225),MINT)
	for k in 6:box(root,Vector3(0.015,0.012,0.008),Vector3(-0.022+(k%3)*0.022,-0.018-int(k/3)*0.022,0.02),[Color("57cfa3"),GREY,Color("e8684a")][k%3])
	box(root,Vector3(0.012,0.05,0.012),Vector3(-0.026,0.11,0),INK)
	box(root,Vector3(0.016,0.016,0.016),Vector3(-0.026,0.138,0),Color("e8684a"))

static func stick(root:Node3D) -> void:
	box(root,Vector3(0.042,0.02,0.085),Vector3.ZERO,TEAL)
	box(root,Vector3(0.043,0.008,0.03),Vector3(0,0.008,0.02),INK)
	box(root,Vector3(0.03,0.012,0.036),Vector3(0,0,-0.06),Color("b9c4d8"))
	for x in [-0.008,0.008]:box(root,Vector3(0.007,0.002,0.007),Vector3(x,0.007,-0.064),INK)
	lit(root,Vector3(0.01,0.003,0.01),Vector3(0,0.011,-0.02),MINT)
	box(root,Vector3(0.022,0.01,0.012),Vector3(0,0,0.048),GREY)

static func book(root:Node3D) -> void:
	box(root,Vector3(0.17,0.034,0.225),Vector3.ZERO,PAPER)
	for y in [-0.02,0.02]:box(root,Vector3(0.182,0.008,0.238),Vector3(0.002,y,0),Color("3f6fa3"))
	box(root,Vector3(0.012,0.046,0.238),Vector3(-0.088,0,0),Color("2f5480"))
	box(root,Vector3(0.11,0.003,0.05),Vector3(0.005,0.0255,-0.055),PAPER)
	box(root,Vector3(0.075,0.003,0.01),Vector3(0.005,0.0275,-0.055),INK)
	for k in 3:box(root,Vector3(0.03,0.003,0.03),Vector3(-0.04+k*0.045,0.0255,0.04),[YELLOW,MINT,Color("e8684a")][k])
	box(root,Vector3(0.014,0.004,0.05),Vector3(0.05,-0.0,0.135),Color("e8684a"))
