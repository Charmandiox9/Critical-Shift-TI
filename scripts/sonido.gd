extends Node
const BASE="res://assets/oficina/"
const ROOMS=["oficina","anden","estudio","ventilacion"]
var ambience:AudioStreamPlayer
var muted:=false:
 set(value):
  muted=value
  for p in get_children():p.stream_paused=value

func _ready() -> void:
 ambience.bus="Office"
 add_child(ambience)
 ambience.volume_db=-10

func atmosphere(company:int) -> void:
 var wav:AudioStreamWAV=load(BASE+ROOMS[company]+".wav").duplicate()
 wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
 wav.loop_end=int(wav.get_length()*wav.mix_rate)
 ambience.stream=wav
 ambience.play()
 ambience.stream_paused=muted

func cue(key:String,volume:float=0) -> void:
 if muted:return
 var p:=AudioStreamPlayer.new()
 p.bus="Effects"
 add_child(p)
 p.stream=load(BASE+key+".wav")
 p.volume_db=volume
 p.finished.connect(p.queue_free)
 p.play()
