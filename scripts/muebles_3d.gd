extends RefCounted
# Muebles hechos con código. Una casilla mide 1 unidad y el frente mira hacia +Z.
# Lo que aún no tiene modelo sale como bloque, con medidas y color tomados de su PNG.
const BASE="res://assets/oficina/"
const SURFACE=preload("res://assets/oficina/superficie.gdshader")
const SCREEN=preload("res://assets/ui/pantalla.gdshader")
const PERSON=preload("res://assets/oficina/persona.gdshader")
const HELD=preload("res://assets/oficina/objeto.gdshader")
const GLASS=preload("res://assets/oficina/vidrio.gdshader")
const OAK=Color("e0a465")
const OAK_DARK=Color("b87a45")
const GREEN=Color("2c8f6d")
const GREEN_DARK=Color("1f6a53")
const STEEL=Color("9db4cc")
const INK=Color("2b2d45")
const LEAF=Color("4fb477")
const LEAF_DARK=Color("2f8f63")
const CREAM=Color("e9dcc0")
const PAPER=Color("f5efdf")
const PUTTY=Color("b5aa8c")
const MINT=Color("72f0cd")
const WALL=Color("ebe4d6")
const FRAME=Color("39415c")
# Ancho y fondo que ocupa cada mueble al chocar. El resto ocupa casi toda su casilla.
const FEET={"nexo_mesa":Vector2(1.3,0.7),"soporte":Vector2(1.3,0.7),"nexo_jardin":Vector2(1.3,0.7),
	"nexo_biblio":Vector2(1.1,0.45),"nexo_butaca":Vector2(0.95,0.9),"nexo_cafe":Vector2(1.25,0.65),
	"nexo_copias":Vector2(0.95,0.75),"nexo_recepcion":Vector2(1.5,0.85),"nexo_turnos":Vector2(0.6,0.5),
	"cafe":Vector2(1.42,0.72),"sofa":Vector2(1.6,0.78),"planta":Vector2(0.5,0.5),"cajas":Vector2(1.05,0.75),"gerencia":Vector2(1.5,0.8),"reunion":Vector2(1.5,1.3),
	"ruta_palet":Vector2(1.3,1.15),"ruta_cinta":Vector2(1.6,0.85),"ruta_estante":Vector2(1.3,0.65),
	"ruta_carro":Vector2(1.25,0.7),"ruta_bascula":Vector2(0.95,0.95),"ruta_control":Vector2(1.4,0.75),
	"ruta_barrera":Vector2(1.5,0.35),"ruta_mapa":Vector2(1.3,0.3),"banco":Vector2(1.45,0.75),
	"impresora":Vector2(0.8,0.65),"rack":Vector2(0.8,0.85),"switch":Vector2(0.8,0.85),
	"prisma_mesa":Vector2(1.4,0.75),"prisma_camara":Vector2(0.9,0.7),"prisma_foco":Vector2(0.8,0.7),
	"prisma_altavoz":Vector2(0.72,0.62),"prisma_mezcla":Vector2(1.4,0.75),"prisma_neon":Vector2(1.2,0.4),
	"prisma_sofa":Vector2(1.45,0.85),"prisma_panel":Vector2(1.2,0.44),
	"nodo_rack":Vector2(0.88,0.85),"nodo_fibra":Vector2(0.88,0.88),"nodo_disco":Vector2(0.88,0.85),
	"nodo_noc":Vector2(1.4,0.75),"nodo_ups":Vector2(0.88,0.85),"nodo_aire":Vector2(0.88,0.88),
	"nodo_baliza":Vector2(0.62,0.62),"nodo_red":Vector2(1.3,0.3)}
# Mallas y materiales compartidos: Godot dibuja juntos los que se repiten.
static var _boxes:Dictionary={}
static var _paints:Dictionary={}
static var _sizes:Dictionary={}
static var _faces:Dictionary={}
static var _models:Dictionary={}

static func paint(color:Color,rough:=0.85) -> StandardMaterial3D:
	var key:=color.to_html()+str(rough)
	if not _paints.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=color
		m.roughness=rough
		if color.a<1.0:
			m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			# El vidrio refleja apenas: las lámparas no deben verse como un sol en la ventana.
			m.roughness=maxf(rough,0.45)
			m.metallic_specular=0.15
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

# Cuerpo redondeado dentro de una caja de ese tamaño. soft 2 es un huevo; 4 ya parece una caja de cantos blandos.
static func round_box(parent:Node3D,size:Vector3,at:Vector3,color:Color,soft:=2.5) -> MeshInstance3D:
	var key:="redondo%.1f"%soft
	if not _boxes.has(key):_boxes[key]=_egg(2.0/soft)
	var node:=MeshInstance3D.new()
	node.mesh=_boxes[key]
	node.material_override=paint(color)
	node.scale=size
	node.position=at
	parent.add_child(node)
	return node

static func _egg(power:float) -> ArrayMesh:
	const AROUND=16
	const UP=10
	var bend:=func(v:float,e:float):return signf(v)*pow(absf(v),e)
	var points:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var order:=PackedInt32Array()
	for r in UP+1:
		var v:=-PI/2+PI*r/UP
		for k in AROUND+1:
			var u:=TAU*k/AROUND
			points.append(Vector3(bend.call(cos(v),power)*bend.call(sin(u),power),bend.call(sin(v),power),bend.call(cos(v),power)*bend.call(cos(u),power))*0.5)
			var out:=Vector3(bend.call(cos(v),2-power)*bend.call(sin(u),2-power),bend.call(sin(v),2-power),bend.call(cos(v),2-power)*bend.call(cos(u),2-power))
			normals.append(out.normalized() if r not in [0,UP] else Vector3(0,signf(v),0))
			if r==UP or k==AROUND:continue
			var i:=r*(AROUND+1)+k
			order.append_array([i,i+AROUND+1,i+1,i+1,i+AROUND+1,i+AROUND+2])
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_INDEX]=order
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

# Cilindro o cono de eje vertical.
static func tube(parent:Node3D,low:float,high:float,tall:float,at:Vector3,color:Color,rough:=0.85) -> MeshInstance3D:
	var key:=[low,high,tall]
	if not _boxes.has(key):
		var mesh:=CylinderMesh.new()
		mesh.bottom_radius=low
		mesh.top_radius=high
		mesh.height=tall
		mesh.radial_segments=16
		mesh.rings=1
		_boxes[key]=mesh
	var node:=MeshInstance3D.new()
	node.mesh=_boxes[key]
	node.material_override=paint(color,rough)
	node.position=at
	parent.add_child(node)
	return node

# Anillo acostado: se gira para armazones y asas.
static func ring(parent:Node3D,inner:float,outer:float,at:Vector3,color:Color) -> MeshInstance3D:
	var key:=["anillo",inner,outer]
	if not _boxes.has(key):
		var mesh:=TorusMesh.new()
		mesh.inner_radius=inner
		mesh.outer_radius=outer
		mesh.rings=20
		mesh.ring_segments=8
		_boxes[key]=mesh
	var node:=MeshInstance3D.new()
	node.mesh=_boxes[key]
	node.material_override=paint(color)
	node.position=at
	parent.add_child(node)
	return node

# Cada modelo se arma una sola vez; las copias reutilizan sus mallas.
static func once(key:String,maker:Callable,held:=false) -> Node3D:
	if not _models.has(key):
		var first:=Node3D.new()
		maker.call(first)
		bake(first,true,false,held)
		var parts:=[]
		for node in first.find_children("*","MeshInstance3D",true,false):
			parts.append([node.mesh,node.material_override,_inside(first,node),node.cast_shadow])
		_models[key]=[first.transform,parts]
		first.free()
	var root:=Node3D.new()
	root.transform=_models[key][0]
	for part in _models[key][1]:
		var node:=MeshInstance3D.new()
		node.mesh=part[0]
		node.material_override=part[1]
		node.transform=part[2]
		node.cast_shadow=part[3]
		root.add_child(node)
	return root

# Posición de una pieza respecto de la raíz del modelo.
static func _inside(root:Node3D,node:Node3D) -> Transform3D:
	var place:=node.transform
	var up:Node=node.get_parent()
	while up!=root:
		place=up.transform*place
		up=up.get_parent()
	return place

static func make(asset:String) -> Node3D:
	return once(asset,_shape.bind(asset))

static func _shape(root:Node3D,asset:String) -> void:
	match asset:
		"nexo_mesa":oak_desk(root)
		"soporte":tech_desk(root)
		"nexo_jardin":planter(root)
		"nexo_recepcion":reception(root)
		"nexo_biblio":bookcase(root)
		"nexo_butaca":armchair(root)
		"nexo_cafe":coffee(root)
		"nexo_turnos":kiosk(root)
		"nexo_copias":copier(root)
		"cajas":boxes(root)
		"gerencia":executive(root)
		"reunion":meeting(root)
		"planta":pot(root,Vector3.ZERO,1.0)
		"puerta":door(root)
		"muro_izq":wall(root,false,false)
		"muro_der":wall(root,true,false)
		"ventana_izq":wall(root,false,true)
		"ventana_der":wall(root,true,true)
		_:
			# Se cargan aquí porque esos guiones heredan de este.
			if not ["decor","extra","ruta","prisma","nodo"].any(func(firm):return load("res://scripts/muebles_%s.gd"%firm).build(root,asset)):block(root,asset)

# Une las cajas opacas en una sola malla con el color en los vértices: se dibujan de una vez.
# Las luces se unen por color; vidrios y pantallas quedan aparte. Con deep incluye los grupos internos.
# moving es para personas: el ruido va pegado al cuerpo y su piel no se confunde con madera.
# held es para lo que se lleva en la mano: también se mueve, pero es un objeto.
static func bake(root:Node3D,deep:bool,moving:=false,held:=false) -> void:
	var name:="persona" if moving else ("objeto" if held else "vertices")
	if not _paints.has(name):
		var skin:=ShaderMaterial.new()
		skin.shader=PERSON if moving else (HELD if held else SURFACE)
		_paints[name]=skin
	var groups:={}
	for node in root.find_children("*","MeshInstance3D",deep,false):
		var m:=node.material_override as StandardMaterial3D
		if m==null or m.albedo_color.a<1.0 or m.roughness<0.8:continue
		var coat:Material=m if m.emission_enabled else _paints[name]
		if not groups.has(coat):groups[coat]=[]
		groups[coat].append(node)
	for coat in groups:_merge(root,groups[coat],coat)

static func _merge(root:Node3D,nodes:Array,coat:Material) -> void:
	var moving:bool=coat==_paints.get("persona")
	var points:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var colors:=PackedColorArray()
	var order:=PackedInt32Array()
	var tangents:=PackedFloat32Array()
	var spots:=PackedVector2Array()
	var halves:=PackedVector2Array()
	for node in nodes:
		var place:=_inside(root,node)
		var data:Array=node.mesh.surface_get_arrays(0)
		var base:=points.size()
		points.append_array(place*data[Mesh.ARRAY_VERTEX])
		normals.append_array(Transform3D(place.basis.inverse().transposed(),Vector3.ZERO)*data[Mesh.ARRAY_NORMAL])
		var tint:=PackedColorArray()
		tint.resize(points.size()-base)
		var color:Color=node.material_override.albedo_color
		color.a=node.get_meta("kind",_stuff(color,place.basis*node.get_aabb().size,moving))
		tint.fill(color)
		colors.append_array(tint)
		for i in data[Mesh.ARRAY_INDEX]:order.append(base+i)
		var face:=_face_data(node.mesh,data)
		spots.append_array(face[1])
		halves.append_array(face[2])
		for i in face[0].size():
			var along:Vector3=(place.basis*face[0][i]).normalized()
			tangents.append_array([along.x,along.y,along.z,face[3][i]])
		node.free()
	for i in normals.size():normals[i]=normals[i].normalized()
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=order
	arrays[Mesh.ARRAY_TANGENT]=tangents
	arrays[Mesh.ARRAY_TEX_UV]=spots
	arrays[Mesh.ARRAY_TEX_UV2]=halves
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var whole:=MeshInstance3D.new()
	whole.mesh=mesh
	whole.material_override=coat
	root.add_child(whole)

# Para cada vértice: hacia dónde corre la cara, su lugar en ella y la mitad de su tamaño, en metros.
# superficie.gdshader redondea los cantos con esto. Lo que no es una caja queda sin redondear.
static func _face_data(mesh:Mesh,data:Array) -> Array:
	if _faces.has(mesh):return _faces[mesh]
	var along:=PackedVector3Array()
	var spots:=PackedVector2Array()
	var halves:=PackedVector2Array()
	var turns:=PackedFloat32Array()
	for i in data[Mesh.ARRAY_VERTEX].size():
		var at:Vector3=data[Mesh.ARRAY_VERTEX][i]
		var out:Vector3=data[Mesh.ARRAY_NORMAL][i]
		if not mesh is BoxMesh:
			along.append(out.cross(Vector3.UP if absf(out.y)<0.9 else Vector3.RIGHT).normalized())
			spots.append(Vector2.ZERO)
			halves.append(Vector2.ZERO)
			turns.append(1.0)
			continue
		var axis:=out.abs().max_axis_index()
		var a:=(axis+1)%3
		var b:=(axis+2)%3
		var dir:=Vector3.ZERO
		dir[a]=1.0
		along.append(dir)
		spots.append(Vector2(at[a],at[b]))
		# Un panel de un metro sigue en el de al lado: ahí no hay canto.
		var size:Vector3=mesh.size
		if is_equal_approx(size.x,1.0):size.x=40.0
		halves.append(Vector2(size[a],size[b])/2)
		turns.append(signf(out[axis]))
	_faces[mesh]=[along,spots,halves,turns]
	return _faces[mesh]

# De qué es cada caja, según su color: ver superficie.gdshader. La veta sigue el lado más largo.
static func _stuff(color:Color,size:Vector3,moving:bool) -> float:
	if moving:
		if color.h>0.02 and color.h<0.1 and color.s>0.25 and color.s<0.6 and color.v>0.5:return 0.875
		return 0.5 if color.s>0.3 and (color.h>0.14 or color.s>0.6) else 0.0
	if color.h>0.04 and color.h<0.12 and color.s>0.35 and color.v>0.3:return (1+size.abs().max_axis_index())/8.0
	# Grises azulados y tonos muy oscuros: metal o plástico. Las hojas quedan mate.
	if color.v<0.3 or (color.h>0.5 and color.h<0.7 and color.s<0.45):return 0.625
	if color.is_equal_approx(LEAF) or color.is_equal_approx(LEAF_DARK):return 1.0
	return 0.75 if color.s>0.4 else 0.0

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

# Pieza que brilla sola: pantallas y luces de estado.
static func lit(parent:Node3D,size:Vector3,at:Vector3,color:Color) -> void:
	var key:="lit"+color.to_html()
	if not _paints.has(key):
		var m:=StandardMaterial3D.new()
		# Oscura por fuera: así su color viene de la luz propia y no se lava.
		m.albedo_color=color.darkened(0.7)
		m.emission_enabled=true
		m.emission=color
		m.emission_energy_multiplier=1.4
		_paints[key]=m
	box(parent,size,at,color).material_override=_paints[key]

static func cup(root:Node3D,at:Vector3,color:Color) -> void:
	box(root,Vector3(0.08,0.1,0.08),at+Vector3(0,0.05,0),color)
	box(root,Vector3(0.06,0.005,0.06),at+Vector3(0,0.101,0),Color("4a3024"))
	box(root,Vector3(0.03,0.05,0.015),at+Vector3(0.053,0.05,0),color)

static func reception(root:Node3D) -> void:
	box(root,Vector3(1.5,0.08,0.66),Vector3(0,0.05,-0.02),INK)
	box(root,Vector3(1.54,0.7,0.1),Vector3(0,0.42,0.33),GREEN)
	for x in [-0.72,0.72]:box(root,Vector3(0.1,0.7,0.7),Vector3(x,0.42,0),GREEN_DARK)
	# Listones del frente y placa.
	for i in 12:box(root,Vector3(0.035,0.66,0.02),Vector3(-0.715+i*0.13,0.42,0.39),Color("63c9a6"))
	box(root,Vector3(0.5,0.24,0.025),Vector3(0,0.47,0.405),CREAM)
	box(root,Vector3(0.43,0.17,0.025),Vector3(0,0.47,0.412),GREEN)
	box(root,Vector3(0.28,0.03,0.025),Vector3(0,0.49,0.418),CREAM)
	box(root,Vector3(0.18,0.02,0.025),Vector3(0,0.44,0.418),CREAM)
	# Mesa de trabajo y mostrador alto hacia el público.
	box(root,Vector3(1.58,0.06,0.78),Vector3(0,0.79,0),OAK)
	box(root,Vector3(1.5,0.2,0.08),Vector3(0,0.91,0.3),PUTTY)
	box(root,Vector3(1.6,0.05,0.28),Vector3(0,1.03,0.32),OAK)
	box(root,Vector3(1.6,0.02,0.02),Vector3(0,1.0,0.45),OAK_DARK)
	# Por dentro, cajonera y el puesto de Inés.
	box(root,Vector3(0.4,0.6,0.5),Vector3(-0.45,0.43,-0.08),OAK_DARK)
	for i in 3:box(root,Vector3(0.12,0.02,0.02),Vector3(-0.45,0.25+i*0.18,-0.34),CREAM)
	monitor(root,Vector3(0.3,0.82,0.05),PI)
	keyboard(root,Vector3(0.3,0.835,-0.22))
	# Folletos, timbre y lapicero.
	for i in 3:box(root,Vector3(0.15,0.012,0.2),Vector3(-0.5+i*0.01,1.06+i*0.012,0.32),[PAPER,Color("8fd6bd"),PAPER][i]).rotation.y=0.15*i
	box(root,Vector3(0.1,0.02,0.1),Vector3(0.08,1.065,0.33),INK)
	box(root,Vector3(0.07,0.035,0.07),Vector3(0.08,1.09,0.33),Color("ffcb71"),0.3)
	box(root,Vector3(0.07,0.1,0.07),Vector3(0.6,1.105,0.3),GREEN_DARK)
	for i in 3:box(root,Vector3(0.012,0.12,0.012),Vector3(0.58+i*0.02,1.19,0.29+0.01*i),[Color("e8684a"),INK,Color("4d82c4")][i]).rotation.z=0.12*(1-i)

static func bookcase(root:Node3D) -> void:
	var tall:=1.66
	box(root,Vector3(1.02,tall,0.03),Vector3(0,tall/2,-0.18),OAK_DARK)
	for x in [-0.53,0.53]:box(root,Vector3(0.05,tall,0.4),Vector3(x,tall/2,0),OAK)
	box(root,Vector3(1.14,0.05,0.43),Vector3(0,tall+0.02,0),OAK)
	box(root,Vector3(1.02,0.1,0.36),Vector3(0,0.05,0),OAK_DARK)
	var colors:=[GREEN,Color("d9574f"),Color("bcd4bd"),CREAM,Color("3f6fa3"),GREEN_DARK]
	for s in 4:
		var y:=0.12+s*0.39
		box(root,Vector3(1.02,0.03,0.37),Vector3(0,y,0),OAK)
		var x:=-0.47
		var n:=s*5
		while x<0.44:
			n+=1
			# En cada estante queda un hueco con algo distinto.
			if s==1 and x>0.1 and x<0.2:
				box(root,Vector3(0.24,0.2,0.2),Vector3(0.28,y+0.115,0.02),CREAM)
				box(root,Vector3(0.12,0.05,0.01),Vector3(0.28,y+0.13,0.125),INK)
				break
			if s==2 and x>-0.1 and x<0.0:
				pot(root,Vector3(0.05,y+0.015,0.03),0.38)
				x=0.16
			var h:float=[0.28,0.25,0.3,0.26][n*7%4]
			var w:float=[0.05,0.065,0.08][n*5%3]
			box(root,Vector3(w,h,0.24),Vector3(x+w/2,y+0.015+h/2,0.02),colors[n*11%6 if n%2 else n%6])
			box(root,Vector3(w*0.7,0.03,0.005),Vector3(x+w/2,y+0.015+h*0.7,0.142),PAPER)
			x+=w+0.004
	# Cajas de archivo encima.
	box(root,Vector3(0.34,0.18,0.28),Vector3(-0.28,tall+0.135,0),PUTTY)
	box(root,Vector3(0.1,0.05,0.01),Vector3(-0.28,tall+0.14,0.143),PAPER)

static func armchair(root:Node3D) -> void:
	var cloth:=Color("35a67f")
	var soft:=Color("57cfa3")
	for x in [-0.36,0.36]:
		for z in [-0.32,0.32]:box(root,Vector3(0.07,0.1,0.07),Vector3(x,0.05,z),INK)
	box(root,Vector3(0.9,0.2,0.84),Vector3(0,0.19,0),GREEN)
	box(root,Vector3(0.6,0.14,0.62),Vector3(0,0.36,0.09),soft)
	box(root,Vector3(0.58,0.02,0.02),Vector3(0,0.3,0.405),GREEN_DARK)
	var back:=box(root,Vector3(0.88,0.62,0.18),Vector3(0,0.6,-0.34),cloth)
	back.rotation.x=-0.1
	var pad:=box(root,Vector3(0.58,0.42,0.1),Vector3(0,0.62,-0.23),soft)
	pad.rotation.x=-0.1
	for x in [-0.4,0.4]:
		box(root,Vector3(0.14,0.34,0.76),Vector3(x,0.4,0.03),GREEN)
		box(root,Vector3(0.18,0.045,0.8),Vector3(x,0.59,0.03),OAK)
	var cushion:=box(root,Vector3(0.3,0.28,0.1),Vector3(0.1,0.56,-0.1),CREAM)
	cushion.rotation=Vector3(-0.3,0,0.12)

static func coffee(root:Node3D) -> void:
	box(root,Vector3(1.16,0.08,0.52),Vector3(0,0.04,-0.02),INK)
	box(root,Vector3(1.22,0.74,0.58),Vector3(0,0.45,0),GREEN)
	for x in [-0.3,0.3]:
		box(root,Vector3(0.56,0.62,0.02),Vector3(x,0.46,0.295),Color("38a37f"))
		box(root,Vector3(0.025,0.14,0.025),Vector3(x-signf(x)*0.2,0.6,0.315),CREAM)
	box(root,Vector3(1.3,0.06,0.66),Vector3(0,0.85,0),OAK)
	# Cafetera con sus dos salidas.
	box(root,Vector3(0.46,0.5,0.1),Vector3(-0.28,1.13,-0.18),CREAM)
	box(root,Vector3(0.46,0.16,0.36),Vector3(-0.28,1.31,-0.05),CREAM)
	box(root,Vector3(0.46,0.05,0.36),Vector3(-0.28,0.905,-0.05),INK)
	box(root,Vector3(0.4,0.29,0.02),Vector3(-0.28,1.08,-0.125),INK)
	lit(root,Vector3(0.2,0.05,0.01),Vector3(-0.32,1.33,0.135),MINT)
	box(root,Vector3(0.04,0.04,0.015),Vector3(-0.12,1.33,0.135),Color("e8684a"))
	for x in [-0.36,-0.2]:box(root,Vector3(0.04,0.06,0.06),Vector3(x,1.2,0.04),Color("8e9ab5"),0.3)
	cup(root,Vector3(-0.36,0.93,0.04),PAPER)
	# Azúcar, vasos apilados y una taza olvidada.
	box(root,Vector3(0.26,0.2,0.2),Vector3(0.32,0.98,-0.12),PUTTY)
	box(root,Vector3(0.28,0.03,0.22),Vector3(0.32,1.09,-0.12),OAK_DARK)
	for i in 4:box(root,Vector3(0.085-0.004*(i%2),0.05,0.085-0.004*(i%2)),Vector3(0.08,0.905+i*0.05,-0.15),PAPER)
	cup(root,Vector3(0.45,0.88,0.15),Color("e8684a"))

# Dígito de siete segmentos hecho con barras.
static func digit(root:Node3D,at:Vector3,number:int,color:Color) -> void:
	var on:String=["abcdef","bc","abged","abgcd","fgbc","afgcd","afgedc","abc","abcdefg","abcdfg"][number]
	var bars:={"a":[0,0.11,true],"g":[0,0,true],"d":[0,-0.11,true],"b":[0.05,0.055,false],"c":[0.05,-0.055,false],"f":[-0.05,0.055,false],"e":[-0.05,-0.055,false]}
	for name in on:
		var b:Array=bars[name]
		lit(root,Vector3(0.1,0.025,0.012) if b[2] else Vector3(0.025,0.1,0.012),at+Vector3(b[0],b[1],0),color)

static func kiosk(root:Node3D) -> void:
	box(root,Vector3(0.6,0.07,0.52),Vector3(0,0.035,0),GREEN)
	box(root,Vector3(0.52,0.02,0.44),Vector3(0,0.08,0),GREEN_DARK)
	box(root,Vector3(0.32,0.72,0.26),Vector3(0,0.45,0),PUTTY)
	box(root,Vector3(0.24,0.5,0.01),Vector3(0,0.42,0.133),CREAM)
	box(root,Vector3(0.52,0.5,0.34),Vector3(0,1.05,0),GREEN)
	box(root,Vector3(0.54,0.04,0.36),Vector3(0,1.31,0),Color("35a67f"))
	box(root,Vector3(0.43,0.34,0.02),Vector3(0,1.08,0.17),INK,0.4)
	digit(root,Vector3(-0.09,1.09,0.184),2,MINT)
	digit(root,Vector3(0.09,1.09,0.184),7,MINT)
	# Ranura con el papelito del turno.
	box(root,Vector3(0.24,0.03,0.05),Vector3(0,0.85,0.17),INK)
	var slip:=box(root,Vector3(0.14,0.008,0.14),Vector3(0,0.835,0.24),PAPER)
	slip.rotation.x=0.35
	# Por detrás, rejilla y cable.
	for i in 4:box(root,Vector3(0.3,0.015,0.01),Vector3(0,0.95+i*0.06,-0.173),GREEN_DARK)
	box(root,Vector3(0.03,0.8,0.03),Vector3(0.08,0.45,-0.14),INK)

static func copier(root:Node3D) -> void:
	for x in [-0.36,0.36]:
		for z in [-0.26,0.26]:box(root,Vector3(0.08,0.06,0.08),Vector3(x,0.03,z),INK)
	box(root,Vector3(0.9,0.56,0.68),Vector3(0,0.34,0),PUTTY)
	for i in 2:
		box(root,Vector3(0.8,0.2,0.02),Vector3(0,0.2+i*0.24,0.345),Color("c9bfa3"))
		box(root,Vector3(0.3,0.03,0.025),Vector3(0,0.26+i*0.24,0.352),INK)
	# Hueco de salida con copias recién hechas.
	box(root,Vector3(0.9,0.18,0.5),Vector3(0,0.71,-0.09),PUTTY)
	box(root,Vector3(0.66,0.14,0.02),Vector3(-0.08,0.72,0.165),INK)
	for i in 3:box(root,Vector3(0.36,0.008,0.3),Vector3(-0.1+i*0.01,0.63+i*0.009,0.2),PAPER).rotation.y=0.04*i
	box(root,Vector3(0.94,0.1,0.72),Vector3(0,0.85,0),GREEN)
	box(root,Vector3(0.3,0.03,0.14),Vector3(0.28,0.905,0.28),INK)
	lit(root,Vector3(0.12,0.01,0.08),Vector3(0.22,0.924,0.28),MINT)
	for i in 3:box(root,Vector3(0.025,0.01,0.025),Vector3(0.33+i*0.035,0.924,0.28),[Color("57cfa3"),CREAM,Color("e8684a")][i])
	# Tapa con alimentador de hojas.
	box(root,Vector3(0.84,0.1,0.5),Vector3(-0.02,0.95,-0.08),CREAM)
	box(root,Vector3(0.3,0.08,0.44),Vector3(-0.26,1.03,-0.08),PUTTY)
	var feed:=box(root,Vector3(0.38,0.015,0.34),Vector3(0.06,1.06,-0.08),PAPER)
	feed.rotation.z=0.18

static func carton(root:Node3D,size:Vector3,at:Vector3,turn:float) -> void:
	var group:=Node3D.new()
	group.position=at
	group.rotation.y=turn
	root.add_child(group)
	box(group,size,Vector3(0,size.y/2,0),Color("b98a5c"))
	box(group,Vector3(size.x+0.01,0.01,size.z+0.01),Vector3(0,size.y,0),Color("d3a273"))
	box(group,Vector3(size.x+0.016,0.012,0.08),Vector3(0,size.y+0.004,0),Color("f2cf85"))
	for x in [-1,1]:box(group,Vector3(0.008,0.12,0.08),Vector3(x*(size.x/2+0.003),size.y-0.06,0),Color("f2cf85"))
	box(group,Vector3(0.16,0.11,0.006),Vector3(size.x*0.2,size.y*0.55,size.z/2+0.003),PAPER)
	box(group,Vector3(0.1,0.015,0.008),Vector3(size.x*0.2,size.y*0.57,size.z/2+0.004),INK)

static func boxes(root:Node3D) -> void:
	carton(root,Vector3(0.54,0.42,0.6),Vector3(-0.26,0,-0.02),0.03)
	carton(root,Vector3(0.44,0.36,0.5),Vector3(0.29,0,0.04),-0.06)
	carton(root,Vector3(0.48,0.34,0.5),Vector3(-0.25,0.43,-0.03),-0.1)
	carton(root,Vector3(0.28,0.2,0.3),Vector3(0.28,0.37,0),0.3)

static func chair(root:Node3D,at:Vector3,turn:float) -> void:
	var group:=Node3D.new()
	group.position=at
	group.rotation.y=turn
	root.add_child(group)
	legs(group,0.42,0.42,0.42,INK)
	box(group,Vector3(0.42,0.06,0.42),Vector3(0,0.45,0),Color("35a67f"))
	for x in [-0.17,0.17]:box(group,Vector3(0.04,0.42,0.04),Vector3(x,0.68,-0.19),INK)
	box(group,Vector3(0.42,0.24,0.05),Vector3(0,0.8,-0.19),Color("35a67f"))

static func meeting(root:Node3D) -> void:
	legs(root,1.5,0.86,0.66,INK)
	box(root,Vector3(1.5,0.07,0.86),Vector3(0,0.7,0),Color("dcb488"))
	box(root,Vector3(1.4,0.05,0.76),Vector3(0,0.65,0),Color("a8825d"))
	chair(root,Vector3(-0.3,0,-0.5),0.0)
	chair(root,Vector3(0.34,0,0.5),PI+0.12)
	for side in [-1,1]:
		var sheet:=Vector3(side*0.34,0.742,side*0.16)
		box(root,Vector3(0.24,0.01,0.32),sheet,PAPER).rotation.y=side*0.12
		for i in 4:box(root,Vector3(0.15,0.004,0.012),sheet+Vector3(0,0.006,-0.08+i*0.045),Color("8e9ab5")).rotation.y=side*0.12
		box(root,Vector3(0.14,0.012,0.012),sheet+Vector3(side*0.17,0,0),INK).rotation.y=1.2
	cup(root,Vector3(0,0.735,-0.05),Color("35a67f"))
	cup(root,Vector3(-0.58,0.735,0.2),PAPER)

static func executive(root:Node3D) -> void:
	var wood:=Color("b06f4a")
	var dark:=Color("7e4b33")
	box(root,Vector3(1.6,0.08,0.86),Vector3(0,0.7,0),Color("c47f57"))
	box(root,Vector3(1.6,0.03,0.03),Vector3(0,0.65,0.41),dark)
	for x in [-0.54,0.54]:
		box(root,Vector3(0.42,0.6,0.72),Vector3(x,0.36,0),wood)
		box(root,Vector3(0.44,0.06,0.74),Vector3(x,0.03,0),INK)
		for i in 3:
			box(root,Vector3(0.36,0.16,0.02),Vector3(x,0.16+i*0.19,0.365),dark)
			box(root,Vector3(0.1,0.02,0.025),Vector3(x,0.18+i*0.19,0.38),Color("ffcb71"),0.3)
	box(root,Vector3(0.68,0.45,0.04),Vector3(0,0.43,-0.3),dark)
	box(root,Vector3(0.62,0.008,0.34),Vector3(-0.05,0.744,0.2),Color("2f4a45"))
	monitor(root,Vector3(0,0.74,-0.2),0.08)
	keyboard(root,Vector3(-0.08,0.765,0.2))
	box(root,Vector3(0.08,0.03,0.11),Vector3(0.24,0.765,0.2),CREAM)
	cup(root,Vector3(0.6,0.74,0.1),Color("d9574f"))
	# Lámpara de escritorio y portarretratos.
	box(root,Vector3(0.14,0.02,0.14),Vector3(-0.64,0.75,-0.22),INK)
	box(root,Vector3(0.025,0.34,0.025),Vector3(-0.64,0.92,-0.22),Color("ffcb71"),0.3)
	box(root,Vector3(0.24,0.1,0.14),Vector3(-0.58,1.12,-0.22),GREEN)
	lit(root,Vector3(0.18,0.01,0.1),Vector3(-0.58,1.066,-0.22),Color("ffe9b8"))
	var photo:=box(root,Vector3(0.17,0.14,0.015),Vector3(0.58,0.81,-0.24),Color("ffcb71"))
	photo.rotation=Vector3(-0.2,-0.3,0)

# Panel de una casilla. Los de «der» corren a lo largo de Z.
static func wall(root:Node3D,turned:bool,window:bool) -> void:
	if turned:root.rotation.y=PI/2
	box(root,Vector3(1.0,0.3,0.14),Vector3(0,0.15,0),Color("434a68"))
	box(root,Vector3(1.0,0.07,0.16),Vector3(0,1.42,0),Color("dfe5f0"))
	box(root,Vector3(0.05,1.1,0.1),Vector3(-0.475,0.85,0),Color("dfe5f0") if window else Color("8e9ab5"))
	var pane:=box(root,Vector3(0.95,1.09,0.05),Vector3(0.025,0.845,0),Color(0.45,0.78,0.9,0.42) if window else Color(0.68,0.74,0.86,0.34),0.15)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if window:box(root,Vector3(0.95,0.05,0.08),Vector3(0.025,0.85,0),Color("e9dcc0"))

static func glass(root:Node3D,size:Vector2,at:Vector3,band:=false) -> void:
	var key:="vidrio%s"%band
	if not _paints.has(key):
		var coat:=ShaderMaterial.new()
		coat.shader=GLASS
		coat.set_shader_parameter("band",band)
		_paints[key]=coat
	var pane:=MeshInstance3D.new()
	pane.mesh=QuadMesh.new()
	pane.mesh.size=size
	pane.material_override=_paints[key]
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.position=at
	root.add_child(pane)

# Panel de piso a techo para la primera persona.
static func panel(root:Node3D,turned:bool,kind:String,tall:float) -> void:
	if turned:root.rotation.y=PI/2
	if kind=="poste":
		box(root,Vector3(0.17,tall,0.17),Vector3(0,tall/2,0),FRAME)
		return
	if kind=="jamba":
		box(root,Vector3(0.07,2.24,0.19),Vector3(0,1.12,0),FRAME)
		return
	# Viga sobre puertas, vidrios y ventanas.
	if kind!="muro":box(root,Vector3(1.0,tall-2.2,0.14),Vector3(0,(tall+2.2)/2,0),WALL)
	if kind=="dintel":
		box(root,Vector3(1.0,0.05,0.17),Vector3(0,2.2,0),FRAME)
		return
	if kind=="muro":
		box(root,Vector3(1.0,tall,0.14),Vector3(0,tall/2,0),WALL)
		box(root,Vector3(1.0,0.12,0.17),Vector3(0,0.06,0),FRAME)
		box(root,Vector3(1.0,0.04,0.16),Vector3(0,1.0,0),Color("93a9c4"))
		return
	if kind in ["cristal","puerta"]:
		# Sala cerrada: se ve todo lo de adentro, pero es un vidrio de piso a viga.
		box(root,Vector3(1.0,0.07,0.16),Vector3(0,2.2,0),FRAME)
		box(root,Vector3(1.0,0.14,0.14),Vector3(0,0.07,0),FRAME)
		box(root,Vector3(0.045,2.1,0.1),Vector3(-0.478,1.15,0),FRAME)
		glass(root,Vector2(1.0,2.05),Vector3(0,1.16,0),true)
		if kind=="puerta":
			box(root,Vector3(0.045,2.1,0.1),Vector3(0.478,1.15,0),FRAME)
			for z in [-1,1]:
				box(root,Vector3(0.035,0.6,0.035),Vector3(0.36,1.0,z*0.085),STEEL)
				for y in [0.76,1.24]:box(root,Vector3(0.03,0.03,0.08),Vector3(0.36,y,z*0.045),STEEL)
		return
	# Ventana interior o fachada: zócalo, alféizar y vidrio.
	box(root,Vector3(1.0,0.8,0.14),Vector3(0,0.4,0),WALL)
	box(root,Vector3(1.0,0.12,0.17),Vector3(0,0.06,0),FRAME)
	box(root,Vector3(1.0,0.05,0.2),Vector3(0,0.82,0),CREAM)
	box(root,Vector3(1.0,0.05,0.1),Vector3(0,2.18,0),STEEL)
	box(root,Vector3(0.05,1.4,0.1),Vector3(-0.475,1.5,0),STEEL)
	glass(root,Vector2(1.0,1.36),Vector3(0,1.5,0))

# Letras con volumen, centradas en at y mirando a +Z. Devuelve la pieza para medirla.
static var LETTER:=_letter()

static func _letter() -> FontVariation:
	var font:=FontVariation.new()
	font.base_font=ThemeDB.fallback_font
	font.spacing_glyph=3
	return font

static func letters(root:Node3D,text:String,tall:float,at:Vector3,color:Color,glow:=0.0) -> MeshInstance3D:
	var mesh:=TextMesh.new()
	mesh.text=text
	mesh.font_size=48
	# 48 puntos dan mayúsculas de unas 34 unidades.
	mesh.pixel_size=tall/34.0
	mesh.depth=0.014
	mesh.font=LETTER
	mesh.curve_step=1.5
	var key:="letra%s%s"%[color.to_html(),glow]
	if not _paints.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=color
		m.roughness=0.45
		if glow>0.0:
			m.emission_enabled=true
			m.emission=color
			m.emission_energy_multiplier=glow
		_paints[key]=m
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=_paints[key]
	node.position=at
	root.add_child(node)
	return node

# Cartel de sala sobre la entrada: placa con marco, letras en relieve y una luz arriba que lo baña.
static func plate(text:String,accent:Color) -> Node3D:
	var root:=Node3D.new()
	var word:=letters(root,text,0.125,Vector3(0.05,0,0.05),PAPER,0.25)
	var wide:=maxf(0.9,word.mesh.get_aabb().size.x+0.34)
	var board:=Node3D.new()
	root.add_child(board)
	box(board,Vector3(wide,0.33,0.035),Vector3(0,0,0.02),Color("1f2a44"))
	for y in [-1,1]:box(board,Vector3(wide+0.03,0.022,0.055),Vector3(0,y*0.165,0.022),STEEL)
	for x in [-1,1]:box(board,Vector3(0.022,0.33,0.055),Vector3(x*(wide/2+0.004),0,0.022),STEEL)
	box(board,Vector3(0.06,0.24,0.02),Vector3(-wide/2+0.08,0,0.042),accent)
	for x in [-1,1]:box(board,Vector3(0.03,0.03,0.16),Vector3(x*wide*0.32,0.2,0.07),FRAME)
	box(board,Vector3(wide*0.8,0.035,0.05),Vector3(0,0.205,0.15),FRAME)
	lit(board,Vector3(wide*0.76,0.01,0.03),Vector3(0,0.184,0.15),Color("ffe3b0"))
	bake(board,true)
	return root

# Aviso colgado en el vidrio de una sala cerrada: candado, nombre y día en que abre.
static func notice(text:String,when:String) -> Node3D:
	var root:=Node3D.new()
	var name_word:=letters(root,text,0.1,Vector3(0.13,0.075,0.032),PAPER,0.2)
	var day_word:=letters(root,when,0.07,Vector3(0.13,-0.085,0.032),Color("ffc35c"),0.35)
	var wide:=maxf(name_word.mesh.get_aabb().size.x,day_word.mesh.get_aabb().size.x)+0.5
	var board:=Node3D.new()
	root.add_child(board)
	box(board,Vector3(wide,0.4,0.03),Vector3(0,0,0.01),Color("1f2a44"))
	box(board,Vector3(wide,0.025,0.045),Vector3(0,0.2,0.012),Color("ffb347"))
	box(board,Vector3(wide,0.025,0.045),Vector3(0,-0.2,0.012),Color("ffb347"))
	for x in [-1,1]:
		for y in [-1,1]:box(board,Vector3(0.025,0.025,0.02),Vector3(x*(wide/2-0.035),y*0.155,0.03),STEEL)
	# Candado en relieve.
	var lock:=Vector3(-wide/2+0.15,-0.03,0.04)
	box(board,Vector3(0.14,0.115,0.04),lock,Color("ffb347"))
	for x in [-1,1]:box(board,Vector3(0.022,0.08,0.024),lock+Vector3(x*0.042,0.09,0),STEEL)
	box(board,Vector3(0.106,0.022,0.024),lock+Vector3(0,0.135,0),STEEL)
	box(board,Vector3(0.022,0.045,0.01),lock+Vector3(0,-0.005,0.022),INK)
	bake(board,true)
	return root

# Plafón de techo: marco y difusor que alumbra, o apagado.
static func lamp(root:Node3D,on:bool) -> void:
	box(root,Vector3(1.5,0.05,0.46),Vector3(0,-0.02,0),Color("dfe5f0"))
	for z in [-0.11,0.11]:
		if on:
			var tube:=box(root,Vector3(1.36,0.02,0.15),Vector3(0,-0.045,z),Color.WHITE)
			if not _paints.has("tubo"):
				var m:=StandardMaterial3D.new()
				m.albedo_color=Color("8a8378")
				m.emission_enabled=true
				m.emission=Color("ffe9c6")
				m.emission_energy_multiplier=1.1
				_paints["tubo"]=m
			tube.material_override=_paints["tubo"]
		else:box(root,Vector3(1.36,0.02,0.15),Vector3(0,-0.045,z),Color("a9b0be"))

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
