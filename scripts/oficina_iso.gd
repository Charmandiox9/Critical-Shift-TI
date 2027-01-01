extends Node2D
const Equipment = preload("res://scripts/equipo.gd")
const BASE = "res://assets/oficina/"
const PERSONAS = ["alex_ti", "ines_recepcion", "luis_finanzas", "sol_diseno", "omar_operaciones", "eva_gerencia", "luz_sistemas", "nico_ventas", "ana_rrhh"]
const OBJETOS = ["puesto", "soporte", "recepcion", "reunion", "gerencia", "silla", "planta", "rack", "switch", "impresora", "cajas", "archivo", "pizarra", "cafe", "sofa", "router", "puerta", "muro_izq", "muro_der", "ventana_izq", "ventana_der", "banco"]
const MAPA = [[0, 0, 1], [0, 1, 1], [0, 2, 1], [0, 3, 1], [0, 4, 1], [0, 5, 1], [0, 6, 1], [0, 7, 4], [0, 8, 4], [0, 9, 4], [0, 10, 4], [0, 11, 4], [1, 0, 1], [1, 1, 1], [1, 2, 1], [1, 3, 1], [1, 4, 1], [1, 5, 1], [1, 6, 1], [1, 7, 4], [1, 8, 4], [1, 9, 4], [1, 10, 4], [1, 11, 4], [2, 0, 1], [2, 1, 1], [2, 2, 1], [2, 3, 1], [2, 4, 1], [2, 5, 1], [2, 6, 1], [2, 7, 4], [2, 8, 4], [2, 9, 4], [2, 10, 4], [2, 11, 4], [3, 0, 1], [3, 1, 1], [3, 2, 1], [3, 3, 1], [3, 4, 1], [3, 5, 1], [3, 6, 1], [3, 7, 4], [3, 8, 4], [3, 9, 4], [3, 10, 4], [3, 11, 4], [4, 0, 0], [4, 1, 0], [4, 2, 0], [4, 3, 0], [4, 4, 0], [4, 5, 0], [4, 6, 0], [4, 7, 5], [4, 8, 5], [4, 9, 5], [4, 10, 5], [4, 11, 5], [5, 0, 0], [5, 1, 0], [5, 2, 0], [5, 3, 0], [5, 4, 0], [5, 5, 0], [5, 6, 0], [5, 7, 5], [5, 8, 5], [5, 9, 5], [5, 10, 5], [5, 11, 5], [6, 0, 0], [6, 1, 0], [6, 2, 0], [6, 3, 0], [6, 4, 0], [6, 5, 0], [6, 6, 0], [6, 7, 5], [6, 8, 5], [6, 9, 5], [6, 10, 5], [6, 11, 5], [7, 0, 0], [7, 1, 0], [7, 2, 0], [7, 3, 0], [7, 4, 0], [7, 5, 0], [7, 6, 0], [7, 7, 5], [7, 8, 5], [7, 9, 5], [7, 10, 5], [7, 11, 5], [8, 0, 0], [8, 1, 0], [8, 2, 0], [8, 3, 0], [8, 4, 0], [8, 5, 0], [8, 6, 0], [8, 7, 5], [8, 8, 5], [8, 9, 5], [8, 10, 5], [8, 11, 5], [9, 0, 0], [9, 1, 0], [9, 2, 0], [9, 3, 0], [9, 4, 0], [9, 5, 0], [9, 6, 0], [9, 7, 5], [9, 8, 5], [9, 9, 5], [9, 10, 5], [9, 11, 5], [10, 0, 0], [10, 1, 0], [10, 2, 0], [10, 3, 0], [10, 4, 0], [10, 5, 0], [10, 6, 0], [10, 7, 5], [10, 8, 5], [10, 9, 5], [10, 10, 5], [10, 11, 5], [11, 0, 3], [11, 1, 3], [11, 2, 3], [11, 3, 3], [11, 4, 3], [11, 5, 3], [11, 6, 3], [11, 7, 7], [11, 8, 7], [11, 9, 7], [11, 10, 7], [11, 11, 7], [12, 0, 3], [12, 1, 3], [12, 2, 3], [12, 3, 3], [12, 4, 3], [12, 5, 3], [12, 6, 3], [12, 7, 7], [12, 8, 7], [12, 9, 7], [12, 10, 7], [12, 11, 7], [13, 0, 3], [13, 1, 3], [13, 2, 3], [13, 3, 3], [13, 4, 3], [13, 5, 3], [13, 6, 3], [13, 7, 7], [13, 8, 7], [13, 9, 7], [13, 10, 7], [13, 11, 7], [14, 0, 3], [14, 1, 3], [14, 2, 3], [14, 3, 3], [14, 4, 3], [14, 5, 3], [14, 6, 3], [14, 7, 7], [14, 8, 7], [14, 9, 7], [14, 10, 7], [14, 11, 7]]
const MUEBLES = [[1, 1, 1], [0, 3, 1], [5, 1, 2], [6, 4, 1], [11, 0, 3], [21, 1, 4], [10, 0, 5], [2, 1, 8], [14, 0, 10], [6, 2, 11], [13, 0, 7], [0, 6, 2], [0, 9, 2], [0, 6, 5], [0, 9, 5], [5, 6, 3], [5, 9, 6], [9, 5, 0], [6, 8, 0], [11, 11, 0], [6, 11, 6], [3, 6, 9], [3, 8, 9], [5, 6, 10], [5, 8, 10], [12, 7, 8], [6, 5, 11], [4, 12, 9], [5, 12, 10], [11, 14, 8], [6, 14, 11], [7, 13, 0], [7, 14, 0], [8, 14, 2], [7, 14, 4], [10, 12, 5], [15, 12, 1], [17, 0, 0], [19, 1, 0], [19, 2, 0], [17, 3, 0], [17, 4, 0], [19, 5, 0], [19, 6, 0], [17, 7, 0], [17, 8, 0], [19, 9, 0], [19, 10, 0], [17, 11, 0], [17, 12, 0], [19, 13, 0], [19, 14, 0], [18, 0, 1], [20, 0, 2], [20, 0, 3], [18, 0, 4], [18, 0, 5], [18, 0, 6], [18, 0, 7], [18, 0, 8], [20, 0, 9], [20, 0, 10], [18, 0, 11], [18, 4, 1], [18, 4, 2], [18, 4, 4], [18, 4, 5], [18, 4, 9], [18, 4, 10], [18, 4, 11], [18, 11, 1], [18, 11, 2], [18, 11, 4], [18, 11, 5], [18, 11, 9], [18, 11, 10], [18, 11, 11], [17, 0, 7], [17, 1, 7], [17, 2, 7], [17, 5, 7], [17, 6, 7], [17, 8, 7], [17, 9, 7], [17, 10, 7], [17, 12, 7], [17, 14, 7]]
const PUESTOS = [[2, 3], [2, 10], [7, 3], [9, 4], [7, 5], [13, 10], [12, 3], [6, 4], [9, 10]]

var walls: Array[Sprite2D] = []
var player := CharacterBody2D.new()
var anim := AnimatedSprite2D.new()
var facing := "sureste"
var sound := AudioStreamPlayer.new()

func point(x: int, y: int) -> Vector2:
 return $Piso.map_to_local(Vector2i(x,y))

func hit(body: PhysicsBody2D, size: Vector2) -> void:
 var col := CollisionShape2D.new()
 var rect := RectangleShape2D.new()
 rect.size = size
 col.shape = rect
 body.add_child(col)

func _ready() -> void:
 for cell in MAPA:
  $Piso.set_cell(Vector2i(cell[0],cell[1]),0,Vector2i(cell[2]%4,int(cell[2]/4)))
 for item in MUEBLES:
  var id: int = item[0]
  var body := StaticBody2D.new()
  $Mundo.add_child(body)
  body.position = point(item[1],item[2])
  var sprite := Equipment.new()
  sprite.configure(OBJETOS[id])
  sprite.offset.y = -32
  body.add_child(sprite)
  if id >= 16 and id <= 20:
   body.position.y -= 8
   sprite.position.y += 8
   if item[1]>0 and item[2]>0: walls.append(sprite)
  hit(body,Vector2(46,19) if id < 5 or id==21 else Vector2(30,14))
 for i in PERSONAS.size():
  var unit := player if i==0 else CharacterBody2D.new()
  $Mundo.add_child(unit)
  unit.position = point(PUESTOS[i][0],PUESTOS[i][1])
  hit(unit,Vector2(13,7))
  var spr := anim if i==0 else AnimatedSprite2D.new()
  unit.add_child(spr)
  spr.position.y = -20
  spr.sprite_frames = load(BASE+PERSONAS[i]+".tres")
  spr.play(["reposo_sureste","reposo_suroeste","teclear_suroeste","reposo_sureste","reposo_noroeste","reposo_suroeste","usar_noreste","teclear_sureste","reposo_suroeste"][i])
 var cam := Camera2D.new()
 player.add_child(cam)
 cam.zoom = Vector2(2,2)
 add_child(sound)
 sound.stream = load(BASE+"abrir.wav")
 var layer := CanvasLayer.new()
 add_child(layer)
 var label := Label.new()
 label.text = "  CRITICAL SHIFT: TI    /    WASD o flechas · E usar · T teclear  "
 label.position = Vector2(18,18)
 var bg := StyleBoxFlat.new()
 bg.bg_color = Color("202039")
 label.add_theme_stylebox_override("normal",bg)
 layer.add_child(label)

func _physics_process(_delta: float) -> void:
 var v := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 if v == Vector2.ZERO:
  v = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
 var action := "reposo"
 if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_T):
  action = "usar" if Input.is_key_pressed(KEY_E) else "teclear"
  if anim.animation != StringName(action+"_"+facing): sound.play()
  v = Vector2.ZERO
 elif v != Vector2.ZERO:
  facing = ("sur" if v.x+v.y>=0 else "nor")+("este" if v.x>=v.y else "oeste")
  action = "caminar"
 anim.play(action+"_"+facing)
 var old := player.position
 player.velocity = Vector2(v.x-v.y,(v.x+v.y)*0.5)*88
 player.move_and_slide()
 for wall in walls:
  var offset := wall.global_position-player.position
  wall.modulate.a = 0.24 if abs(offset.x)<42 and offset.y>=0 and offset.y<86 else 0.72
 var cell: Vector2i = $Piso.local_to_map(player.position)
 if not Rect2i(0,0,15,12).has_point(cell): player.position = old

