extends SubViewport
# Una herramienta 3D dibujada aparte, para usarla como icono de un botón.
const Tools=preload("res://scripts/herramientas_3d.gd")
# Inclinación con que se reconoce mejor cada una.
const POSE=[Vector3(0.75,0.6,0),Vector3(0.95,0.35,0),Vector3(0.2,0.3,-0.75),Vector3(0.95,0.3,0),Vector3(0.1,-0.45,0.12),Vector3(0.75,2.5,0),Vector3(1.0,0.4,0)]
var _model:Node3D
var _rest:=Vector3.ZERO
var _age:=0.0
var lively:=false

func setup(i:int) -> void:
	size=Vector2i(112,112)
	own_world_3d=true
	transparent_bg=true
	msaa_3d=Viewport.MSAA_4X
	render_target_update_mode=SubViewport.UPDATE_ONCE
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("cfd8ff")
	env.ambient_light_energy=0.75
	world.environment=env
	add_child(world)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-45,-35,0)
	sun.light_color=Color("fff0d8")
	sun.light_energy=1.2
	add_child(sun)
	_model=Node3D.new()
	add_child(_model)
	var shape:=Tools.tool(i,true)
	_model.add_child(shape)
	# Centra la pieza y la encuadra por su diagonal.
	var bounds:=AABB()
	for mesh in shape.find_children("*","MeshInstance3D",true,false):
		var part:AABB=mesh.transform*mesh.get_aabb()
		bounds=part if bounds.size==Vector3.ZERO else bounds.merge(part)
	shape.position=-bounds.get_center()
	_rest=POSE[i]
	_model.rotation=_rest
	var eye:=Camera3D.new()
	eye.projection=Camera3D.PROJECTION_ORTHOGONAL
	eye.size=bounds.size.length()*[0.72,0.72,0.8,0.78,0.82,0.82,0.78][i]
	eye.near=0.01
	eye.position=Vector3(0,0,1)
	add_child(eye)

# La elegida gira despacio; las demás se dibujan una sola vez.
func show_as(chosen:bool) -> void:
	if chosen==lively:return
	lively=chosen
	_age=0.0
	_model.rotation=_rest
	render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE if chosen else SubViewport.UPDATE_ONCE

func _process(delta:float) -> void:
	if not lively or not preload("res://scripts/preferencias.gd").values.motion:return
	_age+=delta
	_model.rotation=_rest+Vector3(0,sin(_age*1.6)*0.55,0)
