extends Node3D
# Persona articulada hecha con código. Mira hacia +Z y mide 1 de alto; el mundo la escala.
# Las medidas están en píxeles de su dibujo: 39 de alto. LOOKS sigue el orden de plano.gd PEOPLE.
const P=preload("res://scripts/preferencias.gd")
const Props=preload("res://scripts/muebles_3d.gd")
const U=1.0/39.0
const INK=Color("23243c")
const PAPER=Color("fdf3dc")
const LOOKS=[
	{"pelo":"34304b","piel":"ffbd8c","ropa":"268ea3","tela":0.5,"rasgos":["audifonos", "mochila"]},
	{"pelo":"442741","piel":"bf7555","ropa":"ea645b","tela":0.625,"rasgos":["mono", "largo"]},
	{"pelo":"654036","piel":"eca777","ropa":"6b78cd","tela":0.75,"rasgos":["lentes"]},
	{"pelo":"cb5062","piel":"ffd2aa","ropa":"e3a342","tela":0.625,"rasgos":["mono"]},
	{"pelo":"29253b","piel":"995a47","ropa":"548968","tela":0.75,"rasgos":["barba", "cuello"]},
	{"pelo":"713949","piel":"e99566","ropa":"555275","tela":0.5,"rasgos":["largo", "pinche"]},
	{"pelo":"453366","piel":"bd7257","ropa":"8052ac","tela":0.625,"rasgos":["mono", "largo", "lentes"]},
	{"pelo":"b26937","piel":"ffbf89","ropa":"4975a0","tela":0.5,"rasgos":["cintillo"]},
	{"pelo":"524062","piel":"f2b987","ropa":"bb4e73","tela":0.75,"rasgos":["largo", "lentes"]},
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
var _knees:Array[Node3D]=[]
var _elbows:Array[Node3D]=[]
var _brows:Array[Node3D]=[]
var _held:Node3D
var seated:=false
# Hacia dónde mira la cabeza, como ángulo del mundo; NAN es al frente.
var gaze:=NAN
var _step:=0.0
var _age:=randf()*10.0

func setup(id:int) -> void:
	var look:Dictionary=LOOKS[id]
	var skin:=Color(look.piel)
	var cloth:=Color(look.ropa)
	add_child(_body)
	for side in [-1,1]:
		var leg:=_joint(self,Vector3(side*3.0,8.5,0))
		_wear(_box(leg,Vector3(5,5,5),Vector3(0,-1.9,0),Color("434766")),0.125)
		var knee:=_joint(leg,Vector3(0,-3.8,0))
		_wear(_box(knee,Vector3(4.7,3.4,4.8),Vector3(0,-1.1,0),Color("434766")),0.125)
		_box(knee,Vector3(5.0,0.7,5.1),Vector3(0,-2.1,0),Color("5a5f82"))
		_box(knee,Vector3(5.3,2.0,7.4),Vector3(0,-3.1,0.9),INK)
		_box(knee,Vector3(5.5,0.8,7.7),Vector3(0,-4.3,0.9),Color("dfe5f0"))
		for z in [2.2,3.6]:_box(knee,Vector3(2.6,0.3,0.4),Vector3(0,-2.0,z),PAPER)
		_legs.append(leg)
		_knees.append(knee)
		var arm:=_joint(_body,Vector3(side*8.1,19.6,0))
		_wear(_box(arm,Vector3(4,5.2,4.8),Vector3(0,-1.7,0),cloth),look.tela)
		var elbow:=_joint(arm,Vector3(0,-3.9,0))
		_wear(_box(elbow,Vector3(3.8,3.6,4.5),Vector3(0,-1.1,0),cloth),look.tela)
		_box(elbow,Vector3(4.2,0.8,4.9),Vector3(0,-2.9,0),cloth.darkened(0.25))
		# Mano con pulgar y dedos marcados.
		_box(elbow,Vector3(3.3,2.2,3.9),Vector3(0,-4.3,0),skin)
		for k in 4:_box(elbow,Vector3(2.9,1.3,0.85),Vector3(0,-5.8,-1.5+k),skin)
		_box(elbow,Vector3(1.1,1.9,1.2),Vector3(-side*1.5,-4.3,2.1),skin)
		_arms.append(arm)
		_elbows.append(elbow)
	_wear(_box(_body,Vector3(12,12,7.4),Vector3(0,14.4,0),cloth),look.tela)
	# Cinturón, costura y bolsillo.
	_box(_body,Vector3(12.2,0.9,7.6),Vector3(0,8.1,0),INK)
	_box(_body,Vector3(1.8,1.1,0.4),Vector3(0,8.1,3.9),Color("ffcb71"))
	_box(_body,Vector3(3.2,3,0.3),Vector3(3.6,16.4,3.75),cloth.darkened(0.14))
	_box(_body,Vector3(3.2,0.5,0.4),Vector3(3.6,17.9,3.8),cloth.darkened(0.3))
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
	for part in _legs+_knees+_arms+_elbows+[_body,head]:Props.bake(part,false,true)

func _face(skin:Color,hair:Color,traits:Array) -> void:
	var dark:=hair.darkened(0.25)
	_box(head,Vector3(17,11.6,14),Vector3(0,5.8,0),skin)
	for side in [-1,1]:
		_box(head,Vector3(1.6,3.2,2.6),Vector3(side*9,5,1.4),skin.darkened(0.08))
		var eye:=_joint(head,Vector3(side*4,5.6,7.1))
		_box(eye,Vector3(2.9,3.4,0.3),Vector3(side*0.15,0,-0.05),PAPER)
		_box(eye,Vector3(1.9,3.0,0.4),Vector3(-side*0.1,-0.1,0.05),INK)
		_box(eye,Vector3(0.7,0.9,0.3),Vector3(0.35,0.75,0.25),PAPER)
		_eyes.append(eye)
		var brow:=_joint(head,Vector3(side*4,8.1,7.15))
		_box(brow,Vector3(3.2,0.7,0.5),Vector3.ZERO,dark).rotation.z=-side*0.08
		_brows.append(brow)
		# Mejilla con rubor.
		_box(head,Vector3(2.3,1.1,0.2),Vector3(side*5.9,3.0,7.0),skin.lerp(Color("e0604f"),0.38))
	_box(head,Vector3(1.4,1.5,1.0),Vector3(0,4.1,7.2),skin.darkened(0.07))
	_box(head,Vector3(2.8,0.7,0.4),Vector3(0,1.7,7.05),Color("8a3b35"))
	for side in [-1,1]:_box(head,Vector3(0.8,0.7,0.4),Vector3(side*1.7,2.1,7.05),Color("8a3b35"))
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

func _wear(node:MeshInstance3D,kind:float) -> void:
	node.set_meta("kind",kind)

# Lo que lleva en la mano derecha; null la deja vacía.
func hold(thing:Node3D) -> void:
	if is_instance_valid(_held):_held.queue_free()
	_held=thing
	if thing==null:return
	# El mundo agranda a la persona: se compensa para que el objeto conserve su tamaño.
	thing.scale=Vector3.ONE/scale.x
	thing.position=Vector3(0,-5.4,2.6)*U
	thing.rotation=Vector3(1.2,0,0)
	_elbows[0].add_child(thing)
	var sample:VisualInstance3D=_elbows[0].get_child(0)
	for mesh in thing.find_children("*","MeshInstance3D",true,false):mesh.layers=sample.layers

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
	var bends:=[-0.12,-0.12]
	var lift:=0.0
	var nod:=0.0
	var tilt:=0.0
	var beat:=_age if P.values.motion else 0.0
	match action:
		"caminar":
			_step+=delta*9.5*speed_scale
			leg=sin(_step)*0.75*minf(speed_scale,1.25)
			arms=[sin(_step)*0.7,-sin(_step)*0.7]
			bends=[-0.35,-0.35]
			lift=absf(cos(_step))*0.9
		"usar":
			arms=[-0.85+sin(_age*16)*0.1,-0.85-sin(_age*16)*0.1]
			bends=[-0.75,-0.75]
			nod=0.15
		"teclear":
			arms=[-0.62+sin(_age*19)*0.05,-0.62+sin(_age*23+1)*0.05]
			bends=[-0.85+sin(_age*19)*0.06,-0.85+sin(_age*23+1)*0.06]
			nod=0.08+sin(beat*0.7)*0.05
		"hablar":
			# Una mano explica y la otra acompaña.
			arms=[-0.45+sin(beat*4.1)*0.22,-0.2+sin(beat*2.3)*0.12]
			bends=[-1.15+sin(beat*5.3)*0.3,-0.7+sin(beat*3.1)*0.25]
			nod=sin(beat*5.0)*0.07
			tilt=sin(beat*1.9)*0.06
			lift=absf(sin(beat*3.0))*0.25
		"escuchar":
			arms=[-0.1,-0.1]
			bends=[-0.25,-0.25]
			nod=maxf(0.0,sin(beat*2.6))*0.14
			tilt=0.07
		"beber":
			var sip:=smoothstep(0.2,0.8,sin(_age*1.3))
			arms=[-0.5-sip*0.55,0.0]
			bends=[-1.1-sip*0.95,-0.12]
			nod=-sip*0.15
		_:
			if P.values.motion:
				lift=sin(_age*2.2)*0.22
				arms=[sin(_age*2.2)*0.04,sin(_age*2.2)*0.04]
				tilt=sin(_age*0.6)*0.03
	# Sentada: muslos al frente y pantorrillas abajo, sea cual sea el gesto.
	for i in 2:
		var swing:=-1.45 if seated else (-leg if i==0 else leg)
		_legs[i].rotation.x=lerpf(_legs[i].rotation.x,swing,soft)
		_knees[i].rotation.x=lerpf(_knees[i].rotation.x,1.4 if seated else maxf(0.0,swing)*1.1,soft)
		_arms[i].rotation.x=lerpf(_arms[i].rotation.x,arms[i],soft)
		_elbows[i].rotation.x=lerpf(_elbows[i].rotation.x,bends[i],soft)
		_arms[i].rotation.z=lerpf(_arms[i].rotation.z,0.0 if action in ["usar","teclear"] else (i*2-1)*0.06,soft)
	var look:=0.0 if is_nan(gaze) else clampf(wrapf(gaze-rotation.y,-PI,PI),-1.15,1.15)
	head.rotation=Vector3(lerpf(head.rotation.x,nod,soft),lerp_angle(head.rotation.y,look,1.0-exp(-7.0*delta)),lerpf(head.rotation.z,tilt,soft))
	for brow in _brows:brow.position.y=(8.1+(0.35*maxf(0.0,sin(beat*3.7)) if action=="hablar" else 0.0))*U
	_body.position.y=lerpf(_body.position.y,lift*U,soft)
	# Parpadeo breve cada tantos segundos.
	var open:=0.12 if fmod(_age,3.7)<0.12 else 1.0
	for eye in _eyes:eye.scale.y=open
