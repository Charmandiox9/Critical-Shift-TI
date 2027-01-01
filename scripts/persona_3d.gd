extends Node3D
# Persona articulada hecha con código. Mira hacia +Z y mide 1 de alto; el mundo la escala.
# Las medidas están en píxeles de su dibujo: 39 de alto. LOOKS sigue el orden de plano.gd PEOPLE.
const P=preload("res://scripts/preferencias.gd")
const Props=preload("res://scripts/muebles_3d.gd")
const U=1.0/39.0
const INK=Color("23243c")
const PAPER=Color("fdf3dc")
const LOOKS=[
	{"pelo":"34304b","piel":"ffbd8c","ropa":"268ea3","rasgos":["audifonos", "mochila"]},
	{"pelo":"442741","piel":"bf7555","ropa":"ea645b","rasgos":["mono", "largo"]},
	{"pelo":"654036","piel":"eca777","ropa":"6b78cd","rasgos":["lentes"]},
	{"pelo":"cb5062","piel":"ffd2aa","ropa":"e3a342","rasgos":["mono"]},
	{"pelo":"29253b","piel":"995a47","ropa":"548968","rasgos":["barba", "cuello"]},
	{"pelo":"713949","piel":"e99566","ropa":"555275","rasgos":["largo", "pinche"]},
	{"pelo":"453366","piel":"bd7257","ropa":"8052ac","rasgos":["mono", "largo", "lentes"]},
	{"pelo":"b26937","piel":"ffbf89","ropa":"4975a0","rasgos":["cintillo"]},
	{"pelo":"524062","piel":"f2b987","ropa":"bb4e73","rasgos":["largo", "lentes"]},
]
var speed_scale:=1.0
var action:="reposo"
# Hacia dónde gira el cuerpo, en radianes.
var heading:=0.0
var head:=Node3D.new()
var _body:=Node3D.new()
var _legs:Array[Node3D]=[]
var _arms:Array[Node3D]=[]
var _eyes:Array[Node3D]=[]
var _step:=0.0
var _age:=randf()*10.0

func setup(id:int) -> void:
	var look:Dictionary=LOOKS[id]
	var skin:=Color(look.piel)
	var cloth:=Color(look.ropa)
	add_child(_body)
	for side in [-1,1]:
		var leg:=_joint(self,Vector3(side*3.0,8.5,0))
		_box(leg,Vector3(5,7,5),Vector3(0,-3.2,0),Color("434766"))
		_box(leg,Vector3(5.3,2.6,7.4),Vector3(0,-7.2,0.9),INK)
		_box(leg,Vector3(5.4,0.8,7.5),Vector3(0,-6.0,0.9),Color("93a1bd"))
		_legs.append(leg)
		var arm:=_joint(_body,Vector3(side*8.1,19.6,0))
		_box(arm,Vector3(4,7.4,4.8),Vector3(0,-3.2,0),cloth)
		_box(arm,Vector3(4.2,0.8,5),Vector3(0,-6.7,0),cloth.darkened(0.25))
		_box(arm,Vector3(3.5,3.2,4.2),Vector3(0,-8.6,0),skin)
		_arms.append(arm)
	_box(_body,Vector3(12,12,7.4),Vector3(0,14.4,0),cloth)
	_box(_body,Vector3(12.3,1.8,7.7),Vector3(0,9.2,0),cloth.darkened(0.25))
	_box(_body,Vector3(7,1.6,6.4),Vector3(0,20.8,0),skin.darkened(0.15))
	# Cuello de la camisa y credencial con su cordón.
	for side in [-1,1]:
		_box(_body,Vector3(2.6,1.1,0.6),Vector3(side*2.2,19.9,3.7),PAPER).rotation.z=side*0.3
		_box(_body,Vector3(0.5,5.4,0.3),Vector3(side*1.1,17.0,3.8),INK).rotation.z=side*0.25
	_box(_body,Vector3(3.8,4.2,0.5),Vector3(0,12.9,3.9),PAPER)
	_box(_body,Vector3(2,1,0.3),Vector3(0,13.2,4.1),Color("ee5f5b"))
	if "cuello" in look.rasgos:_box(_body,Vector3(10,1.2,7.8),Vector3(0,20.0,0),PAPER)
	if "mochila" in look.rasgos:
		_box(_body,Vector3(10.5,10.5,4),Vector3(0,14.6,-5.4),Color("434766"))
		_box(_body,Vector3(10.7,1.8,4.2),Vector3(0,13.2,-5.4),Color("ffb347"))
		_box(_body,Vector3(7,3.4,1),Vector3(0,16.9,-7.6),INK)
		for side in [-1,1]:_box(_body,Vector3(1.5,10,0.5),Vector3(side*4.6,15.6,3.7),INK)
	_body.add_child(head)
	head.position=Vector3(0,21.6,0)*U
	_face(skin,Color(look.pelo),look.rasgos)
	# El pelo lleva hebras hacia abajo: usa la veta vertical de superficie.gdshaderinc.
	for node in head.find_children("*","MeshInstance3D",false,false):
		var color:Color=node.material_override.albedo_color
		if color in [Color(look.pelo),Color(look.pelo).darkened(0.25),Color(look.pelo).lightened(0.16)]:node.set_meta("kind",0.25)
	for part in _legs+_arms+[_body,head]:Props.bake(part,false,true)

func _face(skin:Color,hair:Color,traits:Array) -> void:
	var dark:=hair.darkened(0.25)
	_box(head,Vector3(17,11.6,14),Vector3(0,5.8,0),skin)
	for side in [-1,1]:
		_box(head,Vector3(1.6,3.2,2.6),Vector3(side*9,5,1.4),skin.darkened(0.08))
		var eye:=_joint(head,Vector3(side*4,5.6,7.1))
		_box(eye,Vector3(1.9,3.1,0.4),Vector3.ZERO,INK)
		_eyes.append(eye)
	_box(head,Vector3(3,0.8,0.4),Vector3(0.5,1.9,7.05),skin.darkened(0.35))
	# Casco de pelo en escalones y flequillo peinado a un lado.
	_box(head,Vector3(19.4,5,17),Vector3(0,12.4,-0.4),hair)
	_box(head,Vector3(16,2.4,13.6),Vector3(0,15.9,-0.6),hair)
	_box(head,Vector3(10.5,1.2,9),Vector3(0,17.6,-0.8),hair)
	_box(head,Vector3(19.4,12,5.4),Vector3(0,6.6,-6.2),hair)
	_box(head,Vector3(15,1.6,4),Vector3(0,0.2,-5.8),dark)
	for side in [-1,1]:_box(head,Vector3(2,8,8.4),Vector3(side*8.8,8,-2.2),hair)
	_box(head,Vector3(9.4,2.6,1.6),Vector3(-4.4,9.0,7.3),hair)
	_box(head,Vector3(3.2,2.6,1.5),Vector3(-7.6,6.8,7.2),hair)
	_box(head,Vector3(5,0.5,7),Vector3(-3,17.0,1.2),hair.lightened(0.16))
	if "mono" in traits:
		_box(head,Vector3(9.5,6,8.5),Vector3(0,20.4,-3.4),hair)
		_box(head,Vector3(6.5,1.4,5.6),Vector3(0,24,-3.4),hair)
		_box(head,Vector3(7.6,1.2,6.8),Vector3(0,18.0,-3.2),dark)
	if "largo" in traits:
		_box(head,Vector3(17.6,11,3.6),Vector3(0,-3.6,-7.0),hair)
		_box(head,Vector3(13.5,2,3.4),Vector3(0,-9.6,-7.0),dark)
		for side in [-1,1]:_box(head,Vector3(2.4,10,4),Vector3(side*8.9,0,-3.8),hair)
	if "barba" in traits:
		_box(head,Vector3(17.5,3.6,14.5),Vector3(0,1.4,0.1),hair)
		for side in [-1,1]:_box(head,Vector3(1.6,5,5),Vector3(side*8.3,4,3.6),hair)
		_box(head,Vector3(3.4,0.9,0.5),Vector3(0,2.0,7.3),skin.darkened(0.2))
	if "cintillo" in traits:_box(head,Vector3(20,2.6,18.2),Vector3(0,11.2,-0.2),Color("ee5f5b"))
	if "pinche" in traits:_box(head,Vector3(0.6,1.2,4),Vector3(-9.9,13,2.6),PAPER)
	if "lentes" in traits:
		for side in [-1,1]:
			for v in [-1,1]:
				_box(head,Vector3(6,0.9,0.7),Vector3(side*4,5.6+v*2.6,7.6),INK)
				_box(head,Vector3(0.9,5.2,0.7),Vector3(side*4+v*2.6,5.6,7.6),INK)
			_box(head,Vector3(0.6,0.9,7),Vector3(side*8.8,6.4,4.2),INK)
		_box(head,Vector3(2.4,0.9,0.7),Vector3(0,6.2,7.6),INK)
	if "audifonos" in traits:
		for side in [-1,1]:_box(head,Vector3(1.4,13,3),Vector3(side*10.2,11.6,-0.6),INK)
		_box(head,Vector3(21.8,1.4,3),Vector3(0,18.6,-0.6),INK)
		for side in [-1,1]:
			_box(head,Vector3(2,6,6),Vector3(side*10.4,5.4,-0.2),INK)
			Props.lit(head,Vector3(0.6,3.4,3.4)*U,Vector3(side*11.6,5.4,-0.2)*U,Color("56e0c0"))
		_box(head,Vector3(0.8,0.8,8),Vector3(-9.8,2.4,4.4),INK)
		_box(head,Vector3(3.4,1.2,1.2),Vector3(-8.6,2.2,8.4),INK)

func _joint(parent:Node3D,at:Vector3) -> Node3D:
	var node:=Node3D.new()
	node.position=at*U
	parent.add_child(node)
	return node

func _box(parent:Node3D,size:Vector3,at:Vector3,color:Color) -> MeshInstance3D:
	return Props.box(parent,size*U,at*U,color)

func act(name:String) -> void:
	action=name

func turn_to(from:Vector3,to:Vector3) -> void:
	var gap:=to-from
	if Vector2(gap.x,gap.z).length()>0.1:heading=atan2(gap.x,gap.z)

func _process(delta:float) -> void:
	_age+=delta
	var soft:=1.0-exp(-14.0*delta)
	rotation.y=lerp_angle(rotation.y,heading,soft)
	var leg:=0.0
	var arms:=[0.0,0.0]
	var lift:=0.0
	match action:
		"caminar":
			_step+=delta*9.5*speed_scale
			leg=sin(_step)*0.75*minf(speed_scale,1.25)
			arms=[sin(_step)*0.7,-sin(_step)*0.7]
			lift=absf(cos(_step))*0.9
		"usar":arms=[-1.25+sin(_age*16)*0.14,-1.25-sin(_age*16)*0.14]
		"teclear":arms=[-1.15+sin(_age*19)*0.09,-1.15+sin(_age*23+1)*0.09]
		_:
			if P.values.motion:
				lift=sin(_age*2.2)*0.22
				arms=[sin(_age*2.2)*0.04,sin(_age*2.2)*0.04]
	for i in 2:
		_legs[i].rotation.x=lerpf(_legs[i].rotation.x,-leg if i==0 else leg,soft)
		_arms[i].rotation.x=lerpf(_arms[i].rotation.x,arms[i],soft)
		_arms[i].rotation.z=lerpf(_arms[i].rotation.z,0.0 if action in ["usar","teclear"] else (i*2-1)*0.06,soft)
	_body.position.y=lerpf(_body.position.y,lift*U,soft)
	# Parpadeo breve cada tantos segundos.
	var open:=0.12 if fmod(_age,3.7)<0.12 else 1.0
	for eye in _eyes:eye.scale.y=open
