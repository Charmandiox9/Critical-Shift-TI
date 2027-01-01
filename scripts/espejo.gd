extends SubViewport
# Reflejo plano del piso. Una segunda cámara mira la misma sala dada vuelta bajo y=0
# y suelo_3d.gdshader pinta lo que ve. El piso va en otra capa para que no tape la vista desde abajo.
const FLOOR_LAYER=2
const SCALE=0.6
var _eye:=Camera3D.new()
var _watched:Camera3D

func setup(camera:Camera3D,env:Environment) -> void:
	_watched=camera
	own_world_3d=false
	use_hdr_2d=true
	positional_shadow_atlas_size=0
	render_target_update_mode=SubViewport.UPDATE_ALWAYS
	# Después de todos: la cámara ya se movió en este cuadro. En pausa sigue el tamaño de la ventana.
	process_priority=100
	process_mode=Node.PROCESS_MODE_ALWAYS
	# El resplandor, la oclusión y el tono se aplican una sola vez, en la imagen final.
	var plain:Environment=env.duplicate()
	plain.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	plain.tonemap_exposure=1.0
	plain.glow_enabled=false
	plain.ssao_enabled=false
	plain.ssil_enabled=false
	_eye.environment=plain
	# Tampoco ve las manos de primera persona (manos.gd LAYER) ni la ciudad (ciudad.gd LAYER).
	_eye.cull_mask=0xFFFFF & ~FLOOR_LAYER & ~8 & ~16
	add_child(_eye)
	_eye.current=true

func _process(_delta:float) -> void:
	size=Vector2i(_watched.get_viewport().get_visible_rect().size*SCALE).max(Vector2i(2,2))
	_eye.projection=_watched.projection
	_eye.fov=_watched.fov
	_eye.size=_watched.size
	_eye.near=_watched.near
	_eye.far=minf(_watched.far,120.0)
	var from:=_watched.global_transform
	var flip:=Basis.from_scale(Vector3(1,-1,1))
	_eye.global_transform=Transform3D(flip*from.basis*flip,from.origin*Vector3(1,-1,1))
