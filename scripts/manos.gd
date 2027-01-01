extends Node3D
# Las manos de Alex en primera persona, con la herramienta elegida.
# Están hechas a escala chica y muy cerca del ojo: se ven igual y no atraviesan paredes ni muebles.
const P=preload("res://scripts/preferencias.gd")
const Props=preload("res://scripts/muebles_3d.gd")
const Tools=preload("res://scripts/herramientas_3d.gd")
# Capa propia: la cámara del espejo no las dibuja.
const LAYER=8
const SMALL=0.32
const SKIN=Color("ffbd8c")
const SHIRT=Color("268ea3")
const RIGHT=Vector3(0.3,-0.27,-0.56)
const LEFT=Vector3(-0.33,-0.31,-0.58)
var _right:=Node3D.new()
var _left:=Node3D.new()
var _grip:=Node3D.new()
var _tool:=-1
var _wanted:=-1
var _lower:=1.0
var _stride:=0.0
var _age:=0.0
var _work:=0.0
var _sway:=Vector2.ZERO
var _last:=Vector2.ZERO

func _ready() -> void:
	scale=Vector3.ONE*SMALL
	for side in [-1,1]:
		var arm:=_left if side<0 else _right
		add_child(arm)
		_arm(arm,side)
	_right.add_child(_grip)
	_layer(self)
	var lamp:=OmniLight3D.new()
	lamp.position=Vector3(-0.2,1.6,0.6)
	lamp.omni_range=2.5
	lamp.light_energy=0.28
	lamp.light_color=Color("fff0d6")
	lamp.light_specular=0.3
	lamp.light_cull_mask=LAYER
	add_child(lamp)

# El brazo viene desde abajo y atrás; los dedos apuntan a -Z.
func _arm(root:Node3D,side:int) -> void:
	var skin:=func(size:Vector3,at:Vector3):return Props.box(root,size,at,SKIN)
	var cloth:=Props.box(root,Vector3(0.115,0.105,0.34),Vector3(0.02*side,-0.055,0.25),SHIRT)
	cloth.rotation=Vector3(-0.3,0.12*side,0)
	var cuff:=Props.box(root,Vector3(0.125,0.115,0.035),Vector3(0.0,-0.005,0.095),SHIRT.darkened(0.25))
	cuff.rotation=Vector3(-0.3,0.12*side,0)
	# Reloj en la izquierda.
	if side<0:
		Props.box(root,Vector3(0.1,0.085,0.03),Vector3(0,0.002,0.062),Color("23243c"))
		Props.box(root,Vector3(0.05,0.012,0.04),Vector3(0,0.046,0.062),Color("dfe5f0"))
	skin.call(Vector3(0.088,0.07,0.06),Vector3(0,0,0.06))
	skin.call(Vector3(0.1,0.045,0.1),Vector3(0,0,-0.01))
	for k in 4:
		var x:=-0.0375+k*0.025
		var reach:float=[0.05,0.06,0.057,0.045][k if side>0 else 3-k]
		# La derecha cierra los dedos sobre lo que lleva; la izquierda los deja sueltos.
		var curl:=0.5 if side>0 else 0.28
		var base:Node3D=skin.call(Vector3(0.022,0.026,reach),Vector3(x,0.0,-0.058-reach/2+0.008))
		base.rotation.x=curl*0.35
		var tip:Node3D=skin.call(Vector3(0.021,0.024,0.036),Vector3(x,0.012 if side>0 else -0.012,-0.058-reach))
		tip.rotation.x=curl*(1.6 if side>0 else -1.0)
		Props.box(root,Vector3(0.014,0.004,0.014),Vector3(x,0.0155 if side<0 else 0.03,-0.065-reach),SKIN.lerp(Color.WHITE,0.45)).rotation.x=tip.rotation.x
	var thumb:Node3D=skin.call(Vector3(0.026,0.03,0.07),Vector3(-0.06*side,0.008,-0.02))
	thumb.rotation=Vector3(0.1,0.45*side,0)
	Props.bake(root,false,true)

func _layer(root:Node) -> void:
	for mesh in root.find_children("*","MeshInstance3D",true,false):
		mesh.layers=LAYER
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Baja la mano, cambia la herramienta y la vuelve a subir.
func take(i:int) -> void:
	_wanted=i
	if _tool==-1:_swap()

func _swap() -> void:
	_tool=_wanted
	for old in _grip.get_children():
		_grip.remove_child(old)
		old.queue_free()
	if _tool<0:return
	var model:=Tools.tool(_tool,true)
	_grip.add_child(model)
	_grip.position=Tools.GRIP[_tool][0]
	_grip.rotation=Tools.GRIP[_tool][1]
	_layer(_grip)

# speed va en metros por segundo, look es hacia dónde mira la cámara y fov su ángulo.
func follow(delta:float,speed:float,look:Vector2,fov:float,action:String) -> void:
	_age+=delta
	var calm:bool=not P.values.motion
	# Con zoom la imagen se acerca: las manos se achican para quedarse en su lugar.
	var wide:=tan(deg_to_rad(fov)/2.0)/tan(deg_to_rad(65.0)/2.0)
	scale=Vector3(wide,wide,1.0)*SMALL
	_lower=move_toward(_lower,1.0 if _tool!=_wanted else 0.0,delta*6.0)
	if _lower>=1.0 and _tool!=_wanted:_swap()
	_work=move_toward(_work,1.0 if action in ["usar","teclear"] else 0.0,delta*5.0)
	var turned:=Vector2(wrapf(look.x-_last.x,-PI,PI),look.y-_last.y)
	_last=look
	var soft:=1.0-exp(-10.0*delta)
	_sway=_sway.lerp(Vector2.ZERO if calm else (turned/maxf(delta,0.001)*0.012).limit_length(0.05),soft)
	_stride+=speed*delta
	var stepping:=0.0 if calm else minf(speed/4.2,1.0)
	var bob:=Vector3(sin(_stride*2.1)*0.014,-absf(cos(_stride*2.1))*0.016,0)*stepping
	var breath:=0.0 if calm else sin(_age*1.7)*0.004
	var drift:=Vector3(_sway.x,-_sway.y,0)
	var busy:=sin(_age*17.0)*0.018*_work
	_right.position=RIGHT+bob+drift+Vector3(-0.07*_work,breath+0.06*_work-0.34*_lower+busy,-0.07*_work)
	_right.rotation=Vector3(0.18+busy*3.0-0.5*_lower,0.16+0.15*_work,0)
	_left.position=LEFT+Vector3(-bob.x,bob.y,0)+drift+Vector3(0.1*_work,breath*0.8+0.08*_work-busy,-0.06*_work)
	_left.rotation=Vector3(0.12-busy*3.0,-0.22-0.15*_work,0.12)
