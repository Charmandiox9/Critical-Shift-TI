extends "res://scripts/muebles_3d.gd"
# Decoración de las salas. Los de piso van centrados; los de pared («w_») tienen la espalda en z=0 y el centro en y=0.
# El nombre puede llevar la empresa al final, «d_silla:2», para tomar su color.
const ACCENT=[Color("2c8f6d"),Color("f08a2c"),Color("8b5cd6"),Color("2f8fb8")]
const LIGHT=[Color("57cfa3"),Color("ffb347"),Color("c9a6f5"),Color("7fd8ef")]
const METAL=Color("8e9ab5")
const DARK=Color("3b4156")
const RED=Color("d9483f")
const CARD=Color("b98a5c")
# Ancho, fondo y alto de lo que se apoya en el piso.
const SIZE={"d_silla":Vector3(0.5,0.5,1.0),"d_archivador":Vector3(0.5,0.52,1.2),"d_agua":Vector3(0.36,0.36,1.3),
	"d_basura":Vector3(0.66,0.3,0.5),"d_perchero":Vector3(0.45,0.45,1.7),"d_planta":Vector3(0.5,0.5,1.7),
	"d_gabinete":Vector3(1.1,0.42,0.75),"d_mesita":Vector3(0.6,0.5,0.45),"d_lockers":Vector3(0.96,0.45,1.8),
	"d_maquina":Vector3(0.84,0.66,1.85),"d_fuerte":Vector3(0.56,0.52,0.72),"d_lampara":Vector3(0.36,0.36,1.65),
	"d_bobina":Vector3(0.62,0.5,0.62),"d_conos":Vector3(0.6,0.4,0.5),"d_carro":Vector3(0.7,0.44,0.95),
	"d_neumaticos":Vector3(0.66,0.66,0.72),"d_bidones":Vector3(0.84,0.45,0.85),"d_teclado":Vector3(1.15,0.4,0.95),
	"d_estuches":Vector3(0.86,0.5,0.9),"d_tv":Vector3(1.3,0.42,1.6),"d_banca":Vector3(1.3,0.44,0.48),
	"d_estante":Vector3(1.0,0.4,1.75),"d_cajas":Vector3(0.7,0.5,0.8),"d_atril":Vector3(0.8,0.5,1.6),"d_jardinera":Vector3(1.1,0.34,0.75)}

static func build(root:Node3D,asset:String) -> bool:
	var firm:=int(asset.get_slice(":",1)) if ":" in asset else 0
	var main:Color=ACCENT[firm]
	var soft:Color=LIGHT[firm]
	match asset.get_slice(":",0):
		"d_silla":seat(root,main)
		"d_archivador":files(root,main)
		"d_agua":water(root)
		"d_basura":bins(root,main)
		"d_perchero":rack_coats(root,main,soft)
		"d_planta":ficus(root,main)
		"d_gabinete":low_cabinet(root,main,soft)
		"d_mesita":side_table(root,main)
		"d_lockers":lockers(root,main)
		"d_maquina":vending(root,main)
		"d_fuerte":safe(root)
		"d_lampara":floor_lamp(root)
		"d_bobina":spool(root,main)
		"d_conos":cones(root)
		"d_carro":tool_cart(root,main)
		"d_neumaticos":tyres(root)
		"d_bidones":drums(root,main)
		"d_teclado":synth(root,main)
		"d_estuches":cases(root,main)
		"d_tv":screen(root,Vector3(1.3,0.76,0.06),Vector3(0,1.2,0),firm,true)
		"d_banca":bench(root,main)
		"d_estante":rack_shelf(root,main)
		"d_cajas":
			carton(root,Vector3(0.6,0.4,0.46),Vector3(0,0,0),0.04)
			carton(root,Vector3(0.42,0.3,0.36),Vector3(-0.05,0.41,0),-0.2)
		"d_atril":flipchart(root,main)
		"d_jardinera":hedge(root)
		"w_pizarra":whiteboard(root,main)
		"w_corcho":corkboard(root,main)
		"w_cuadro1":frame(root,0,main,soft)
		"w_cuadro2":frame(root,1,main,soft)
		"w_cuadro3":frame(root,2,main,soft)
		"w_reloj":wall_clock(root)
		"w_repisa":wall_shelf(root,main)
		"w_pantalla":screen(root,Vector3(1.3,0.76,0.06),Vector3(0,0,0.04),firm,false)
		"w_extintor":extinguisher(root)
		"w_botiquin":aid_kit(root)
		"w_herramientas":pegboard(root,main)
		"w_mundo":world_map(root,main)
		"w_espuma":foam(root,main)
		"w_red":patch_panel(root,soft)
		"t_alfombra":rug(root,main,soft)
		"t_lineas":floor_lines(root)
		_:return false
	return true

# --- De piso ---

static func seat(root:Node3D,color:Color) -> void:
	for i in 5:
		var leg:=box(root,Vector3(0.05,0.035,0.28),Vector3(sin(i*TAU/5)*0.13,0.06,cos(i*TAU/5)*0.13),DARK)
		leg.rotation.y=i*TAU/5
		box(root,Vector3(0.05,0.05,0.05),Vector3(sin(i*TAU/5)*0.25,0.027,cos(i*TAU/5)*0.25),INK)
	box(root,Vector3(0.06,0.34,0.06),Vector3(0,0.24,0),METAL)
	box(root,Vector3(0.48,0.08,0.46),Vector3(0,0.45,0),color)
	box(root,Vector3(0.44,0.03,0.42),Vector3(0,0.4,0),DARK)
	box(root,Vector3(0.06,0.3,0.04),Vector3(0,0.58,-0.24),DARK)
	var back:=box(root,Vector3(0.44,0.46,0.07),Vector3(0,0.8,-0.23),color)
	back.rotation.x=-0.1
	for x in [-0.26,0.26]:
		box(root,Vector3(0.04,0.18,0.04),Vector3(x,0.55,-0.04),DARK)
		box(root,Vector3(0.06,0.03,0.24),Vector3(x,0.65,0),INK)

static func files(root:Node3D,color:Color) -> void:
	box(root,Vector3(0.48,1.14,0.5),Vector3(0,0.6,0),Color("9aa6bd"))
	box(root,Vector3(0.46,0.05,0.46),Vector3(0,0.025,0),INK)
	for i in 4:
		box(root,Vector3(0.43,0.25,0.02),Vector3(0,0.18+i*0.275,0.255),Color("b4bfd2"))
		box(root,Vector3(0.15,0.025,0.03),Vector3(0,0.16+i*0.275,0.275),DARK)
		box(root,Vector3(0.13,0.05,0.008),Vector3(0,0.235+i*0.275,0.267),PAPER)
	for i in 4:box(root,Vector3(0.05,0.22,0.28),Vector3(-0.15+i*0.055,1.28,-0.04),[color,CREAM,Color("4d82c4"),color][i])
	box(root,Vector3(0.09,0.08,0.09),Vector3(0.14,1.21,0.05),Color("e8684a"))

static func water(root:Node3D) -> void:
	box(root,Vector3(0.34,0.9,0.34),Vector3(0,0.45,0),Color("dfe5f0"))
	box(root,Vector3(0.24,0.26,0.02),Vector3(0,0.68,0.17),DARK)
	for x in [-0.06,0.06]:box(root,Vector3(0.035,0.05,0.05),Vector3(x,0.75,0.19),RED if x<0 else Color("3f8fd8"))
	box(root,Vector3(0.2,0.015,0.08),Vector3(0,0.56,0.2),METAL)
	box(root,Vector3(0.2,0.05,0.2),Vector3(0,0.925,0),Color("4f9ed6"))
	box(root,Vector3(0.3,0.34,0.3),Vector3(0,1.12,0),Color("7cc4ea"))
	for y in [1.02,1.12,1.22]:box(root,Vector3(0.31,0.015,0.31),Vector3(0,y,0),Color("5fb0de"))
	for i in 3:box(root,Vector3(0.06,0.05,0.06),Vector3(0.2,0.84+i*0.03,0.04),PAPER)

static func bins(root:Node3D,color:Color) -> void:
	for x in [-0.17,0.17]:
		var tint:Color=color if x>0 else Color("5b6784")
		box(root,Vector3(0.3,0.44,0.28),Vector3(x,0.22,0),tint)
		box(root,Vector3(0.32,0.04,0.3),Vector3(x,0.455,0),tint.darkened(0.25))
		box(root,Vector3(0.17,0.012,0.11),Vector3(x,0.478,0),INK)
		box(root,Vector3(0.12,0.12,0.006),Vector3(x,0.26,0.143),PAPER)
	box(root,Vector3(0.1,0.05,0.12),Vector3(0.17,0.49,0.01),PAPER).rotation=Vector3(0.3,0.5,0.2)

static func rack_coats(root:Node3D,color:Color,soft:Color) -> void:
	for i in 4:box(root,Vector3(0.05,0.03,0.24),Vector3(sin(i*PI/2)*0.1,0.02,cos(i*PI/2)*0.1),OAK_DARK).rotation.y=i*PI/2
	box(root,Vector3(0.05,1.66,0.05),Vector3(0,0.84,0),OAK_DARK)
	for i in 4:
		var hook:=box(root,Vector3(0.03,0.03,0.16),Vector3(sin(i*PI/2)*0.09,1.56,cos(i*PI/2)*0.09),OAK)
		hook.rotation.y=i*PI/2
	box(root,Vector3(0.34,0.68,0.1),Vector3(0,1.16,0.16),color)
	for x in [-0.2,0.2]:box(root,Vector3(0.09,0.56,0.09),Vector3(x,1.16,0.15),color.darkened(0.15))
	box(root,Vector3(0.08,0.5,0.24),Vector3(0.17,1.24,-0.03),soft)
	box(root,Vector3(0.24,0.1,0.24),Vector3(0,1.69,0),CREAM)
	box(root,Vector3(0.34,0.02,0.34),Vector3(0,1.64,0),CREAM)

static func ficus(root:Node3D,color:Color) -> void:
	box(root,Vector3(0.4,0.38,0.4),Vector3(0,0.19,0),color)
	box(root,Vector3(0.44,0.06,0.44),Vector3(0,0.38,0),color.darkened(0.2))
	box(root,Vector3(0.34,0.02,0.34),Vector3(0,0.405,0),Color("6b4b3a"))
	for i in 3:
		var stem:=box(root,Vector3(0.035,0.8,0.035),Vector3(-0.05+i*0.05,0.78,0.03*(i-1)),Color("8d5f3a"))
		stem.rotation.z=0.08*(1-i)
	for i in 18:
		var ring:=i%6
		var level:=int(i/6)
		leaf(root,Vector3(0,0.85+level*0.24,0),ring*TAU/6+level*0.5,1.25-level*0.33,0.46-level*0.03,LEAF if i%2 else LEAF_DARK)

static func low_cabinet(root:Node3D,color:Color,soft:Color) -> void:
	box(root,Vector3(1.04,0.06,0.36),Vector3(0,0.03,0),INK)
	box(root,Vector3(1.1,0.64,0.4),Vector3(0,0.38,0),CREAM)
	for x in [-0.27,0.27]:
		box(root,Vector3(0.5,0.56,0.02),Vector3(x,0.38,0.205),color)
		box(root,Vector3(0.02,0.14,0.02),Vector3(x-signf(x)*0.2,0.46,0.225),METAL)
	box(root,Vector3(1.14,0.04,0.43),Vector3(0,0.72,0),OAK)
	# Encima, lo de todos los días.
	for i in 3:box(root,Vector3(0.24,0.02,0.3),Vector3(-0.36,0.75+i*0.02,0.01),[color,PAPER,soft][i]).rotation.y=0.12*(i-1)
	pot(root,Vector3(0.38,0.74,0),0.5)
	box(root,Vector3(0.16,0.2,0.02),Vector3(0.02,0.84,-0.05),OAK_DARK).rotation.x=-0.15
	box(root,Vector3(0.12,0.16,0.02),Vector3(0.02,0.842,-0.037),soft).rotation.x=-0.15

static func side_table(root:Node3D,color:Color) -> void:
	legs(root,0.56,0.46,0.38,DARK)
	box(root,Vector3(0.6,0.045,0.5),Vector3(0,0.4,0),OAK)
	for i in 3:box(root,Vector3(0.2,0.01,0.27),Vector3(-0.1+i*0.015,0.43+i*0.01,0.02),[color,PAPER,Color("e8684a")][i]).rotation.y=0.2*(i-1)
	cup(root,Vector3(0.18,0.425,0.08),PAPER)
	box(root,Vector3(0.08,0.12,0.08),Vector3(0.18,0.485,-0.13),color)
	for i in 3:leaf(root,Vector3(0.18,0.54,-0.13),i*2.1,0.35,0.18,LEAF)

static func lockers(root:Node3D,color:Color) -> void:
	box(root,Vector3(0.96,1.74,0.43),Vector3(0,0.91,0),DARK)
	for k in 3:
		for r in 2:
			var at:=Vector3(-0.315+k*0.315,0.5+r*0.86,0.22)
			box(root,Vector3(0.29,0.82,0.02),at,color if (k+r)%2 else color.darkened(0.15))
			for v in 3:box(root,Vector3(0.15,0.012,0.01),at+Vector3(0,0.28-v*0.04,0.012),DARK)
			box(root,Vector3(0.02,0.08,0.02),at+Vector3(0.1,-0.05,0.018),METAL)
	box(root,Vector3(0.4,0.16,0.3),Vector3(-0.2,1.86,0),CARD)

static func vending(root:Node3D,color:Color) -> void:
	box(root,Vector3(0.84,1.8,0.62),Vector3(0,0.93,-0.01),color)
	box(root,Vector3(0.78,0.06,0.56),Vector3(0,0.03,0),INK)
	box(root,Vector3(0.56,1.2,0.02),Vector3(-0.1,1.1,0.305),Color("172238"))
	var snacks:=[Color("e8684a"),Color("ffcb71"),Color("57cfa3"),Color("4d82c4"),Color("c9a6f5")]
	for r in 5:
		box(root,Vector3(0.52,0.015,0.03),Vector3(-0.1,0.58+r*0.23,0.325),METAL)
		for k in 5:box(root,Vector3(0.075,0.14,0.02),Vector3(-0.3+k*0.1,0.66+r*0.23,0.322),snacks[(k*2+r*3)%5])
	lit(root,Vector3(0.52,0.02,0.02),Vector3(-0.1,1.68,0.325),Color("fff0d0"))
	lit(root,Vector3(0.12,0.07,0.01),Vector3(0.3,1.4,0.305),MINT)
	for r in 3:
		for k in 3:box(root,Vector3(0.028,0.028,0.012),Vector3(0.26+k*0.04,1.29-r*0.04,0.305),CREAM)
	box(root,Vector3(0.02,0.07,0.012),Vector3(0.3,1.1,0.305),INK)
	box(root,Vector3(0.5,0.18,0.02),Vector3(-0.1,0.32,0.305),INK)

static func safe(root:Node3D) -> void:
	box(root,Vector3(0.56,0.66,0.5),Vector3(0,0.37,0),DARK)
	for x in [-0.22,0.22]:box(root,Vector3(0.08,0.05,0.4),Vector3(x,0.025,0),INK)
	box(root,Vector3(0.46,0.56,0.03),Vector3(0,0.37,0.26),Color("566080"))
	box(root,Vector3(0.13,0.13,0.03),Vector3(-0.05,0.4,0.285),METAL)
	box(root,Vector3(0.03,0.16,0.02),Vector3(-0.05,0.4,0.305),INK)
	box(root,Vector3(0.03,0.14,0.04),Vector3(0.14,0.4,0.295),Color("ffcb71"))
	lit(root,Vector3(0.05,0.02,0.01),Vector3(0.14,0.55,0.28),Color("57e08a"))

static func floor_lamp(root:Node3D) -> void:
	box(root,Vector3(0.28,0.03,0.28),Vector3(0,0.015,0),DARK)
	box(root,Vector3(0.03,1.36,0.03),Vector3(0,0.7,0),METAL)
	box(root,Vector3(0.34,0.26,0.34),Vector3(0,1.5,0),CREAM)
	lit(root,Vector3(0.28,0.01,0.28),Vector3(0,1.368,0),Color("ffe3b0"))

static func spool(root:Node3D,color:Color) -> void:
	for z in [-0.2,0.2]:
		for i in 4:box(root,Vector3(0.6,0.25,0.04),Vector3(0,0.31,z),OAK if i%2 else OAK_DARK).rotation.z=i*PI/4
	for i in 4:box(root,Vector3(0.42,0.175,0.34),Vector3(0,0.31,0),color if i%2 else color.darkened(0.12)).rotation.z=i*PI/4
	box(root,Vector3(0.05,0.03,0.3),Vector3(0.2,0.015,0.3),color).rotation.y=0.5

static func cones(root:Node3D) -> void:
	for x in [-0.15,0.17]:
		box(root,Vector3(0.28,0.03,0.28),Vector3(x,0.015,0),DARK)
		for i in 5:
			var w:=0.2-i*0.035
			box(root,Vector3(w,0.085,w),Vector3(x,0.07+i*0.085,0),PAPER if i in [1,3] else Color("f0662c"))

static func tool_cart(root:Node3D,color:Color) -> void:
	for x in [-0.28,0.28]:
		for z in [-0.15,0.15]:box(root,Vector3(0.06,0.08,0.06),Vector3(x,0.04,z),INK)
	box(root,Vector3(0.68,0.72,0.42),Vector3(0,0.46,0),color)
	for i in 4:
		box(root,Vector3(0.62,0.145,0.02),Vector3(0,0.2+i*0.17,0.215),color.darkened(0.18))
		box(root,Vector3(0.4,0.02,0.025),Vector3(0,0.25+i*0.17,0.23),METAL)
	box(root,Vector3(0.7,0.03,0.44),Vector3(0,0.84,0),DARK)
	box(root,Vector3(0.05,0.05,0.24),Vector3(-0.2,0.88,0.02),RED).rotation.y=0.4
	box(root,Vector3(0.025,0.025,0.26),Vector3(0.02,0.87,0),METAL).rotation.y=-0.5
	box(root,Vector3(0.16,0.09,0.12),Vector3(0.2,0.9,-0.03),Color("ffcb71"))

static func tyres(root:Node3D) -> void:
	for s in 3:
		for i in 4:box(root,Vector3(0.62,0.2,0.256),Vector3(0.02*(s%2),0.11+s*0.22,0),Color("2c2f3d") if i%2 else Color("343848")).rotation.y=i*PI/4
		box(root,Vector3(0.24,0.205,0.24),Vector3(0.02*(s%2),0.11+s*0.22,0),METAL)

static func drums(root:Node3D,color:Color) -> void:
	for x in [-0.21,0.21]:
		var tint:=color if x<0 else Color("4d82c4")
		for i in 4:box(root,Vector3(0.39,0.82,0.162),Vector3(x,0.42,0),tint).rotation.y=i*PI/4
		for y in [0.02,0.28,0.56,0.83]:
			for i in 4:box(root,Vector3(0.41,0.03,0.17),Vector3(x,y,0),tint.darkened(0.25)).rotation.y=i*PI/4

static func synth(root:Node3D,color:Color) -> void:
	for x in [-0.4,0.4]:
		box(root,Vector3(0.04,0.78,0.04),Vector3(x,0.4,0),INK)
		box(root,Vector3(0.05,0.03,0.38),Vector3(x,0.015,0),INK)
	box(root,Vector3(1.15,0.1,0.34),Vector3(0,0.83,0),color)
	for i in 21:box(root,Vector3(0.046,0.02,0.18),Vector3(-0.5+i*0.05,0.89,0.06),PAPER)
	for i in 21:
		if i%7 in [0,1,3,4,5]:box(root,Vector3(0.026,0.02,0.1),Vector3(-0.475+i*0.05,0.908,0.02),INK)
	for i in 8:box(root,Vector3(0.03,0.03,0.03),Vector3(-0.45+i*0.07,0.893,-0.11),[MINT,Color("ffcb71")][i%2])
	lit(root,Vector3(0.24,0.008,0.07),Vector3(0.34,0.884,-0.11),Color("7fd8ef"))

static func cases(root:Node3D,color:Color) -> void:
	for i in 2:
		var size:=Vector3(0.84-i*0.14,0.42,0.46-i*0.04)
		var y:=0.21+i*0.43
		box(root,size,Vector3(0,y,0),INK if i==0 else DARK)
		for x in [-1,1]:
			box(root,Vector3(0.05,0.425,size.z+0.01),Vector3(x*(size.x/2-0.025),y,0),METAL)
			box(root,Vector3(0.07,0.09,0.02),Vector3(x*0.2,y+0.04,size.z/2+0.01),METAL)
		box(root,Vector3(size.x+0.004,0.02,size.z+0.012),Vector3(0,y+0.07,0),METAL)
		box(root,Vector3(0.18,0.1,0.006),Vector3(0,y-0.08,size.z/2+0.004),color)

static func bench(root:Node3D,color:Color) -> void:
	for x in [-0.5,0.5]:box(root,Vector3(0.06,0.38,0.36),Vector3(x,0.19,0),DARK)
	box(root,Vector3(1.3,0.05,0.42),Vector3(0,0.39,0),OAK)
	for x in [-0.33,0.33]:box(root,Vector3(0.6,0.07,0.4),Vector3(x,0.445,0),color)

static func rack_shelf(root:Node3D,color:Color) -> void:
	for x in [-0.47,0.47]:
		for z in [-0.17,0.17]:box(root,Vector3(0.05,1.75,0.05),Vector3(x,0.875,z),DARK)
	for s in 4:
		var y:=0.16+s*0.5
		box(root,Vector3(0.98,0.03,0.4),Vector3(0,y,0),METAL)
		if s==3:continue
		for k in 3:
			var h:float=[0.22,0.3,0.26][(k+s)%3]
			box(root,Vector3(0.27,h,0.32),Vector3(-0.31+k*0.31,y+0.015+h/2,0),[CARD,color,Color("6b7897")][(k*2+s)%3])
			box(root,Vector3(0.12,0.07,0.005),Vector3(-0.31+k*0.31,y+0.13,0.164),PAPER)

static func flipchart(root:Node3D,color:Color) -> void:
	for x in [-0.3,0.3]:box(root,Vector3(0.04,1.6,0.04),Vector3(x,0.8,0.03),METAL).rotation.x=-0.1
	box(root,Vector3(0.04,1.5,0.04),Vector3(0,0.75,-0.16),METAL).rotation.x=0.14
	box(root,Vector3(0.76,0.95,0.03),Vector3(0,1.15,0.02),PAPER).rotation.x=-0.1
	box(root,Vector3(0.78,0.06,0.05),Vector3(0,1.6,-0.03),DARK).rotation.x=-0.1
	for i in 4:
		var h:=0.14+0.1*i
		box(root,Vector3(0.09,h,0.01),Vector3(-0.22+i*0.14,0.85+h/2,0.05-(h/2-0.28)*0.1),[color,Color("4d82c4"),Color("ffb347"),RED][i]).rotation.x=-0.1
	box(root,Vector3(0.4,0.03,0.01),Vector3(-0.06,1.48,0.005),INK).rotation.x=-0.1

static func hedge(root:Node3D) -> void:
	box(root,Vector3(1.1,0.36,0.32),Vector3(0,0.18,0),OAK)
	box(root,Vector3(1.04,0.02,0.26),Vector3(0,0.37,0),Color("6b4b3a"))
	for i in 14:leaf(root,Vector3(-0.46+(i%7)*0.155,0.36,-0.05+0.1*int(i/7)),i*1.9,0.2+0.07*(i%4),0.42-0.04*(i%3),LEAF if i%2 else LEAF_DARK)

# --- De pared ---

static func whiteboard(root:Node3D,color:Color) -> void:
	box(root,Vector3(1.46,0.86,0.03),Vector3(0,0,0.015),METAL)
	box(root,Vector3(1.38,0.78,0.01),Vector3(0,0,0.033),PAPER)
	box(root,Vector3(0.9,0.03,0.08),Vector3(0,-0.44,0.06),METAL)
	for i in 3:box(root,Vector3(0.11,0.022,0.022),Vector3(-0.25+i*0.15,-0.415,0.07),[RED,Color("4d82c4"),INK][i])
	# Esquema de cajas unidas y una lista.
	for at in [Vector2(-0.45,0.2),Vector2(-0.45,-0.16),Vector2(-0.06,0.02)]:
		box(root,Vector3(0.24,0.16,0.004),Vector3(at.x,at.y,0.04),color)
		box(root,Vector3(0.2,0.12,0.004),Vector3(at.x,at.y,0.042),PAPER)
	for y in [0.13,-0.09]:box(root,Vector3(0.2,0.014,0.004),Vector3(-0.25,y,0.04),INK).rotation.z=-0.5*signf(y)
	for i in 5:
		box(root,Vector3(0.03,0.03,0.004),Vector3(0.25,0.24-i*0.11,0.04),color)
		box(root,Vector3([0.3,0.22,0.27,0.18,0.25][i],0.016,0.004),Vector3(0.44,0.24-i*0.11,0.04),INK)

static func corkboard(root:Node3D,color:Color) -> void:
	box(root,Vector3(1.1,0.76,0.03),Vector3(0,0,0.015),OAK_DARK)
	box(root,Vector3(1.02,0.68,0.01),Vector3(0,0,0.034),Color("c89a63"))
	var notes:=[PAPER,Color("ffe08a"),Color("9fdcc2"),Color("f7b0a3"),PAPER,Color("a9cdf0"),Color("ffe08a")]
	for i in 7:
		var at:=Vector3(-0.38+(i%4)*0.25,0.16-int(i/4)*0.32,0.042)
		var sheet:=box(root,Vector3(0.18,0.2 if i%2 else 0.14,0.005),at,notes[i])
		sheet.rotation.z=[0.06,-0.05,0.03,-0.08,0.05,-0.03,0.07][i]
		box(root,Vector3(0.022,0.022,0.02),at+Vector3(0,0.06,0.01),[RED,color][i%2])
		for k in 2:box(root,Vector3(0.11,0.01,0.004),at+Vector3(0,0.01-k*0.03,0.004),METAL)

static func frame(root:Node3D,kind:int,color:Color,soft:Color) -> void:
	box(root,Vector3(0.62,0.82,0.03),Vector3(0,0,0.015),OAK_DARK if kind!=1 else INK)
	box(root,Vector3(0.54,0.74,0.01),Vector3(0,0,0.033),PAPER)
	var z:=0.04
	match kind:
		0:
			# Paisaje: sol, cerros y agua.
			box(root,Vector3(0.46,0.62,0.004),Vector3(0,0.02,z),soft)
			box(root,Vector3(0.13,0.13,0.004),Vector3(0.09,0.17,z+0.003),Color("ffe08a"))
			for i in 3:box(root,Vector3(0.22,0.22,0.004),Vector3(-0.13+i*0.13,-0.06-0.02*(i%2),z+0.004+i*0.002),color.darkened(0.12*i)).rotation.z=PI/4
			box(root,Vector3(0.46,0.17,0.006),Vector3(0,-0.205,z+0.008),color.darkened(0.4))
		1:
			# Afiche abstracto.
			box(root,Vector3(0.46,0.66,0.004),Vector3(0,0,z),color.darkened(0.35))
			for i in 5:box(root,Vector3(0.38-i*0.07,0.045,0.004),Vector3(-0.02*i,0.2-i*0.09,z+0.004),soft if i%2 else Color("ffcb71"))
			box(root,Vector3(0.3,0.05,0.004),Vector3(0,-0.26,z+0.004),PAPER)
		_:
			# Gráfico enmarcado.
			for i in 5:
				var h:=0.12+0.08*i
				box(root,Vector3(0.06,h,0.004),Vector3(-0.18+i*0.09,-0.24+h/2,z),color if i%2 else soft)
			box(root,Vector3(0.42,0.01,0.004),Vector3(0,-0.25,z),INK)
			box(root,Vector3(0.28,0.03,0.004),Vector3(-0.06,0.28,z),INK)

static func wall_clock(root:Node3D) -> void:
	for i in 4:
		box(root,Vector3(0.36,0.15,0.03),Vector3(0,0,0.015),INK).rotation.z=i*PI/4
		box(root,Vector3(0.31,0.128,0.01),Vector3(0,0,0.034),PAPER).rotation.z=i*PI/4
	for i in 12:box(root,Vector3(0.008,0.024,0.004),Vector3(sin(i*TAU/12)*0.13,cos(i*TAU/12)*0.13,0.041),INK).rotation.z=-i*TAU/12
	box(root,Vector3(0.014,0.09,0.004),Vector3(-0.03,0.028,0.044),INK).rotation.z=0.85
	box(root,Vector3(0.01,0.12,0.004),Vector3(0.045,0.035,0.046),INK).rotation.z=-0.9
	box(root,Vector3(0.02,0.02,0.01),Vector3(0,0,0.046),RED)

static func wall_shelf(root:Node3D,color:Color) -> void:
	for y in [-0.25,0.15]:
		box(root,Vector3(1.1,0.035,0.24),Vector3(0,y,0.12),OAK)
		for x in [-0.4,0.4]:box(root,Vector3(0.03,0.1,0.16),Vector3(x,y-0.06,0.08),DARK)
	for i in 7:
		var h:float=[0.22,0.19,0.24,0.2][i%4]
		box(root,Vector3(0.055,h,0.17),Vector3(-0.48+i*0.062,-0.232+h/2,0.11),[color,CREAM,RED,Color("4d82c4"),color][i%5])
	pot(root,Vector3(0.3,-0.232,0.12),0.36)
	box(root,Vector3(0.18,0.14,0.14),Vector3(-0.3,0.238,0.12),Color("6b7897"))
	box(root,Vector3(0.06,0.18,0.06),Vector3(0.05,0.258,0.12),Color("ffcb71"))
	box(root,Vector3(0.12,0.04,0.08),Vector3(0.05,0.185,0.12),INK)
	box(root,Vector3(0.16,0.2,0.015),Vector3(0.33,0.265,0.1),OAK_DARK).rotation.x=-0.15

# Pantalla de tablero, en la pared o sobre su pie con ruedas.
static func screen(root:Node3D,size:Vector3,at:Vector3,firm:int,stand:bool) -> void:
	var z:=at.z+size.z/2
	box(root,size,at,INK)
	box(root,Vector3(size.x-0.06,size.y-0.06,0.008),Vector3(at.x,at.y,z),Color("10233a"))
	var tones:=[LIGHT[firm],MINT,Color("ffcb71")]
	for i in 8:
		var h:float=[0.1,0.16,0.13,0.22,0.19,0.27,0.24,0.32][i]
		lit(root,Vector3(0.04,h,0.004),Vector3(at.x-0.54+i*0.065,at.y-0.27+h/2,z+0.006),tones[0])
	for i in 4:lit(root,Vector3([0.34,0.22,0.4,0.28][i],0.022,0.004),Vector3(at.x+0.1+[0.17,0.11,0.2,0.14][i],at.y+0.05-i*0.09,z+0.006),tones[i%3])
	lit(root,Vector3(0.5,0.035,0.004),Vector3(at.x-0.3,at.y+0.27,z+0.006),PAPER)
	for i in 3:lit(root,Vector3(0.13,0.08,0.004),Vector3(at.x+0.17+i*0.17,at.y+0.24,z+0.006),tones[i].darkened(0.3))
	if stand:
		for x in [-0.3,0.3]:box(root,Vector3(0.05,0.84,0.05),Vector3(x,0.45,-0.02),DARK)
		box(root,Vector3(0.9,0.05,0.38),Vector3(0,0.06,0),DARK)
		for x in [-0.4,0.4]:box(root,Vector3(0.05,0.05,0.34),Vector3(x,0.025,0),INK)
		box(root,Vector3(0.66,0.025,0.24),Vector3(0,0.55,0.05),METAL)
		box(root,Vector3(0.34,0.06,0.18),Vector3(0,0.59,0.05),INK)

static func extinguisher(root:Node3D) -> void:
	box(root,Vector3(0.1,0.12,0.03),Vector3(0,0.05,0.015),METAL)
	for i in 4:box(root,Vector3(0.15,0.4,0.062),Vector3(0,-0.03,0.11),RED).rotation.y=i*PI/4
	box(root,Vector3(0.08,0.05,0.08),Vector3(0,0.19,0.11),RED.darkened(0.15))
	box(root,Vector3(0.05,0.06,0.05),Vector3(0,0.24,0.11),INK)
	box(root,Vector3(0.14,0.02,0.03),Vector3(0.04,0.28,0.11),INK).rotation.z=0.2
	box(root,Vector3(0.025,0.28,0.025),Vector3(0.1,0.08,0.11),INK)
	box(root,Vector3(0.1,0.13,0.01),Vector3(0,-0.03,0.19),PAPER)
	box(root,Vector3(0.2,0.2,0.01),Vector3(0,0.5,0.008),RED)
	box(root,Vector3(0.05,0.12,0.006),Vector3(0,0.49,0.015),PAPER)

static func aid_kit(root:Node3D) -> void:
	box(root,Vector3(0.46,0.36,0.14),Vector3(0,0,0.07),PAPER)
	box(root,Vector3(0.48,0.03,0.15),Vector3(0,0.05,0.07),METAL)
	box(root,Vector3(0.07,0.2,0.01),Vector3(0,-0.03,0.145),RED)
	box(root,Vector3(0.2,0.07,0.01),Vector3(0,-0.03,0.145),RED)

static func pegboard(root:Node3D,color:Color) -> void:
	box(root,Vector3(1.3,0.8,0.03),Vector3(0,0,0.015),Color("c9a77c"))
	for y in [-0.41,0.41]:box(root,Vector3(1.34,0.04,0.05),Vector3(0,y,0.02),DARK)
	var z:=0.055
	# Martillo, llaves, destornilladores, alicate y cinta.
	box(root,Vector3(0.035,0.34,0.03),Vector3(-0.52,0.03,z),OAK_DARK)
	box(root,Vector3(0.16,0.07,0.05),Vector3(-0.52,0.22,z),METAL)
	for i in 4:
		box(root,Vector3(0.03,0.24-i*0.03,0.015),Vector3(-0.33+i*0.09,0.15,z),METAL)
		box(root,Vector3(0.06,0.05,0.016),Vector3(-0.33+i*0.09,0.28-i*0.015,z),METAL)
	for i in 4:
		box(root,Vector3(0.018,0.14,0.018),Vector3(0.14+i*0.09,0.1,z),METAL)
		box(root,Vector3(0.04,0.12,0.04),Vector3(0.14+i*0.09,0.23,z),[RED,color,Color("ffcb71"),Color("4d82c4")][i])
	for x in [-1,1]:box(root,Vector3(0.03,0.2,0.025),Vector3(-0.28+x*0.03,-0.2,z),RED).rotation.z=x*0.16
	for i in 4:box(root,Vector3(0.17,0.07,0.04),Vector3(0.02,-0.2,z),Color("ffcb71") if i%2 else INK).rotation.z=i*PI/4
	box(root,Vector3(0.4,0.12,0.14),Vector3(0.38,-0.24,0.1),color)
	for i in 3:box(root,Vector3(0.1,0.05,0.005),Vector3(0.25+i*0.13,-0.24,0.172),PAPER)

static func world_map(root:Node3D,color:Color) -> void:
	box(root,Vector3(1.5,0.86,0.03),Vector3(0,0,0.015),OAK_DARK)
	box(root,Vector3(1.42,0.78,0.01),Vector3(0,0,0.034),Color("9fc7dc"))
	# Continentes en bloques y rutas con alfileres.
	for b in [[-0.45,0.17,0.34,0.24],[-0.5,0.05,0.18,0.1],[-0.34,-0.14,0.17,0.3],[0.02,0.2,0.22,0.14],[0.06,-0.06,0.22,0.3],[0.36,0.16,0.48,0.26],[0.42,0.0,0.2,0.12],[0.55,-0.2,0.2,0.13]]:
		box(root,Vector3(b[2],b[3],0.006),Vector3(b[0],b[1],0.041),Color("e6d3a0"))
	for r in [[-0.35,-0.1,0.05,0.18],[0.05,0.18,0.45,0.1],[0.45,0.1,0.55,-0.2]]:
		var from:=Vector2(r[0],r[1])
		var to:=Vector2(r[2],r[3])
		box(root,Vector3(from.distance_to(to),0.01,0.004),Vector3((from.x+to.x)/2,(from.y+to.y)/2,0.048),color).rotation.z=(to-from).angle()
		for p in [from,to]:box(root,Vector3(0.035,0.035,0.03),Vector3(p.x,p.y,0.055),RED)

static func foam(root:Node3D,color:Color) -> void:
	for x in 4:
		for y in 3:
			var at:=Vector3(-0.48+x*0.32,-0.32+y*0.32,0.02)
			var tint:=color.darkened(0.45) if (x+y)%2 else DARK
			box(root,Vector3(0.31,0.31,0.04),at,tint)
			for k in 3:
				var rib:=Vector3(0.05,0.3,0.05) if (x+y)%2 else Vector3(0.3,0.05,0.05)
				box(root,rib,at+Vector3(-0.1+k*0.1 if (x+y)%2 else 0.0,0.0 if (x+y)%2 else -0.1+k*0.1,0.04),tint.lightened(0.08))

static func patch_panel(root:Node3D,soft:Color) -> void:
	box(root,Vector3(0.9,0.66,0.1),Vector3(0,0,0.05),DARK)
	for r in 3:
		box(root,Vector3(0.82,0.13,0.02),Vector3(0,0.2-r*0.2,0.105),INK)
		for k in 8:
			box(root,Vector3(0.05,0.045,0.012),Vector3(-0.34+k*0.097,0.19-r*0.2,0.118),METAL)
			if (k*3+r)%4!=0:lit(root,Vector3(0.016,0.012,0.008),Vector3(-0.34+k*0.097,0.235-r*0.2,0.118),soft if k%3 else Color("ffcb71"))
	for i in 5:box(root,Vector3(0.022,0.2,0.022),Vector3(-0.245+i*0.145,0.1-0.2*(i%2),0.135),[RED,Color("4d82c4"),Color("ffcb71"),soft,Color("57cfa3")][i])
	for x in [-0.3,0.3]:box(root,Vector3(0.06,0.5,0.04),Vector3(x,0.58,0.03),METAL)

# --- En el suelo ---

static func rug(root:Node3D,color:Color,soft:Color) -> void:
	# Tela: el color la delata y superficie.gdshaderinc le pone la trama.
	var base:=color.lerp(CREAM,0.35)
	for part in [[Vector3(2.6,0.012,2.0),base.darkened(0.2)],[Vector3(2.4,0.016,1.8),base],[Vector3(2.1,0.02,1.5),soft.lerp(CREAM,0.45)],[Vector3(1.9,0.024,1.3),base]]:
		box(root,part[0],Vector3(0,part[0].y/2,0),part[1]).set_meta("kind",0.5)

static func floor_lines(root:Node3D) -> void:
	for z in [-1.1,1.1]:box(root,Vector3(3.0,0.006,0.09),Vector3(0,0.003,z),Color("f2c230"))
	for x in [-1.5,1.5]:box(root,Vector3(0.09,0.006,2.29),Vector3(x,0.003,0),Color("f2c230"))
	for i in 9:box(root,Vector3(0.07,0.005,0.5),Vector3(-1.2+i*0.3,0.003,0.82),Color("f2c230")).rotation.y=0.7
