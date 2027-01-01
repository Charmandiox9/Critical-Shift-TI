extends Control

# Pixel skyline drawn on a 320 x 180 grid. The palette changes with the site.
const P=preload("res://scripts/preferencias.gd")
const COLORS=[
 ["0d1332","293469","98669c","ffac89"],
 ["121b39","314578","c66070","ffbf74"],
 ["171338","4a3278","bd629f","ffbb88"],
 ["09152d","123f60","318698","a0fadc"]]
var palette:=0
var night:=false
var rng:=RandomNumberGenerator.new()
var elapsed:=0.0
var lights:Control

func setup(parent:Control,scheme:int,dark:=false) -> void:
 palette=scheme
 night=dark
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 parent.add_child(self)
 size=Vector2(320,180)
 scale=Vector2(4,4)
 lights=Control.new()
 lights.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(lights)
 lights.draw.connect(blink)
 set_process(P.values.motion)

func _process(delta:float) -> void:
 elapsed+=delta
 lights.queue_redraw()

func blink() -> void:
 var x:=int(fmod(elapsed*8,380))-30
 lights.draw_rect(Rect2(x,27,2,1),Color("ffcf99"))
 lights.draw_rect(Rect2(x-6,27,5,1),Color("ffd9bd88"))
 for pos in [Vector2(13,70),Vector2(292,54),Vector2(263,86)]:
  lights.draw_rect(Rect2(pos.x,pos.y,1,1),Color(1.0,0.38,0.43,0.6+0.4*sin(elapsed*3.3+pos.x)))

func pixel(x:int,y:int,w:int,h:int,c:Color) -> void:
 draw_rect(Rect2(x,y,w,h),c)

func tower(x:int,y:int,w:int,base:Color,lit:Color) -> void:
 pixel(x,y,w,150-y,base)
 pixel(x,y,2,150-y,base.lightened(0.05))
 pixel(x+3,y-2,w-6,2,base)
 for floor_y in range(y+3,147,5):
  for win in range(x+3,x+w-2,4):
   var c:=base.lightened(0.08)
   if rng.randf()<0.33:c=lit if rng.randf()<0.5 else Color("65cbe2")
   pixel(win,floor_y,2,2,c)

func _draw() -> void:
 rng.seed=791+palette
 var tones:Array=COLORS[palette]
 for y in 150:
  var stop:=minf(y/43.0,2.99)
  pixel(0,y,320,1,Color(tones[int(stop)]).lerp(Color(tones[int(stop)+1]),fmod(stop,1.0)))
 for i in 110:
  var x:=rng.randi_range(0,319)
  var y:=rng.randi_range(1,75)
  pixel(x,y,1,1,Color("cde3fd88"))
  if i%12==0:
   pixel(x-1,y,3,1,Color("dfedff"))
   pixel(x,y-1,1,3,Color("dfedff"))
 for y in range(-13,14):
  var d:=roundi(sqrt(175-y*y))
  pixel(279-d,25+y,2*d,1,Color("ffebc0") if y<4 else Color("ffc5a3"))
 for i in 20:
  var x:=rng.randi_range(-20,310)
  var y:=rng.randi_range(31,91)
  pixel(x,y,rng.randi_range(11,45),2,Color("fac0de2c"))
  pixel(x+9,y-2,11,2,Color("fac0de2c"))
 for i in 54:
  pixel(i*6,rng.randi_range(92,124),8,60,Color(tones[1]).lightened(0.09))
 for i in 22:
  tower(i*15,rng.randi_range(97,128),15,Color("24294b"),Color("ffbb88"))
 for data in [[13,70,14],[292,54,19],[263,86,16]]:
  var x:int=data[0]
  var y:int=data[1]
  pixel(x,y,1,16,Color("151d39"))
  pixel(x-2,y+8,5,7,Color("151d39"))
  tower(x-data[2]/2,y+14,data[2],Color("141c3a"),Color("ffb880"))
 for i in 14:
  tower(i*25,rng.randi_range(116,139),25,Color("111931"),Color("ffd08a"))
 pixel(0,150,320,30,Color("101933"))
 for i in 350:
  var y:=rng.randi_range(151,179)
  var x:=rng.randi_range(0,319)
  var glow:=Color("ffb9a25e") if abs(x-279)<14 else Color("78bce63a")
  pixel(x,y,rng.randi_range(1,7),1,glow)
 if night:pixel(0,0,320,180,Color("080e28a6"))
