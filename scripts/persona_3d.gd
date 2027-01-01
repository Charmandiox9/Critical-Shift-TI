extends Node3D
# Persona articulada hecha con código. Mira hacia +Z y mide 1 de alto; el mundo la escala.
# Las medidas están en píxeles de su dibujo: 39 de alto. LOOKS sigue el orden de plano.gd PEOPLE y después van sus EXTRAS.
const P=preload("res://scripts/preferencias.gd")
const Props=preload("res://scripts/muebles_3d.gd")
const U=1.0/39.0
const INK=Color("23243c")
const PAPER=Color("fdf3dc")
# tela: 0,125 mezclilla, 0,5 lisa, 0,625 rayas, 0,75 cuadros. ancho y alto cambian la contextura.
const LOOKS=[
	{"pelo":"34304b","piel":"ffbd8c","ropa":"268ea3","tela":0.5,"rasgos":["audifonos","mochila","flequillo"]},
	{"pelo":"442741","piel":"bf7555","ropa":"ea645b","tela":0.5,"rasgos":["mono","flequillo","chaqueta"],"bajo":"3c3550"},
	{"pelo":"654036","piel":"eca777","ropa":"6b78cd","tela":0.75,"rasgos":["lentes","corto"],"ancho":1.08},
	{"pelo":"cb5062","piel":"ffd2aa","ropa":"e3a342","tela":0.625,"rasgos":["largo","flequillo"],"alto":0.96},
	{"pelo":"29253b","piel":"995a47","ropa":"548968","tela":0.75,"rasgos":["barba","corto"],"ancho":1.14,"alto":1.03},
	{"pelo":"713949","piel":"e99566","ropa":"555275","tela":0.5,"rasgos":["largo","pinche","chaqueta"],"bajo":"2f3048"},
	{"pelo":"453366","piel":"bd7257","ropa":"8052ac","tela":0.625,"rasgos":["rizos","lentes"],"ancho":0.96},
	{"pelo":"b26937","piel":"ffbf89","ropa":"4975a0","tela":0.5,"rasgos":["corto","flequillo","corbata"],"alto":1.04,"bajo":"5b5f78"},
	{"pelo":"524062","piel":"f2b987","ropa":"bb4e73","tela":0.5,"rasgos":["largo","flequillo","lentes"],"alto":0.97},
	{"pelo":"2c2430","piel":"8a5240","ropa":"d98a3d","tela":0.5,"rasgos":["rizos"],"bajo":"384a6b"},
	{"pelo":"c9a063","piel":"ffd0a6","ropa":"4f8f8b","tela":0.625,"rasgos":["corto","barba"],"alto":1.05},
	{"pelo":"b9b4c4","piel":"eab48a","ropa":"7a5aa6","tela":0.5,"rasgos":["mono","lentes","chaqueta"],"alto":0.95,"bajo":"4a4458"},
	{"pelo":"3a2c28","piel":"c98a63","ropa":"c4574e","tela":0.75,"rasgos":["gorro","barba"],"ancho":1.1},
	{"pelo":"1f2233","piel":"f0bf95","ropa":"e7e2d4","tela":0.5,"rasgos":["largo","flequillo","corbata"],"bajo":"3a3f5c"},
	{"pelo":"6a4630","piel":"d99a70","ropa":"3f6fa3","tela":0.5,"rasgos":["calvo","barba","chaqueta"],"ancho":1.12},
	{"pelo":"8c3f2e","piel":"ffc9a3","ropa":"69a36a","tela":0.625,"rasgos":["rizos","pinche"],"alto":0.94},
	{"pelo":"2b2b3a","piel":"a8694c","ropa":"5d6b94","tela":0.75,"rasgos":["corto","lentes"],"alto":1.02},
]
# Alturas del cuerpo en píxeles: cadera, hombros, base de la cabeza y cejas.
const HIP=16.6
const SHOULDER=25.4
const NECK=27.6
const BROW=7.7
var speed_scale:=1.0
var action:="reposo"
# Hacia dónde gira el cuerpo, en radianes.
var heading:=0.0
var head:=Node3D.new()
var _frame:=Node3D.new()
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
	var hair:=Color(look.pelo)
	var pants:=Color(look.get("bajo","434766"))
	var wide:float=look.get("ancho",1.0)
	var traits:Array=look.rasgos
	# La contextura va en un nodo interno: la escala de afuera es del mundo.
	_frame.scale=Vector3(wide,1,lerpf(1.0,wide,0.6))*float(look.get("alto",1.0))
	add_child(_frame)
	_frame.add_child(_body)
	for side in [-1,1]:
		var leg:=_joint(_frame,Vector3(side*2.5,HIP,0))
		_wear(_soft(leg,Vector3(4.9,10.4,5.4),Vector3(0,-3.7,0),pants,3.0),0.125)
		var knee:=_joint(leg,Vector3(0,-7.7,0))
		_wear(_soft(knee,Vector3(4.2,9.0,4.7),Vector3(0,-3.1,0),pants,3.0),0.125)
		_wear(_soft(knee,Vector3(4.5,1.3,5.0),Vector3(0,-6.7,0),pants.lightened(0.12),3.0),0.125)
		_soft(knee,Vector3(3.9,2.9,6.8),Vector3(0,-7.5,1.1),INK,2.8)
		_soft(knee,Vector3(4.2,1.1,7.3),Vector3(0,-8.4,1.1),Color("dfe5f0"),4.0)
		for z in [1.6,2.7]:_soft(knee,Vector3(2.2,0.4,0.5),Vector3(0,-6.5+(1.6-z)*0.35,z),PAPER)
		_legs.append(leg)
		_knees.append(knee)
		var arm:=_joint(_body,Vector3(side*5.9,SHOULDER,0))
		_wear(_soft(arm,Vector3(3.9,4.4,4.3),Vector3(-side*0.3,-0.4,0),cloth,2.2),look.tela)
		_wear(_soft(arm,Vector3(3.3,7.8,3.7),Vector3(0,-2.8,0),cloth),look.tela)
		var elbow:=_joint(arm,Vector3(0,-5.6,0))
		_wear(_soft(elbow,Vector3(3.0,6.6,3.3),Vector3(0,-2.1,0),cloth),look.tela)
		_wear(_soft(elbow,Vector3(3.3,1.1,3.6),Vector3(0,-4.9,0),cloth.darkened(0.22),3.5),0.5)
		_palm(elbow,side,skin)
		_arms.append(arm)
		_elbows.append(elbow)
	_wear(_soft(_body,Vector3(9.6,5.2,6.2),Vector3(0,HIP+0.5,0),pants,2.8),0.125)
	_wear(_soft(_body,Vector3(10.2,11.4,6.5),Vector3(0,21.7,0),cloth,2.9),look.tela)
	_wear(_soft(_body,Vector3(11.8,5.0,5.7),Vector3(0,24.8,-0.1),cloth,2.5),look.tela)
	_soft(_body,Vector3(10.0,1.0,6.4),Vector3(0,17.5,0),INK,3.5)
	_soft(_body,Vector3(1.7,1.1,0.6),Vector3(0,17.5,3.1),Color("ffcb71"),4.0)
	_skin(_soft(_body,Vector3(3.9,4.4,3.9),Vector3(0,27.4,-0.1),skin.darkened(0.1)))
	# Cuello de la camisa.
	var formal:bool="chaqueta" in traits or "corbata" in traits
	for side in [-1,1]:
		_soft(_body,Vector3(2.8,1.3,0.9),Vector3(side*1.5,26.6,2.0),PAPER if formal else cloth.lightened(0.18),3.0).rotation=Vector3(0.5,side*0.5,side*0.6)
	if "chaqueta" in traits:
		_soft(_body,Vector3(4.0,8.6,0.9),Vector3(0,22.0,2.95),PAPER,3.0)
		for side in [-1,1]:
			_soft(_body,Vector3(1.9,8.6,0.8),Vector3(side*2.6,22.2,3.25),cloth.darkened(0.2),3.0).rotation.z=side*0.2
			_soft(_body,Vector3(2.4,0.7,0.5),Vector3(side*3.2,19.4,3.1),cloth.darkened(0.3),3.0)
	if "corbata" in traits:
		_soft(_body,Vector3(1.5,1.3,0.9),Vector3(0,25.5,2.9),Color("d2554c"),3.0)
		_soft(_body,Vector3(1.8,6.0,0.6),Vector3(0,21.9,3.3),Color("d2554c"),2.6)
	# Credencial con su cordón.
	for side in [-1,1]:_soft(_body,Vector3(0.45,5.4,0.4),Vector3(side*1.2,24.2,3.2),INK,3.0).rotation=Vector3(-0.1,0,side*0.27)
	_soft(_body,Vector3(2.9,3.4,0.5),Vector3(0.3,20.6,3.5),PAPER,5.0)
	_soft(_body,Vector3(1.6,0.8,0.3),Vector3(0.3,21.3,3.75),Color("ee5f5b"),4.0)
	for v in 2:_soft(_body,Vector3(1.9,0.3,0.2),Vector3(0.3,20.2-v*0.7,3.76),Color("8e9ab5"),4.0)
	if "mochila" in traits:
		_soft(_body,Vector3(8.6,9.8,4.2),Vector3(0,21.9,-4.5),Color("434766"),3.2)
		_soft(_body,Vector3(8.8,1.3,4.4),Vector3(0,20.4,-4.5),Color("ffb347"),3.4)
		_soft(_body,Vector3(5.6,3.4,1.6),Vector3(0,23.8,-6.3),INK,3.2)
		for side in [-1,1]:_soft(_body,Vector3(1.2,8.4,0.8),Vector3(side*3.5,23.0,2.9),INK,3.0)
	_body.add_child(head)
	head.position=Vector3(0,NECK,0)*U
	_face(skin,hair,traits)
	for part in _legs+_knees+_arms+_elbows+[_body,head]+_eyes+_brows:Props.bake(part,false,true)

func _palm(elbow:Node3D,side:int,skin:Color) -> void:
	_skin(_soft(elbow,Vector3(1.9,2.8,2.7),Vector3(0,-6.3,0),skin,2.8))
	for k in 4:_skin(_soft(elbow,Vector3(0.95,2.5,0.8),Vector3(-side*0.15,-8.1+absf(k-1.5)*0.25,-1.05+k*0.7),skin))
	var thumb:=_skin(_soft(elbow,Vector3(0.95,2.3,1.0),Vector3(-side*0.5,-6.7,1.6),skin))
	thumb.rotation.x=-0.5

func _face(skin:Color,hair:Color,traits:Array) -> void:
	var dark:=hair.darkened(0.25)
	var lips:=skin.lerp(Color("a63a3a"),0.55)
	_skin(_soft(head,Vector3(9.4,10.2,9.2),Vector3(0,5.6,0),skin,2.4))
	_skin(_soft(head,Vector3(7.4,5.0,7.4),Vector3(0,2.5,0.7),skin,2.4))
	for side in [-1,1]:
		_skin(_soft(head,Vector3(1.3,2.6,1.9),Vector3(side*4.75,5.0,-0.1),skin.darkened(0.05)))
		var eye:=_joint(head,Vector3(side*2.05,5.3,4.05))
		eye.rotation.y=side*0.2
		_soft(eye,Vector3(2.25,2.35,1.0),Vector3.ZERO,PAPER,2.1)
		_soft(eye,Vector3(1.5,1.75,0.6),Vector3(-side*0.12,-0.05,0.34),hair.lerp(Color("5a3a2a"),0.6),2.0)
		_soft(eye,Vector3(0.95,1.15,0.4),Vector3(-side*0.12,-0.05,0.52),INK,2.0)
		_soft(eye,Vector3(0.5,0.5,0.25),Vector3(0.2,0.42,0.7),Color.WHITE,2.0)
		_soft(eye,Vector3(2.5,0.5,0.8),Vector3(0,1.15,0.25),dark.darkened(0.3),2.6)
		_eyes.append(eye)
		var brow:=_joint(head,Vector3(side*2.15,BROW,4.35))
		_wear(_soft(brow,Vector3(2.3,0.42,0.6),Vector3.ZERO,dark,2.2),0.25)
		brow.rotation=Vector3(0,side*0.25,-side*0.16)
		_brows.append(brow)
		_skin(_soft(head,Vector3(1.9,1.2,0.5),Vector3(side*3.0,3.3,3.75),skin.lerp(Color("e0604f"),0.26))).rotation.y=side*0.5
		_skin(_soft(head,Vector3(0.9,0.42,0.4),Vector3(side*0.95,1.98,4.13),lips,2.2)).rotation.z=side*0.45
	_skin(_soft(head,Vector3(1.25,1.9,1.5),Vector3(0,4.0,4.5),skin.lerp(Color("e0604f"),0.07)))
	_skin(_soft(head,Vector3(1.9,0.5,0.5),Vector3(0,1.8,4.25),lips,2.2))
	if "calvo" not in traits:
		_lock(Vector3(10.5,7.8,10.2),Vector3(0,8.1,-0.75),hair)
		_lock(Vector3(9.9,8.0,5.0),Vector3(0,5.6,-2.7),hair)
		for side in [-1,1]:_lock(Vector3(1.3,4.2,2.8),Vector3(side*4.6,6.7,0.9),hair,Vector3(0.15,0,0))
	else:
		for side in [-1,1]:_lock(Vector3(1.6,3.2,5.4),Vector3(side*4.3,5.9,-1.5),hair)
		_lock(Vector3(7.6,3.2,2.4),Vector3(0,5.6,-3.7),hair)
	if "flequillo" in traits:
		for k in 5:_lock(Vector3(3.3,2.5,2.2),Vector3(-3.3+k*1.65,8.9-absf(k-3)*0.25,3.7-absf(k-2)*0.45),hair if k%2 else hair.lightened(0.05),Vector3(0.35,(k-2)*0.28,-0.55))
	if "corto" in traits:
		for k in 6:_lock(Vector3(2.8,2.6,3.4),Vector3(-3.5+k*1.4,10.8+sin(k*1.9)*0.3,2.1-absf(k-2.5)*0.35),hair if k%2 else hair.lightened(0.07),Vector3(-0.5,0.15*(k-2.5),0.2))
	if "rizos" in traits:
		for k in 30:
			var turn:=k*2.4
			var tall:=1.0-k/30.0*1.15
			var wide:=sqrt(maxf(0.0,1.0-tall*tall))
			var at:=Vector3(sin(turn)*wide*5.2,7.9+tall*4.6,cos(turn)*wide*5.0-1.0)
			# La cara queda despejada.
			if at.z>2.6 and at.y<8.8:at=Vector3(signf(at.x)*5.0,at.y,0.4)
			_lock(Vector3.ONE*(3.2+0.5*sin(k*3.1)),at,hair if k%3 else hair.lightened(0.08),Vector3.ZERO,2.0)
	if "mono" in traits:
		_lock(Vector3(5.2,4.6,5.0),Vector3(0,13.0,-2.3),hair)
		_soft(head,Vector3(3.6,1.2,3.6),Vector3(0,11.2,-2.0),Color("ee5f5b"),3.0)
	if "largo" in traits:
		_lock(Vector3(9.6,13.0,4.0),Vector3(0,1.8,-3.2),hair)
		for side in [-1,1]:_lock(Vector3(2.2,10.5,3.4),Vector3(side*4.5,2.6,-0.6),hair.lightened(0.04),Vector3(0.06,0,side*0.06))
	if "barba" in traits:
		_lock(Vector3(8.0,4.2,7.6),Vector3(0,1.5,0.6),hair)
		_lock(Vector3(3.3,0.8,0.9),Vector3(0,2.75,4.2),dark)
		for side in [-1,1]:_lock(Vector3(1.2,4.0,3.0),Vector3(side*4.1,3.6,1.0),hair)
		_soft(head,Vector3(1.9,0.5,0.5),Vector3(0,1.85,4.35),lips,2.2)
	if "gorro" in traits:
		_wear(_soft(head,Vector3(11.0,7.6,10.8),Vector3(0,9.6,-0.5),Color("3f6fa3"),2.4),0.625)
		_wear(_soft(head,Vector3(11.3,2.0,11.1),Vector3(0,8.1,-0.4),Color("2f5480"),3.2),0.625)
		_soft(head,Vector3.ONE*2.4,Vector3(0,13.6,-0.5),PAPER,2.0)
	if "pinche" in traits:_soft(head,Vector3(0.7,1.0,2.6),Vector3(-4.9,8.4,2.0),Color("ffcb71"),3.0)
	if "lentes" in traits:
		for side in [-1,1]:
			var rim:=Props.ring(head,1.45*U,1.85*U,Vector3(side*2.1,5.2,5.0)*U,INK)
			rim.rotation=Vector3(PI/2,side*0.16,0)
			_soft(head,Vector3(0.35,0.5,5.0),Vector3(side*4.3,5.6,2.4),INK,3.0).rotation.y=side*0.18
		_soft(head,Vector3(0.9,0.4,0.4),Vector3(0,5.5,5.15),INK,2.6)
	if "audifonos" in traits:
		var band:=Props.ring(head,5.5*U,6.2*U,Vector3(0,6.6,-0.4)*U,INK)
		band.rotation.x=PI/2
		for side in [-1,1]:
			_soft(head,Vector3(1.9,4.2,4.0),Vector3(side*5.3,5.3,-0.3),INK,2.6)
			Props.lit(head,Vector3(0.3,1.6,1.6)*U,Vector3(side*6.25,5.3,-0.3)*U,Color("56e0c0"))
		_soft(head,Vector3(0.5,0.5,5.0),Vector3(-4.9,2.9,2.4),INK).rotation.y=0.25
		_soft(head,Vector3(1.5,0.9,0.9),Vector3(-3.9,2.7,4.6),INK)

func _soft(parent:Node3D,size:Vector3,at:Vector3,color:Color,soft:=2.5) -> MeshInstance3D:
	return Props.round_box(parent,size*U,at*U,color,soft)

func _skin(node:MeshInstance3D) -> MeshInstance3D:
	node.set_meta("kind",0.875)
	return node

# Mechón. Lleva hebras hacia abajo: usa la veta vertical de superficie.gdshaderinc.
func _lock(size:Vector3,at:Vector3,color:Color,turn:=Vector3.ZERO,soft:=2.3) -> void:
	var node:=_soft(head,size,at,color,soft)
	node.rotation=turn
	_wear(node,0.25)

func _joint(parent:Node3D,at:Vector3) -> Node3D:
	var node:=Node3D.new()
	node.position=at*U
	parent.add_child(node)
	return node

func _wear(node:MeshInstance3D,kind:float) -> void:
	node.set_meta("kind",kind)

# Lo que lleva en la mano derecha; null la deja vacía.
func hold(thing:Node3D) -> void:
	if is_instance_valid(_held):_held.queue_free()
	_held=thing
	if thing==null:return
	# El mundo agranda a la persona: se compensa para que el objeto conserve su tamaño.
	thing.scale=Vector3.ONE/scale.x
	thing.position=Vector3(0,-7.6,1.6)*U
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
		"saludar":
			arms=[-2.55,0.0]
			bends=[-0.35+sin(_age*11.0)*0.3,-0.12]
			tilt=0.08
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
		_arms[i].rotation.z=lerpf(_arms[i].rotation.z,0.0 if action in ["usar","teclear"] else (i*2-1)*(0.35 if i==0 and action=="saludar" else 0.1),soft)
	var look:=0.0 if is_nan(gaze) else clampf(wrapf(gaze-rotation.y,-PI,PI),-1.15,1.15)
	head.rotation=Vector3(lerpf(head.rotation.x,nod,soft),lerp_angle(head.rotation.y,look,1.0-exp(-7.0*delta)),lerpf(head.rotation.z,tilt,soft))
	for brow in _brows:brow.position.y=(BROW+(0.4*maxf(0.0,sin(beat*3.7)) if action=="hablar" else 0.0))*U
	_body.position.y=lerpf(_body.position.y,lift*U,soft)
	# Parpadeo breve cada tantos segundos.
	var open:=0.12 if fmod(_age,3.7)<0.12 else 1.0
	for eye in _eyes:eye.scale.y=open

# Cuánto sube el cuerpo para apoyar los muslos en un asiento de esa altura.
func seat_lift(high:float) -> float:
	return high+(2.4-HIP*_frame.scale.y)*U*scale.y
