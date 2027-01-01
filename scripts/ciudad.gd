extends Node3D
# La ciudad que se ve por las ventanas: calles, edificios, árboles y autos. No choca con nada ni da sombra.
# El suelo está en y=0 y el edificio de la empresa queda en el centro; mundo_fp.gd la baja según el piso.
const P=preload("res://scripts/preferencias.gd")
const Props=preload("res://scripts/muebles_3d.gd")
const TOWER=preload("res://assets/oficina/edificio.gdshader")
const STREET=preload("res://assets/oficina/calle.gdshader")
# Manzana más calle, en metros, y cuántas manzanas hacia cada lado.
const BLOCK=46.0
const ROAD=12.0
const REACH=6
const TONES=["c9b9a6","a8b4c4","d9cfc0","8f9db3","b98f78","9fb0a8","cfc4d4","7f8aa3","d4b48c","94a7c9"]
const PAINTS=["d2554c","f2c14b","e9edf4","3f6fa3","57a07c","2f3448","c9d2e0"]
# Cada capa se dibuja aparte del espejo del piso.
const LAYER=16
var _tower_coat:=ShaderMaterial.new()
var _street_coat:=ShaderMaterial.new()
var _cars:Array=[]

func setup(company:int) -> void:
	for old in get_children():
		remove_child(old)
		old.queue_free()
	_cars.clear()
	var dice:=RandomNumberGenerator.new()
	dice.seed=77+company
	_tower_coat.shader=TOWER
	_street_coat.shader=STREET
	_street_coat.set_shader_parameter("step_size",BLOCK)
	_street_coat.set_shader_parameter("road",ROAD)
	var ground:=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2.ONE*900
	ground.material_override=_street_coat
	_add(ground)
	var towers:=[]
	var trees:=[]
	for x in range(-REACH,REACH+1):
		for z in range(-REACH,REACH+1):
			var middle:=Vector2(x,z)*BLOCK
			var far:=maxi(absi(x),absi(z))
			if far==0:
				# Plazoleta alrededor de la empresa.
				for k in 20:
					var side:=k%4
					var along:=-13.0+int(k/4)*6.5
					trees.append([[Vector2(along,-15.3),Vector2(15.3,along),Vector2(along,15.3),Vector2(-15.3,along)][side],dice.randf_range(0.65,0.9)])
				continue
			if far<=2:
				for k in 8:
					var side:=k%4
					var along:=-9.0+int(k/4)*18.0
					trees.append([middle+[Vector2(along,-15.6),Vector2(15.6,along),Vector2(along,15.6),Vector2(-15.6,along)][side],dice.randf_range(0.8,1.3)])
			if far<4 and dice.randf()<0.1:
				# Un parque en lugar de edificios.
				for k in 14:trees.append([middle+Vector2(dice.randf_range(-13,13),dice.randf_range(-13,13)),dice.randf_range(1.0,1.9)])
				continue
			for part in dice.randi_range(1,4) if far<5 else 1:
				var wide:=Vector2(dice.randf_range(10,15),dice.randf_range(10,15)) if far<5 else Vector2(26,26)
				var at:Vector2=middle+([Vector2(-7.5,-7.5),Vector2(7.5,7.5),Vector2(7.5,-7.5),Vector2(-7.5,7.5)][part] if far<5 else Vector2.ZERO)
				# Cerca son bajos para dejar ver el cielo; las torres altas quedan al fondo.
				var tall:=dice.randf_range(7,17) if far==1 else dice.randf_range(12,38) if far==2 else dice.randf_range(20,80)
				towers.append([at,wide,roundf(tall/3.2)*3.2+1.2])
	_add(_many(towers.size(),_box(),_tower_coat,func(many:MultiMesh,i:int):
		var t:Array=towers[i]
		many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(t[1].x,t[2],t[1].y)),Vector3(t[0].x,t[2]/2,t[0].y)))
		many.set_instance_color(i,Color(TONES[dice.randi()%TONES.size()]))
		many.set_instance_custom_data(i,Color(t[1].x/64.0,t[2]/128.0,t[1].y/64.0,dice.randf()))))
	# Remates de azotea.
	var roofs:=towers.filter(func(t):return t[2]>9)
	_add(_many(roofs.size(),_box(),Props.paint(Color("8b93a6")),func(many:MultiMesh,i:int):
		var t:Array=roofs[i]
		many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(t[1].x*0.35,2.2,t[1].y*0.3)),Vector3(t[0].x+t[1].x*0.15,t[2]+1.1,t[0].y)))))
	_add(_many(trees.size(),_tube(0.16,0.12,2.0),Props.paint(Color("7a5a44")),func(many:MultiMesh,i:int):
		many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*trees[i][1]),Vector3(trees[i][0].x,trees[i][1],trees[i][0].y)))))
	var crown:=SphereMesh.new()
	crown.radial_segments=10
	crown.rings=6
	crown.radius=1.25
	crown.height=2.7
	for k in 2:
		_add(_many(trees.size(),crown,Props.paint([Color("4c9a62"),Color("6bb673")][k]),func(many:MultiMesh,i:int):
			var size:float=trees[i][1]*(1.0-k*0.3)
			many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),Vector3(trees[i][0].x+k*0.6,trees[i][1]*(2.9+k*0.9),trees[i][0].y+k*0.3)))))
	for i in 26:
		var car:=Props.once("auto %d"%(i%PAINTS.size()),_car.bind(Color(PAINTS[i%PAINTS.size()])))
		_add(car)
		for mesh in car.get_children():_quiet(mesh)
		# Cada auto va por una calle; los dos sentidos usan pistas distintas.
		var way:=1 if i%2 else -1
		_cars.append({"node":car,"across":(dice.randi_range(-2,1)+0.5)*BLOCK+way*2.6,"along":dice.randf_range(-130,130),"way":way,"turned":i%4<2,"pace":dice.randf_range(6,11)})
	_drive(0.0)

func _add(node:Node3D) -> void:
	add_child(node)
	if node is GeometryInstance3D:_quiet(node)

func _quiet(node:GeometryInstance3D) -> void:
	node.layers=LAYER
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _box() -> BoxMesh:
	return BoxMesh.new()

func _tube(low:float,high:float,tall:float) -> CylinderMesh:
	var mesh:=CylinderMesh.new()
	mesh.bottom_radius=low
	mesh.top_radius=high
	mesh.height=tall
	mesh.radial_segments=6
	mesh.rings=1
	return mesh

func _many(count:int,mesh:Mesh,coat:Material,place:Callable) -> MultiMeshInstance3D:
	var many:=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.use_colors=true
	many.use_custom_data=true
	many.mesh=mesh
	many.instance_count=count
	for i in count:place.call(many,i)
	var node:=MultiMeshInstance3D.new()
	node.multimesh=many
	node.material_override=coat
	return node

static func _car(root:Node3D,color:Color) -> void:
	Props.round_box(root,Vector3(1.75,0.75,4.1),Vector3(0,0.62,0),color,5.0)
	Props.round_box(root,Vector3(1.55,0.7,2.2),Vector3(0,1.15,-0.15),Color("2b3247"),3.6)
	Props.round_box(root,Vector3(1.45,0.1,1.7),Vector3(0,1.47,-0.15),color,5.0)
	for x in [-0.78,0.78]:
		for z in [-1.25,1.25]:
			var wheel:=Props.tube(root,0.33,0.33,0.24,Vector3(x,0.33,z),Color("23243c"))
			wheel.rotation.z=PI/2
		Props.lit(root,Vector3(0.3,0.14,0.05),Vector3(x*0.75,0.68,2.02),Color("fff0c8"))
		Props.lit(root,Vector3(0.3,0.12,0.05),Vector3(x*0.75,0.72,-2.03),Color("ff4b3e"))

func _process(delta:float) -> void:
	if P.values.motion and is_visible_in_tree():_drive(delta)

func _drive(delta:float) -> void:
	for car in _cars:
		car.along=wrapf(car.along+car.way*car.pace*delta,-140.0,140.0)
		var node:Node3D=car.node
		node.position=Vector3(car.along,0,car.across) if car.turned else Vector3(car.across,0,-car.along)
		node.rotation.y=(PI/2 if car.way>0 else -PI/2) if car.turned else (PI if car.way>0 else 0.0)

# Qué tan oscuro está afuera, de 0 a 1, y el color del horizonte: con eso se encienden las ventanas y se pierde lo lejano.
func light(dusk:float,haze:Color) -> void:
	_tower_coat.set_shader_parameter("dusk",dusk)
	for coat in [_tower_coat,_street_coat]:coat.set_shader_parameter("haze",haze)
