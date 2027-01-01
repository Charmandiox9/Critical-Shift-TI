extends RefCounted
static var path:="user://settings.cfg"
const EN=preload("res://scripts/english.gd")
const DEFAULT=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_SHIFT,KEY_E,KEY_F1,KEY_F2,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_M]
const ZOOMS=[1.3,1.7,2.0,2.5]
const SIZES=[Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]
static var values={"en":false,"master":85,"fx":80,"ambient":65,"mute":false,"full":false,"size":1,"sync":true,"fps":60,"zoom":1.7,"motion":true,"view":1,"look":1.0,"rich":true,"keys":DEFAULT.duplicate()}
static var fresh:=false
static var has_mute:=false

static func upgrade_keys(saved:Array) -> Array:
 if saved.size()!=DEFAULT.size()-1:return saved
 for code in [KEY_M,KEY_N,KEY_B,KEY_V]:
  if code not in saved:return saved+[code]
 return saved

static func init_settings() -> void:
 var cfg:=ConfigFile.new()
 if cfg.load(path)==OK:
  has_mute=cfg.has_section_key("game","mute")
  for k in values:
   values[k]=cfg.get_value("game",k,values[k])
 # Las partidas anteriores no tenían tecla de mapa: se agrega sin perder las demás.
 if values["keys"] is Array:values["keys"]=upgrade_keys(values["keys"])
 if not values["keys"] is Array or values["keys"].size()!=DEFAULT.size():values["keys"]=DEFAULT.duplicate()
 values["view"]=clampi(int(values["view"]),0,2)
 # La vista se guardaba antes como sí o no.
 if cfg.has_section_key("game","view3d") and not cfg.has_section_key("game","view"):values["view"]=int(cfg.get_value("game","view3d"))
 values["size"]=clampi(int(values["size"]),0,SIZES.size()-1)
 for bus in ["Effects","Office"]:
  if AudioServer.get_bus_index(bus)<0:
   AudioServer.add_bus()
   AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
 apply(true)

static func embedded() -> bool:
 return Engine.is_embedded_in_editor()

static func audio() -> void:
 for pair in [["Master","master"],["Effects","fx"],["Office","ambient"]]:
  var idx:=AudioServer.get_bus_index(pair[0])
  if idx<0:continue
  var volume:=clampf(float(values[pair[1]])/100.0,0.0,1.0)
  AudioServer.set_bus_mute(idx,volume==0 or (idx==0 and values.mute))
  AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(0.001,volume)))

static func apply(display:=false) -> void:
 audio()
 Engine.max_fps=values.fps
 if DisplayServer.get_name()=="headless":return
 if display and not embedded():
  if values.full:
   DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
  else:
   DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
   var screen:=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
   var target:Vector2i=SIZES[values["size"]]
   var factor:=minf(1.0,minf(screen.size.x/float(target.x),(screen.size.y-50)/float(target.y)))
   target=Vector2i(Vector2(target)*factor)
   DisplayServer.window_set_size(target)
   DisplayServer.window_set_position(screen.get_center()-target/2)
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if values.sync else DisplayServer.VSYNC_DISABLED)

static func persist() -> bool:
 var cfg:=ConfigFile.new()
 for k in values:cfg.set_value("game",k,values[k])
 if cfg.save(path)!=OK:return false
 has_mute=true
 return true

static func key(i:int) -> String:
 return OS.get_keycode_string(values["keys"][i])

static func held(i:int) -> bool:
 return Input.is_key_pressed(values["keys"][i])

static func t(s:String) -> String:
 var text:String=EN.TEXT.get(s,s) if values.en else s
 if "{" in text:
  for i in values["keys"].size():text=text.replace("{"+str(i)+"}",key(i))
 return text

static func row(data:Array) -> Array:
 return data.map(func(s):return t(s))
