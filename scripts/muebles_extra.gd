extends "res://scripts/muebles_3d.gd"
# Más muebles: cafetería, descanso, capacitación, puestos de trabajo, pasillos, techo y ascensor.
# Mismas convenciones que muebles_decor.gd: «d_» de piso, «w_» de pared, y además «c_» cuelga del techo con y=0 arriba.
const ACCENT=[Color("2c8f6d"),Color("f08a2c"),Color("8b5cd6"),Color("2f8fb8")]
const LIGHT=[Color("57cfa3"),Color("ffb347"),Color("c9a6f5"),Color("7fd8ef")]
const METAL=Color("8e9ab5")
const DARK=Color("3b4156")
const SOIL=Color("6b4b3a")
const SIZE={"d_puesto":Vector3(1.3,0.66,1.2),"d_sofa":Vector3(1.6,0.78,0.8),"d_butaca":Vector3(0.84,0.78,0.85),"d_bistro":Vector3(1.5,0.62,0.95),
	"d_centro":Vector3(0.95,0.6,0.42),"d_nevera":Vector3(0.66,0.64,1.75),"d_barra":Vector3(1.6,0.6,1.3),"d_biombo":Vector3(1.3,0.14,1.35),
	"d_palma":Vector3(0.62,0.62,1.9),"d_impresora":Vector3(0.66,0.58,1.0),"d_librero":Vector3(1.05,0.36,1.75),"d_futbolin":Vector3(1.35,0.75,0.95),
	"d_arcade":Vector3(0.68,0.74,1.75),"d_pufs":Vector3(1.2,0.62,0.45),"d_maqueta":Vector3(1.1,0.75,0.95),"d_torre":Vector3(0.62,0.72,1.9),
	"d_expo":Vector3(0.9,0.4,1.5),"d_columna":Vector3(0.44,0.44,1.5),"d_filas":Vector3(1.5,0.5,0.9),"d_atriles":Vector3(0.55,0.45,1.15)}

static func build(root:Node3D,asset:String) -> bool:
	var firm:=int(asset.get_slice(":",1)) if ":" in asset else 0
	var main:Color=ACCENT[firm]
	var soft:Color=LIGHT[firm]
	match asset.get_slice(":",0):
		"cafe":barista(root)
		"sofa","d_sofa":sofa(root,main,soft,1.6)
		"d_butaca":sofa(root,main,soft,0.84)
		"d_puesto":station(root,main,soft)
		"d_bistro":bistro(root,main)
		"d_centro":low_table(root,main)
		"d_nevera":fridge(root)
		"d_barra":kitchen(root,main)
		"d_biombo":divider(root,main,soft)
		"d_palma":palm(root,main)
		"d_impresora":printer(root)
		"d_librero":books(root,main,soft)
		"d_futbolin":foosball(root,main)
		"d_arcade":arcade(root,main,soft)
		"d_pufs":
			for x in [-0.3,0.3]:
				round_box(root,Vector3(0.58,0.44,0.56),Vector3(x,0.21,0),main if x<0 else soft,2.3)
				round_box(root,Vector3(0.1,0.03,0.1),Vector3(x,0.435,0),INK)
		"d_maqueta":mock_up(root,main)
		"d_torre":tower(root,soft)
		"d_expo":display(root,main,soft)
		"d_columna":
			round_box(root,Vector3(0.42,0.95,0.42),Vector3(0,0.46,0),CREAM,4.0)
			bush(root,Vector3(0,1.15,0),0.52)
		"d_filas":
			for x in [-0.5,0.0,0.5]:chair_simple(root,Vector3(x,0,0),main)
		"d_atriles":lectern(root,main)
		"w_menu":menu_board(root,main)
		"w_plantas":hanging_plants(root)
		"w_banderin":banner(root,main,soft)
		"w_notas":sticky_notes(root,soft)
		"c_ducto":duct(root)
		"c_bandeja":cable_tray(root,main)
		"c_colgante":pendant(root,main)
		"c_rejilla":
			box(root,Vector3(0.58,0.03,0.58),Vector3(0,-0.015,0),Color("d5dae4"))
			for k in 6:box(root,Vector3(0.48,0.012,0.03),Vector3(0,-0.035,-0.2+k*0.08),METAL)
		"c_detector":
			tube(root,0.07,0.08,0.04,Vector3(0,-0.02,0),PAPER)
			lit(root,Vector3(0.014,0.006,0.014),Vector3(0.03,-0.043,0),Color("ff5b4e"))
		_:return false
	return true

static func barista(root:Node3D) -> void:
	box(root,Vector3(1.24,0.1,0.56),Vector3(0,0.05,-0.02),INK)
	box(root,Vector3(1.3,0.74,0.6),Vector3(0,0.46,0),Color("7a5236"))
	for i in 9:box(root,Vector3(0.1,0.66,0.02),Vector3(-0.56+i*0.14,0.47,0.305),OAK if i%2 else OAK_DARK)
	round_box(root,Vector3(1.42,0.07,0.72),Vector3(0,0.86,0),PAPER,6.0)
	# Máquina de espresso.
	round_box(root,Vector3(0.6,0.16,0.42),Vector3(-0.28,0.97,-0.05),METAL,5.0)
	round_box(root,Vector3(0.6,0.2,0.42),Vector3(-0.28,1.3,-0.05),Color("d2554c"),4.5)
	box(root,Vector3(0.52,0.2,0.1),Vector3(-0.28,1.13,-0.19),INK)
	for x in [-0.42,-0.16]:
		tube(root,0.035,0.045,0.05,Vector3(x,1.19,0.03),METAL)
		round_box(root,Vector3(0.03,0.03,0.18),Vector3(x,1.18,0.13),INK,3.0)
		mug(root,Vector3(x,1.05,0.03),PAPER)
		tube(root,0.03,0.03,0.015,Vector3(x+0.06,1.34,0.16),PAPER).rotation.x=PI/2
	for i in 5:tube(root,0.035,0.045,0.07,Vector3(-0.5+i*0.11,1.435,-0.05),[PAPER,Color("57cfa3"),PAPER,Color("ffcb71"),PAPER][i])
	lit(root,Vector3(0.1,0.02,0.01),Vector3(-0.28,1.31,0.165),MINT)
	# Molinillo, pasteles bajo campana y propinas.
	tube(root,0.07,0.07,0.2,Vector3(0.14,0.99,-0.14),INK)
	tube(root,0.05,0.09,0.14,Vector3(0.14,1.16,-0.14),Color("8a5a3a"))
	tube(root,0.17,0.17,0.02,Vector3(0.43,0.905,-0.05),OAK)
	for i in 4:round_box(root,Vector3(0.11,0.07,0.11),Vector3(0.43+sin(i*PI/2)*0.085,0.95,-0.05+cos(i*PI/2)*0.085),Color("d99a52") if i%2 else Color("a8633a"),2.2)
	tube(root,0.045,0.05,0.12,Vector3(0.62,0.95,0.2),Color("bfe3ef"))

static func mug(root:Node3D,at:Vector3,color:Color) -> void:
	tube(root,0.03,0.036,0.07,at+Vector3(0,0.035,0),color)
	tube(root,0.03,0.03,0.004,at+Vector3(0,0.07,0),Color("4a3024"))
	ring(root,0.012,0.022,at+Vector3(0.042,0.036,0),color).rotation.x=PI/2

static func sofa(root:Node3D,color:Color,soft:Color,wide:float) -> void:
	for x in [-1,1]:
		for z in [-0.28,0.28]:tube(root,0.02,0.03,0.12,Vector3(x*(wide/2-0.1),0.06,z),OAK_DARK)
		round_box(root,Vector3(0.18,0.46,0.74),Vector3(x*(wide/2-0.09),0.36,0.02),color,3.4).set_meta("kind",0.5)
	round_box(root,Vector3(wide-0.1,0.22,0.72),Vector3(0,0.24,0),color.darkened(0.12),4.0).set_meta("kind",0.5)
	round_box(root,Vector3(wide-0.1,0.6,0.22),Vector3(0,0.54,-0.27),color,3.4).set_meta("kind",0.5)
	var seats:=maxi(1,roundi((wide-0.3)/0.62))
	for i in seats:
		var w:=(wide-0.34)/seats
		var x:=-wide/2+0.17+w*(i+0.5)
		round_box(root,Vector3(w,0.18,0.56),Vector3(x,0.4,0.07),color.lightened(0.1),3.6).set_meta("kind",0.5)
		round_box(root,Vector3(w*0.94,0.4,0.16),Vector3(x,0.63,-0.15),color.lightened(0.1),3.0).set_meta("kind",0.5)
	var pillow:=round_box(root,Vector3(0.32,0.3,0.13),Vector3(wide/2-0.32,0.6,0.0),soft,2.8)
	pillow.rotation=Vector3(-0.35,-0.3,0.15)
	pillow.set_meta("kind",0.5)

# Puesto sin silla: la pone decorado.gd para que alguien la use.
static func station(root:Node3D,color:Color,soft:Color) -> void:
	for x in [-0.58,0.58]:
		box(root,Vector3(0.05,0.66,0.05),Vector3(x,0.35,0),DARK)
		round_box(root,Vector3(0.06,0.04,0.62),Vector3(x,0.02,0),DARK,4.0)
	round_box(root,Vector3(1.3,0.05,0.66),Vector3(0,0.7,0),OAK,7.0)
	box(root,Vector3(1.24,0.34,0.03),Vector3(0,0.95,-0.32),color.lerp(CREAM,0.25)).set_meta("kind",0.5)
	for i in 3:box(root,Vector3(0.1,0.1,0.006),Vector3(-0.5+i*0.13,1.0+0.03*(i%2),-0.302),[Color("ffcb71"),soft,Color("f2a0a0")][i]).rotation.z=0.06*(i-1)
	monitor(root,Vector3(0.05,0.725,-0.14),0.0)
	keyboard(root,Vector3(0.05,0.735,0.14))
	round_box(root,Vector3(0.06,0.03,0.1),Vector3(0.34,0.74,0.15),INK,2.5)
	mug(root,Vector3(-0.3,0.725,0.16),soft)
	for i in 3:box(root,Vector3(0.22,0.018,0.28),Vector3(-0.48,0.735+i*0.018,0.05),[PAPER,color,PAPER][i]).rotation.y=0.1*(i-1)
	box(root,Vector3(0.36,0.5,0.46),Vector3(0.38,0.27,-0.04),PAPER)
	for i in 2:box(root,Vector3(0.14,0.02,0.02),Vector3(0.38,0.22+i*0.22,0.2),METAL)

static func stool(root:Node3D,at:Vector3,color:Color) -> void:
	tube(root,0.14,0.14,0.02,at+Vector3(0,0.01,0),DARK)
	tube(root,0.02,0.02,0.42,at+Vector3(0,0.22,0),METAL)
	round_box(root,Vector3(0.34,0.08,0.34),at+Vector3(0,0.46,0),color,3.0)

static func bistro(root:Node3D,color:Color) -> void:
	tube(root,0.2,0.18,0.025,Vector3(0,0.0125,0),DARK)
	tube(root,0.03,0.03,0.7,Vector3(0,0.36,0),METAL)
	tube(root,0.31,0.31,0.035,Vector3(0,0.73,0),OAK)
	for x in [-0.55,0.55]:stool(root,Vector3(x,0,0),color)
	mug(root,Vector3(-0.13,0.747,0.06),PAPER)
	tube(root,0.035,0.045,0.08,Vector3(0.08,0.787,-0.06),color)
	for i in 4:leaf(root,Vector3(0.08,0.82,-0.06),i*1.6,0.35,0.16,LEAF if i%2 else LEAF_DARK)

static func low_table(root:Node3D,color:Color) -> void:
	for x in [-0.36,0.36]:
		for z in [-0.2,0.2]:tube(root,0.015,0.025,0.36,Vector3(x,0.18,z),OAK_DARK)
	round_box(root,Vector3(0.95,0.05,0.6),Vector3(0,0.37,0),OAK,3.4)
	for i in 3:box(root,Vector3(0.2,0.012,0.27),Vector3(-0.22+i*0.02,0.402+i*0.012,0.03),[color,PAPER,Color("e8684a")][i]).rotation.y=0.25*(i-1)
	mug(root,Vector3(0.18,0.395,0.12),PAPER)
	round_box(root,Vector3(0.18,0.07,0.18),Vector3(0.26,0.43,-0.1),color.lightened(0.2),2.6)
	for i in 3:round_box(root,Vector3.ONE*0.07,Vector3(0.23+i*0.035,0.475,-0.1+0.03*(i%2)),[Color("e0523f"),Color("f2b53c"),Color("7fb84a")][i],2.0)

static func fridge(root:Node3D) -> void:
	round_box(root,Vector3(0.66,1.72,0.62),Vector3(0,0.88,0),Color("dfe5f0"),7.0)
	box(root,Vector3(0.6,0.012,0.01),Vector3(0,1.2,0.31),DARK)
	for y in [0.95,1.4]:round_box(root,Vector3(0.03,0.28,0.04),Vector3(-0.24,y,0.33),METAL,3.0)
	for i in 5:box(root,Vector3(0.08,0.09,0.008),Vector3(-0.05+0.1*(i%3),1.5-0.13*int(i/3),0.313),[Color("ffcb71"),Color("57cfa3"),PAPER,Color("e8684a"),Color("7fd8ef")][i]).rotation.z=0.12*(i%3-1)
	round_box(root,Vector3(0.44,0.2,0.34),Vector3(0.02,1.83,0),Color("b98a5c"),5.0)

static func kitchen(root:Node3D,color:Color) -> void:
	box(root,Vector3(1.54,0.08,0.5),Vector3(0,0.04,-0.02),INK)
	box(root,Vector3(1.6,0.74,0.56),Vector3(0,0.45,0),PAPER)
	for i in 3:
		box(root,Vector3(0.5,0.64,0.02),Vector3(-0.53+i*0.53,0.46,0.285),color)
		box(root,Vector3(0.16,0.02,0.025),Vector3(-0.53+i*0.53,0.7,0.305),METAL)
	round_box(root,Vector3(1.64,0.05,0.62),Vector3(0,0.845,0),Color("d9dde8"),7.0)
	box(root,Vector3(0.42,0.02,0.32),Vector3(-0.45,0.868,0),METAL)
	box(root,Vector3(0.36,0.01,0.26),Vector3(-0.45,0.88,0),DARK)
	tube(root,0.015,0.015,0.24,Vector3(-0.45,0.98,-0.2),METAL)
	box(root,Vector3(0.03,0.025,0.16),Vector3(-0.45,1.1,-0.13),METAL)
	# Microondas y hervidor.
	round_box(root,Vector3(0.5,0.28,0.36),Vector3(0.48,1.02,-0.06),DARK,6.0)
	box(root,Vector3(0.32,0.19,0.01),Vector3(0.42,1.02,0.125),INK)
	lit(root,Vector3(0.07,0.03,0.008),Vector3(0.66,1.08,0.122),MINT)
	tube(root,0.08,0.06,0.18,Vector3(0.06,0.96,-0.05),Color("d2554c"))
	round_box(root,Vector3(0.14,0.04,0.03),Vector3(0.06,1.07,-0.05),INK,2.5)
	for i in 4:mug(root,Vector3(-0.1+0.1*(i%2),0.87,0.1+0.08*int(i/2)),[PAPER,color,Color("ffcb71"),PAPER][i])

static func divider(root:Node3D,color:Color,soft:Color) -> void:
	for x in [-0.6,0.6]:
		box(root,Vector3(0.05,1.34,0.05),Vector3(x,0.67,0),METAL)
		round_box(root,Vector3(0.07,0.04,0.4),Vector3(x,0.02,0),DARK,4.0)
	box(root,Vector3(1.16,1.1,0.05),Vector3(0,0.74,0),color.lerp(CREAM,0.35)).set_meta("kind",0.5)
	box(root,Vector3(1.24,0.04,0.07),Vector3(0,1.32,0),METAL)
	for side in [-1,1]:
		for i in 4:box(root,Vector3(0.17,0.2+0.05*(i%2),0.006),Vector3(-0.38+i*0.25,0.95+0.05*(i%3),side*0.03),[PAPER,soft,Color("ffcb71"),PAPER][i]).rotation.z=0.05*(i%3-1)

static func bush(root:Node3D,at:Vector3,wide:float) -> void:
	for i in 9:
		var turn:=i*2.4
		var node:=round_box(root,Vector3.ONE*wide*(0.5+0.08*(i%3)),at+Vector3(sin(turn)*wide*0.27,(i%4-1.5)*wide*0.17,cos(turn)*wide*0.27),LEAF if i%2 else LEAF_DARK,2.0)
		node.rotation=Vector3(i,i*0.7,0)
		node.set_meta("kind",1.0)

static func palm(root:Node3D,color:Color) -> void:
	tube(root,0.19,0.25,0.42,Vector3(0,0.21,0),color)
	tube(root,0.26,0.26,0.05,Vector3(0,0.42,0),color.darkened(0.2))
	tube(root,0.22,0.22,0.02,Vector3(0,0.44,0),SOIL)
	for k in 3:
		var foot:=Vector3(0.07*sin(k*2.1),0.44,0.07*cos(k*2.1))
		var tall:=0.55+k*0.26
		tube(root,0.016,0.022,tall,foot+Vector3(0,tall/2,0),Color("8d6a45"))
		for i in 8:
			# Hoja ancha que cae por su peso.
			var turn:=i*TAU/8+k*0.4
			var out:=Vector3(sin(turn),0,cos(turn))
			for part in 2:
				var node:=round_box(root,Vector3(0.13-part*0.03,0.025,0.3),foot+Vector3(0,tall+[0.06,0.03][part],0)+out*(0.13+part*0.22),LEAF if (i+k)%2 else LEAF_DARK,2.2)
				node.rotation=Vector3([-0.35,0.45][part],turn,0)
				node.set_meta("kind",1.0)

static func printer(root:Node3D) -> void:
	box(root,Vector3(0.6,0.5,0.5),Vector3(0,0.27,0),DARK)
	for i in 2:box(root,Vector3(0.54,0.2,0.02),Vector3(0,0.16+i*0.23,0.255),Color("566080"))
	round_box(root,Vector3(0.66,0.34,0.56),Vector3(0,0.69,0),PAPER,6.0)
	round_box(root,Vector3(0.64,0.08,0.54),Vector3(0,0.9,-0.01),Color("c5cddc"),6.0)
	box(root,Vector3(0.44,0.06,0.02),Vector3(0,0.68,0.28),INK)
	box(root,Vector3(0.3,0.01,0.2),Vector3(0,0.66,0.33),Color.WHITE)
	lit(root,Vector3(0.12,0.05,0.008),Vector3(0.2,0.8,0.283),Color("7fd8ef"))

static func books(root:Node3D,color:Color,soft:Color) -> void:
	for x in [-0.5,0.5]:box(root,Vector3(0.05,1.75,0.34),Vector3(x,0.875,0),OAK)
	box(root,Vector3(0.96,1.7,0.02),Vector3(0,0.86,-0.16),OAK_DARK)
	for s in 5:
		var y:=0.06+s*0.41
		box(root,Vector3(0.96,0.03,0.34),Vector3(0,y,0),OAK)
		if s==4:break
		var x:=-0.45
		var n:=s*7
		while x<(0.1 if s%2 else 0.4):
			n+=1
			var w:float=[0.04,0.055,0.07][n%3]
			var h:float=[0.26,0.3,0.23,0.28][n%4]
			round_box(root,Vector3(w,h,0.22),Vector3(x+w/2,y+0.015+h/2,0.02),[color,CREAM,Color("3f6fa3"),soft,Color("d9574f"),DARK][n*5%6],8.0)
			x+=w+0.005
		if s==1:bush(root,Vector3(0.3,y+0.14,0.02),0.26)
		if s==3:round_box(root,Vector3(0.2,0.2,0.2),Vector3(0.3,y+0.12,0.02),soft,2.2)

static func foosball(root:Node3D,color:Color) -> void:
	for x in [-0.5,0.5]:
		for z in [-0.26,0.26]:tube(root,0.035,0.045,0.66,Vector3(x,0.33,z),OAK_DARK)
	box(root,Vector3(1.3,0.24,0.06),Vector3(0,0.76,-0.34),OAK)
	box(root,Vector3(1.3,0.24,0.06),Vector3(0,0.76,0.34),OAK)
	for x in [-0.64,0.64]:box(root,Vector3(0.06,0.24,0.74),Vector3(x,0.76,0),OAK_DARK)
	box(root,Vector3(1.24,0.04,0.64),Vector3(0,0.7,0),Color("3f9a5c"))
	box(root,Vector3(0.015,0.005,0.64),Vector3(0,0.723,0),PAPER)
	for i in 6:
		var x:=-0.5+i*0.2
		var bar:=tube(root,0.01,0.01,0.98,Vector3(x,0.84,0),METAL)
		bar.rotation.x=PI/2
		round_box(root,Vector3(0.045,0.045,0.1),Vector3(x,0.84,0.5*(1 if i%2 else -1)),INK,2.6)
		for k in 3:round_box(root,Vector3(0.04,0.14,0.05),Vector3(x,0.8,-0.2+k*0.2),color if i%2 else Color("e0523f"),2.6)
	round_box(root,Vector3.ONE*0.04,Vector3(0.08,0.74,0.1),PAPER,2.0)

static func arcade(root:Node3D,color:Color,soft:Color) -> void:
	for x in [-0.31,0.31]:
		box(root,Vector3(0.04,1.05,0.7),Vector3(x,0.53,0),color)
		box(root,Vector3(0.04,0.72,0.5),Vector3(x,1.38,-0.1),color)
	box(root,Vector3(0.58,1.7,0.4),Vector3(0,0.86,-0.14),INK)
	box(root,Vector3(0.58,0.08,0.42),Vector3(0,0.96,0.16),DARK).rotation.x=0.15
	tube(root,0.01,0.01,0.1,Vector3(-0.15,1.04,0.18),METAL)
	round_box(root,Vector3.ONE*0.05,Vector3(-0.15,1.1,0.18),Color("e0523f"),2.0)
	for i in 4:tube(root,0.022,0.022,0.02,Vector3(0.04+0.07*(i%2),1.01-0.01*int(i/2),0.14+0.07*int(i/2)),[Color("ffcb71"),soft,Color("57cfa3"),Color("e0523f")][i])
	lit(root,Vector3(0.48,0.36,0.01),Vector3(0,1.3,0.065),Color("2f5c9e"))
	for i in 7:lit(root,Vector3(0.035,0.035,0.012),Vector3(-0.18+i*0.06,1.22+0.05*(i*3%5),0.07),[MINT,Color("ffcb71")][i%2])
	lit(root,Vector3(0.58,0.16,0.02),Vector3(0,1.66,0.08),soft)

static func mock_up(root:Node3D,color:Color) -> void:
	for x in [-0.45,0.45]:box(root,Vector3(0.06,0.68,0.6),Vector3(x,0.34,0),DARK)
	round_box(root,Vector3(1.1,0.06,0.75),Vector3(0,0.71,0),OAK,6.0)
	box(root,Vector3(0.98,0.02,0.64),Vector3(0,0.75,0),Color("a9c8a0"))
	for i in 10:
		var tall:=0.06+0.05*((i*7)%5)
		box(root,Vector3(0.1,tall,0.1),Vector3(-0.38+(i%5)*0.19,0.76+tall/2,-0.16+int(i/5)*0.3),[PAPER,color,Color("7fd8ef")][i%3])
	box(root,Vector3(0.98,0.006,0.07),Vector3(0,0.762,0),Color("6b7284"))

static func tower(root:Node3D,soft:Color) -> void:
	box(root,Vector3(0.62,1.86,0.7),Vector3(0,0.95,0),INK)
	box(root,Vector3(0.54,1.76,0.02),Vector3(0,0.95,0.345),Color("1b2133"))
	for i in 11:
		box(root,Vector3(0.5,0.12,0.02),Vector3(0,0.2+i*0.15,0.358),DARK if i%3 else Color("566080"))
		for k in 3:lit(root,Vector3(0.018,0.018,0.006),Vector3(0.1+k*0.05,0.2+i*0.15,0.37),[MINT,soft,Color("ffcb71")][(i+k)%3])
	for k in 4:round_box(root,Vector3(0.04,0.1,0.04),Vector3(-0.15+k*0.1,1.93,-0.1),[Color("4d9be0"),Color("ffcb71")][k%2],3.0)

static func display(root:Node3D,color:Color,soft:Color) -> void:
	box(root,Vector3(0.9,0.5,0.4),Vector3(0,0.25,0),color)
	for s in 2:box(root,Vector3(0.9,0.03,0.4),Vector3(0,0.98+s*0.48,0),OAK)
	for x in [-0.43,0.43]:box(root,Vector3(0.03,0.98,0.38),Vector3(x,1.0,0),OAK)
	for i in 3:
		tube(root,0.05,0.07,0.03,Vector3(-0.27+i*0.27,0.515,0.02),INK)
		tube(root,0.025,0.09,0.18+0.05*(i%2),Vector3(-0.27+i*0.27,0.64,0.02),Color("f2c14b"))
		round_box(root,Vector3(0.18,0.2,0.14),Vector3(-0.27+i*0.27,1.11,0.02),[soft,CREAM,color][i],2.4)

static func chair_simple(root:Node3D,at:Vector3,color:Color) -> void:
	for x in [-0.15,0.15]:
		for z in [-0.15,0.15]:tube(root,0.012,0.016,0.43,at+Vector3(x,0.215,z),METAL)
	round_box(root,Vector3(0.42,0.06,0.42),at+Vector3(0,0.45,0),color,4.0)
	round_box(root,Vector3(0.4,0.36,0.06),at+Vector3(0,0.74,-0.2),color,3.5).rotation.x=-0.12
	for x in [-0.14,0.14]:tube(root,0.012,0.012,0.3,at+Vector3(x,0.58,-0.2),METAL)

static func lectern(root:Node3D,color:Color) -> void:
	round_box(root,Vector3(0.5,0.05,0.42),Vector3(0,0.025,0),DARK,5.0)
	box(root,Vector3(0.34,0.95,0.24),Vector3(0,0.5,0),OAK)
	box(root,Vector3(0.2,0.3,0.01),Vector3(0,0.6,0.125),color)
	round_box(root,Vector3(0.55,0.04,0.42),Vector3(0,1.02,0),OAK_DARK,6.0).rotation.x=0.25
	tube(root,0.008,0.008,0.26,Vector3(0.18,1.16,-0.08),INK)
	round_box(root,Vector3(0.04,0.06,0.04),Vector3(0.18,1.31,-0.08),INK,2.2)

static func menu_board(root:Node3D,color:Color) -> void:
	box(root,Vector3(1.3,0.84,0.04),Vector3(0,0,0.02),OAK_DARK)
	box(root,Vector3(1.2,0.74,0.02),Vector3(0,0,0.04),Color("26302f"))
	box(root,Vector3(0.5,0.05,0.006),Vector3(0,0.28,0.053),Color("ffcb71"))
	for i in 5:
		box(root,Vector3(0.34+0.05*(i%3),0.025,0.006),Vector3(-0.32,0.15-i*0.1,0.053),PAPER)
		box(root,Vector3(0.1,0.025,0.006),Vector3(0.08,0.15-i*0.1,0.053),color.lightened(0.3))
	tube(root,0.08,0.1,0.01,Vector3(0.38,-0.08,0.053),PAPER).rotation.x=PI/2
	for i in 3:box(root,Vector3(0.015,0.09,0.006),Vector3(0.33+i*0.05,0.09,0.053),PAPER).rotation.z=0.25*(1 if i%2 else -1)

static func hanging_plants(root:Node3D) -> void:
	box(root,Vector3(1.2,0.04,0.2),Vector3(0,0.12,0.1),OAK)
	for x in [-0.4,0.0,0.4]:
		tube(root,0.06,0.08,0.14,Vector3(x,0.21,0.1),CREAM)
		bush(root,Vector3(x,0.34,0.1),0.24)
		for i in 5:
			var node:=round_box(root,Vector3(0.05,0.09,0.03),Vector3(x+0.04*sin(i*2.0),0.05-i*0.08,0.2),LEAF if i%2 else LEAF_DARK,2.0)
			node.set_meta("kind",1.0)

static func banner(root:Node3D,color:Color,soft:Color) -> void:
	box(root,Vector3(0.62,0.04,0.05),Vector3(0,0.5,0.025),OAK_DARK)
	box(root,Vector3(0.56,0.96,0.012),Vector3(0,0.02,0.02),color).set_meta("kind",0.5)
	tube(root,0.16,0.16,0.01,Vector3(0,0.16,0.03),soft).rotation.x=PI/2
	tube(root,0.09,0.09,0.012,Vector3(0,0.16,0.034),color).rotation.x=PI/2
	for i in 2:box(root,Vector3(0.36-0.1*i,0.04,0.006),Vector3(0,-0.16-i*0.1,0.029),PAPER)

static func sticky_notes(root:Node3D,soft:Color) -> void:
	box(root,Vector3(1.1,0.7,0.02),Vector3(0,0,0.01),PAPER)
	for i in 18:
		if i*7%5==0:continue
		box(root,Vector3(0.12,0.12,0.008),Vector3(-0.42+(i%6)*0.168,0.2-int(i/6)*0.2,0.025),[Color("ffcb71"),soft,Color("f2a0a0"),Color("a9d8a0")][i*3%4]).rotation.z=0.05*(i%3-1)

static func duct(root:Node3D) -> void:
	var pipe:=tube(root,0.17,0.17,4.4,Vector3(0,-0.24,0),Color("b4bfd2"),0.9)
	pipe.rotation.z=PI/2
	for i in 5:
		var band:=tube(root,0.185,0.185,0.05,Vector3(-2.0+i,-0.24,0),METAL)
		band.rotation.z=PI/2
		box(root,Vector3(0.02,0.1,0.02),Vector3(-2.0+i,-0.04,0),DARK)
	for x in [-1.2,1.2]:box(root,Vector3(0.4,0.03,0.16),Vector3(x,-0.41,0),DARK)

static func cable_tray(root:Node3D,color:Color) -> void:
	for z in [-0.15,0.15]:box(root,Vector3(4.6,0.07,0.02),Vector3(0,-0.24,z),METAL)
	for i in 16:box(root,Vector3(0.03,0.015,0.3),Vector3(-2.2+i*0.29,-0.265,0),METAL)
	for i in 5:round_box(root,Vector3(4.6,0.035,0.035),Vector3(0,-0.235,-0.1+i*0.05),[Color("4d9be0"),color,Color("ffcb71"),Color("4d9be0"),INK][i],6.0)
	for x in [-1.8,0.0,1.8]:
		for z in [-0.15,0.15]:box(root,Vector3(0.015,0.24,0.015),Vector3(x,-0.12,z),DARK)

static func pendant(root:Node3D,color:Color) -> void:
	tube(root,0.05,0.05,0.03,Vector3(0,-0.015,0),INK)
	tube(root,0.006,0.006,0.42,Vector3(0,-0.22,0),INK)
	tube(root,0.19,0.05,0.18,Vector3(0,-0.5,0),color)
	lit(root,Vector3(0.14,0.03,0.14),Vector3(0,-0.585,0),Color("ffdf9e"))

# Puertas de dos hojas, botonera y número del piso. tall es el alto de la pared que las rodea.
static func elevator(root:Node3D,tall:float,level:int,many:int) -> void:
	var door:=minf(2.15,tall-0.3)
	for x in [-0.9,0.9]:box(root,Vector3(0.2,tall,0.3),Vector3(x,tall/2,0),WALL)
	box(root,Vector3(2.0,tall-door,0.3),Vector3(0,(tall+door)/2,0),WALL)
	for x in [-0.77,0.77]:box(root,Vector3(0.07,door,0.34),Vector3(x,door/2,0),METAL)
	box(root,Vector3(1.6,0.07,0.34),Vector3(0,door,0),METAL)
	for x in [-1,1]:
		box(root,Vector3(0.725,door-0.03,0.05),Vector3(x*0.367,door/2,0.03),Color("aebbd0"))
		box(root,Vector3(0.03,door-0.3,0.055),Vector3(x*0.62,door/2,0.032),Color("c8d2e2"))
	box(root,Vector3(0.012,door-0.03,0.06),Vector3(0,door/2,0.03),INK)
	box(root,Vector3(1.5,0.02,0.5),Vector3(0,0.01,0.1),METAL)
	box(root,Vector3(0.12,0.24,0.02),Vector3(0.92,minf(1.15,door*0.65),0.165),INK)
	for y in [-0.05,0.05]:lit(root,Vector3(0.05,0.05,0.01),Vector3(0.92,minf(1.15,door*0.65)+y,0.178),Color("ffcb71") if y>0 else MINT)
	var high:=(tall+door)/2
	box(root,Vector3(0.7,minf(0.3,tall-door-0.08),0.03),Vector3(0,high,0.165),INK)
	letters(root,"%d"%(level+1),minf(0.16,(tall-door)*0.45),Vector3(0,high,0.185),Color("ffcb71"),1.2)
	# Qué hay arriba y abajo.
	for way in [-1,1]:
		if level+way<0 or level+way>=many:continue
		lit(root,Vector3(0.07,0.02,0.01),Vector3(0.24*way,high,0.183),MINT)
		lit(root,Vector3(0.02,0.07,0.01),Vector3(0.24*way,high,0.183),MINT)

# Suelto, para el cuadro del diálogo.
static func elevator_model(level:int,many:int) -> Node3D:
	var root:=Node3D.new()
	elevator(root,2.6,level,many)
	return root
