extends Sprite2D
const P=preload("res://scripts/preferencias.gd")

const RATES = {"nexo_mesa":6,"nexo_recepcion":6,"nexo_cafe":8,"nexo_turnos":6,"nexo_copias":8,"ruta_cinta":12,"ruta_bascula":6,"ruta_control":6,"ruta_barrera":6,"ruta_mapa":8,"prisma_mesa":8,"prisma_camara":6,"prisma_foco":6,"prisma_altavoz":12,"prisma_mezcla":12,"prisma_neon":6,"nodo_rack":8,"nodo_fibra":8,"nodo_disco":8,"nodo_noc":8,"nodo_ups":6,"nodo_aire":12,"nodo_baliza":6,"nodo_red":8,"puesto":8,"soporte":8,"recepcion":8,"gerencia":8,"rack":8,"switch":8,"impresora":8,"cafe":8,"router":8}
const ROOT = "res://assets/oficina/"
var speed := 0
var elapsed := 0.0

func configure(asset: String) -> void:
 offset.y = -32
 var sheet := ROOT + "movimiento/" + asset + ".png"
 if RATES.has(asset) and ResourceLoader.exists(sheet):
  texture = load(sheet)
  hframes = 24
  speed = RATES[asset]
 else:
  texture = load(ROOT + asset + ".png")
  set_process(false)

func _ready() -> void:
 if speed > 0:
  var pos: Vector2 = get_parent().position
  elapsed = float(absi(int(pos.x * 7 + pos.y * 3)) % 23) / speed
  frame = int(elapsed * speed) % hframes

func _process(delta: float) -> void:
 if not P.values.motion:return
 if failed:
  alarm.position.y=-105+sin(Time.get_ticks_msec()*0.005)*2
  return
 if speed == 0:
  return
 elapsed = fmod(elapsed + delta, float(hframes) / speed)
 frame = int(elapsed * speed) % hframes


var failed:=false
var alarm:Label

func break_down() -> void:
 failed=true
 set_process(true)
 self_modulate=Color(0.83,0.53,0.52)
 alarm=Label.new()
 alarm.text="!"
 alarm.position=Vector2(9,-105)
 alarm.add_theme_color_override("font_color",Color("ffb74d"))
 alarm.add_theme_color_override("font_outline_color",Color("41132d"))
 alarm.add_theme_constant_override("outline_size",5)
 alarm.z_index=9
 add_child(alarm)

func reject() -> void:
 var t:=create_tween()
 for x in [-3,3,-2,0]:t.tween_property(self,"position:x",float(x),0.055)

func suspend_alarm() -> void:
 failed=false
 alarm.queue_free()
 set_process(speed>0)
 self_modulate=Color.WHITE

func restore() -> void:
 suspend_alarm()
 self_modulate=Color(0.51,1.0,0.68)
 create_tween().tween_property(self,"self_modulate",Color.WHITE,0.7)
 for k in 7:
  var spark:=ColorRect.new()
  spark.size=Vector2(4,4)
  spark.color=Color("83ffcd")
  spark.position=Vector2(0,-48)
  spark.z_index=8
  add_child(spark)
  var t:=spark.create_tween()
  t.tween_property(spark,"position",spark.position+Vector2.from_angle(-PI*k/6.0)*40,0.48)
  t.parallel().tween_property(spark,"modulate:a",0.0,0.48)
  t.tween_callback(spark.queue_free)
