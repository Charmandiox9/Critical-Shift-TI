extends PanelContainer
# Cara de quien habla: la persona 3D con su gesto en reposo, o su dibujo si se juega en 2D.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Persona=preload("res://scripts/persona_3d.gd")
const Plan=preload("res://scripts/plano.gd")
const Props=preload("res://scripts/muebles_3d.gd")
static var COAT:=_coat()
var _flat:=TextureRect.new()
var _stage:=SubViewportContainer.new()
var _room:=SubViewport.new()
var _person:Node3D
var _id:=-1
var _camera:=Camera3D.new()

static func _coat() -> ShaderMaterial:
	var coat:=ShaderMaterial.new()
	coat.shader=preload("res://assets/oficina/retrato.gdshader")
	return coat

func _ready() -> void:
	add_theme_stylebox_override("panel",UI.card(Color("22385c"),0,10,Color("526587")))
	clip_contents=true
	_flat.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_flat.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_flat.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_flat)
	_stage.stretch=true
	add_child(_stage)
	_room.own_world_3d=true
	_room.transparent_bg=true
	_room.msaa_3d=Viewport.MSAA_4X
	_stage.add_child(_room)
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b6c4f0")
	env.ambient_light_energy=0.6
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.12
	env.tonemap_white=6.0
	world.environment=env
	_room.add_child(world)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-35,35,0)
	sun.light_color=Color("ffe3bd")
	_room.add_child(sun)
	_camera.fov=27
	_camera.position=Vector3(0,0.74,2.0)
	_room.add_child(_camera)

func person(id:int) -> void:
	var drawn:bool=P.values.view==0
	_flat.visible=drawn
	_stage.visible=not drawn
	if drawn:
		_flat.texture=load("res://assets/oficina/"+Plan.PEOPLE[id]+".tres").get_frame_texture("reposo_suroeste",0)
		return
	if id==_id:return
	_id=id
	if _person!=null:_person.queue_free()
	_person=Persona.new()
	_room.add_child(_person)
	_person.setup(id)
	_dress()
	_person.heading=0.3
	_person.rotation.y=0.3
	_camera.position=Vector3(0,0.9,1.5)

# Cambia el material de la oficina por el que admite fondo transparente.
func _dress() -> void:
	for mesh in _person.find_children("*","MeshInstance3D",true,false):
		var coat:=mesh.material_override as ShaderMaterial
		if coat!=null and coat.shader==Props.PERSON:mesh.material_override=COAT

# De cuerpo entero y sin marco, para la portada y la guía.
func body(id:int,action:="reposo") -> void:
	add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	_flat.hide()
	_stage.show()
	_camera.position=Vector3(0,0.56,2.75)
	_person=Persona.new()
	_room.add_child(_person)
	_person.setup(id)
	_dress()
	_person.heading=0.45
	_person.rotation.y=0.45
	_person.act(action)
	# Sin animación ambiental queda quieta en su pose de reposo.
	if not P.values.motion:_person.process_mode=Node.PROCESS_MODE_DISABLED

# Un objeto en lugar de una persona. maker devuelve el modelo y grow lo lleva al tamaño del cuadro.
func thing(maker:Callable,grow:float) -> void:
	if P.values.view==0:
		machine()
		return
	_flat.hide()
	_stage.show()
	if _person!=null:_person.queue_free()
	_id=-1
	_camera.position=Vector3(0,0.74,2.0)
	_person=maker.call()
	_room.add_child(_person)
	_person.scale=Vector3.ONE*grow
	_person.rotation.y=0.35
	_person.position.y=0.74-(0.45 if grow<1.0 else 0.0)

func machine() -> void:
	_flat.texture=UI.BOOT
	_flat.show()
	_stage.hide()
