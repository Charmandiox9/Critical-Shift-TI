extends RefCounted
# Muebles hechos con código. Una casilla mide 1 unidad y el frente mira hacia +Z.
# Lo que aún no tiene modelo sale como bloque, con medidas y color tomados de su PNG.
const BASE="res://assets/oficina/"
const SCREEN=preload("res://assets/ui/pantalla.gdshader")
const OAK=Color("e0a465")
const OAK_DARK=Color("b87a45")
const GREEN=Color("2c8f6d")
const GREEN_DARK=Color("1f6a53")
const STEEL=Color("9db4cc")
const INK=Color("2b2d45")
const LEAF=Color("4fb477")
const LEAF_DARK=Color("2f8f63")
const CREAM=Color("e9dcc0")
# Mallas y materiales compartidos: Godot dibuja juntos los que se repiten.
static var _boxes:Dictionary={}
static var _paints:Dictionary={}
static var _sizes:Dictionary={}

static func paint(color:Color,rough:=0.85) -> StandardMaterial3D:
	var key:=color.to_html()+str(rough)
	if not _paints.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=color
		m.roughness=rough
		if color.a<1.0:m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		_paints[key]=m
	return _paints[key]

static func box(parent:Node3D,size:Vector3,at:Vector3,color:Color,rough:=0.85) -> MeshInstance3D:
	if not _boxes.has(size):
		var mesh:=BoxMesh.new()
		mesh.size=size
		_boxes[size]=mesh
	var node:=MeshInstance3D.new()
	node.mesh=_boxes[size]
	node.material_override=paint(color,rough)
	node.position=at
	parent.add_child(node)
	return node

static func make(asset:String) -> Node3D:
	var root:=Node3D.new()
	match asset:
		"nexo_mesa":oak_desk(root)
		"soporte":tech_desk(root)
		"nexo_jardin":planter(root)
		"planta":pot(root,Vector3.ZERO,1.0)
		"puerta":door(root)
		"muro_izq":wall(root,false,false)
		"muro_der":wall(root,true,false)
		"ventana_izq":wall(root,false,true)
		"ventana_der":wall(root,true,true)
		_:block(root,asset)
	return root

static func legs(root:Node3D,w:float,d:float,h:float,color:Color) -> void:
	for x in [-1,1]:
		for z in [-1,1]:box(root,Vector3(0.09,h,0.09),Vector3(x*(w/2-0.08),h/2,z*(d/2-0.08)),color)

static func monitor(root:Node3D,at:Vector3,turn:=0.0) -> void:
	var group:=Node3D.new()
	group.position=at
	group.rotation.y=turn
	root.add_child(group)
	box(group,Vector3(0.24,0.03,0.18),Vector3(0,0.015,0),INK)
	box(group,Vector3(0.06,0.16,0.05),Vector3(0,0.1,-0.02),INK)
	box(group,Vector3(0.62,0.42,0.05),Vector3(0,0.38,0),INK,0.5)
	var glass:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(0.55,0.35)
	glass.mesh=quad
	glass.position=Vector3(0,0.38,0.027)
	var shine:=ShaderMaterial.new()
	shine.shader=SCREEN
	shine.set_shader_parameter("seed",at.x*7.0+at.z*3.0)
	glass.material_override=shine
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.add_child(glass)

static func keyboard(root:Node3D,at:Vector3) -> void:
	box(root,Vector3(0.42,0.025,0.15),at,INK)
	for r in 3:box(root,Vector3(0.38,0.012,0.032),at+Vector3(0,0.018,-0.045+r*0.045),Color("6f7c9c"))

static func oak_desk(root:Node3D) -> void:
	legs(root,1.5,0.8,0.62,INK)
	box(root,Vector3(1.5,0.08,0.8),Vector3(0,0.66,0),OAK)
	box(root,Vector3(1.5,0.03,0.03),Vector3(0,0.61,0.39),OAK_DARK)
	box(root,Vector3(0.46,0.56,0.7),Vector3(-0.46,0.33,0),GREEN)
	for i in 3:
		box(root,Vector3(0.4,0.15,0.02),Vector3(-0.46,0.15+i*0.18,0.36),GREEN_DARK)
		box(root,Vector3(0.13,0.025,0.025),Vector3(-0.46,0.17+i*0.18,0.38),CREAM)
	monitor(root,Vector3(-0.05,0.7,-0.18),0.12)
	keyboard(root,Vector3(-0.05,0.715,0.18))
	box(root,Vector3(0.24,0.012,0.3),Vector3(-0.5,0.706,0.15),Color("f5efdf")).rotation.y=0.25
	box(root,Vector3(0.09,0.1,0.09),Vector3(0.28,0.75,0.2),Color("e8684a"))
	pot(root,Vector3(0.56,0.7,-0.12),0.62)

static func tech_desk(root:Node3D) -> void:
	legs(root,1.6,0.82,0.62,INK)
	box(root,Vector3(1.6,0.08,0.82),Vector3(0,0.66,0),STEEL,0.5)
	box(root,Vector3(1.6,0.03,0.03),Vector3(0,0.61,0.4),Color("7d93b0"))
	monitor(root,Vector3(-0.36,0.7,-0.2),0.14)
	monitor(root,Vector3(0.36,0.7,-0.2),-0.14)
	keyboard(root,Vector3(-0.12,0.715,0.18))
	box(root,Vector3(0.08,0.03,0.11),Vector3(0.24,0.715,0.18),CREAM)
	box(root,Vector3(0.22,0.05,0.3),Vector3(0.6,0.725,0.16),INK)
	box(root,Vector3(0.03,0.02,0.03),Vector3(0.67,0.755,0.27),Color("72f0cd"))

static func leaf(root:Node3D,at:Vector3,turn:float,lean:float,length:float,color:Color) -> void:
	var node:=MeshInstance3D.new()
	var key:="leaf%.2f"%length
	if not _boxes.has(key):
		var mesh:=CylinderMesh.new()
		mesh.top_radius=0.0
		mesh.bottom_radius=0.12
		mesh.height=length
		mesh.radial_segments=4
		mesh.rings=1
		_boxes[key]=mesh
	node.mesh=_boxes[key]
	node.material_override=paint(color)
	# Gira sobre su base: primero se inclina y luego rota alrededor de la maceta.
	var tilt:=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,lean)
	node.transform=Transform3D(tilt*Basis.from_scale(Vector3(1,1,0.35)),at+tilt*Vector3(0,length/2,0))
	root.add_child(node)

static func pot(root:Node3D,at:Vector3,scale:float) -> void:
	box(root,Vector3(0.34,0.28,0.34)*scale,at+Vector3(0,0.14*scale,0),CREAM)
	box(root,Vector3(0.28,0.02,0.28)*scale,at+Vector3(0,0.285*scale,0),Color("6b4b3a"))
	for i in 9:
		leaf(root,at+Vector3(0,0.27*scale,0),i*TAU/9*2.0,0.18+0.09*(i%5),(0.72-0.05*(i%4))*scale,LEAF if i%2 else LEAF_DARK)

static func planter(root:Node3D) -> void:
	box(root,Vector3(1.6,0.34,0.5),Vector3(0,0.17,0),OAK)
	box(root,Vector3(1.62,0.06,0.52),Vector3(0,0.15,0),GREEN)
	box(root,Vector3(1.5,0.02,0.4),Vector3(0,0.345,0),Color("6b4b3a"))
	for x in [-0.5,0.0,0.5]:pot(root,Vector3(x,0.3,0),0.86)

static func door(root:Node3D) -> void:
	box(root,Vector3(0.08,1.5,0.12),Vector3(-0.46,0.75,0),INK)
	box(root,Vector3(0.08,1.5,0.12),Vector3(0.46,0.75,0),INK)
	box(root,Vector3(1.0,0.08,0.12),Vector3(0,1.5,0),INK)
	box(root,Vector3(0.84,1.46,0.07),Vector3(0,0.73,0),Color("3f7f8c"))
	box(root,Vector3(0.06,0.06,0.06),Vector3(0.3,0.72,0.06),Color("ffcb71"))

# Panel de una casilla. Los de «der» corren a lo largo de Z.
static func wall(root:Node3D,turned:bool,window:bool) -> void:
	if turned:root.rotation.y=PI/2
	box(root,Vector3(1.0,0.3,0.14),Vector3(0,0.15,0),Color("434a68"))
	box(root,Vector3(1.0,0.07,0.16),Vector3(0,1.42,0),Color("dfe5f0"))
	box(root,Vector3(0.05,1.1,0.1),Vector3(-0.475,0.85,0),Color("dfe5f0") if window else Color("8e9ab5"))
	var pane:=box(root,Vector3(0.95,1.09,0.05),Vector3(0.025,0.845,0),Color(0.45,0.78,0.9,0.42) if window else Color(0.68,0.74,0.86,0.34),0.15)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if window:box(root,Vector3(0.95,0.05,0.08),Vector3(0.025,0.85,0),Color("e9dcc0"))

# Panel de piso a techo para la primera persona.
static func panel(root:Node3D,turned:bool,kind:String,tall:float) -> void:
	if turned:root.rotation.y=PI/2
	var paint_color:=Color("3a4363") if kind=="cerrado" else Color("ebe4d6")
	if kind=="dintel":
		box(root,Vector3(1.0,tall-2.2,0.14),Vector3(0,(tall+2.2)/2,0),paint_color)
		return
	if kind in ["muro","cerrado"]:
		box(root,Vector3(1.0,tall,0.14),Vector3(0,tall/2,0),paint_color)
		box(root,Vector3(1.0,0.12,0.17),Vector3(0,0.06,0),Color("434a68"))
		if kind=="muro":box(root,Vector3(1.0,0.04,0.16),Vector3(0,1.0,0),Color("93a9c4"))
		return
	# Ventana interior o fachada: zócalo, vidrio y cabezal.
	box(root,Vector3(1.0,0.8,0.14),Vector3(0,0.4,0),paint_color)
	box(root,Vector3(1.0,0.12,0.17),Vector3(0,0.06,0),Color("434a68"))
	box(root,Vector3(1.0,0.05,0.2),Vector3(0,0.82,0),CREAM)
	box(root,Vector3(1.0,tall-2.2,0.14),Vector3(0,(tall+2.2)/2,0),paint_color)
	box(root,Vector3(0.05,1.4,0.1),Vector3(-0.475,1.5,0),Color("8e9ab5"))
	var pane:=box(root,Vector3(0.95,1.4,0.03),Vector3(0.025,1.5,0),Color(0.6,0.82,0.95,0.16),0.1)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func block(root:Node3D,asset:String) -> void:
	if not _sizes.has(asset):_sizes[asset]=measure(asset)
	var data:Array=_sizes[asset]
	box(root,data[0],Vector3(0,data[0].y/2,0),data[1])
	box(root,Vector3(data[0].x*0.9,0.04,data[0].z*0.9),Vector3(0,data[0].y+0.02,0),data[1].lightened(0.25))

# El dibujo isométrico da las medidas: ancho = (x+z)*32 px y alto = ancho/2 + altura*39 px.
static func measure(asset:String) -> Array:
	var texture:Texture2D=load(BASE+asset+".png")
	var image:=texture.get_image()
	if image.is_compressed():image.decompress()
	var used:=image.get_used_rect()
	var sum:=Vector3.ZERO
	var count:=0
	for x in range(used.position.x,used.end.x,3):
		for y in range(used.position.y,used.end.y,3):
			var c:=image.get_pixel(x,y)
			if c.a<0.5:continue
			sum+=Vector3(c.r,c.g,c.b)
			count+=1
	sum/=maxi(1,count)
	var side:=clampf(used.size.x/64.0,0.35,0.95)
	return [Vector3(side,clampf((used.size.y-used.size.x/2.0)/39.0,0.3,1.7),side),Color(sum.x,sum.y,sum.z)]
