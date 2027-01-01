extends RefCounted

const MINT=Color("72f0cd")
const WHITE=Color("f3f6ff")
const INK=Color("0b2131")
const SHEET=preload("res://assets/ui/glyphs.svg")
const BOOT=preload("res://assets/ui/boot.svg")
const TRACES=preload("res://assets/ui/traces.svg")
const FRAMES={
 "screen":preload("res://assets/ui/screen.svg"),
 "key":preload("res://assets/ui/key.svg"),
 "active":preload("res://assets/ui/active.svg"),
 "hover":preload("res://assets/ui/hover.svg"),
 "selected":preload("res://assets/ui/selected.svg"),
 "slot":preload("res://assets/ui/slot.svg")
}
enum Glyph {PLAY,PLUS,SETTINGS,EXIT,SOUND,MONITOR,WINDOW,KEYS,CHECK,CANCEL,CHAT,NOTES,CASE,PAUSE,COMMAND,NEXT,DAY,SAVE,MAP,INFO}

static func glyph(index:int) -> AtlasTexture:
 var icon:=AtlasTexture.new()
 icon.atlas=SHEET
 icon.region=Rect2(index*24,0,24,24)
 icon.filter_clip=true
 return icon

static func box(kind:String,pad:=10) -> StyleBoxTexture:
 var frame:=StyleBoxTexture.new()
 frame.texture=FRAMES[kind]
 frame.set_texture_margin_all(11)
 frame.set_content_margin_all(pad)
 frame.content_margin_bottom=pad+3
 return frame

static func solid(color:Color,pad:=0) -> StyleBoxFlat:
 var style:=StyleBoxFlat.new()
 style.bg_color=color
 style.set_content_margin_all(pad)
 return style

static func button(b:Button,accent:=false,index:=-1) -> void:
 b.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 b.custom_minimum_size.y=44
 b.add_theme_font_size_override("font_size",17)
 b.add_theme_constant_override("h_separation",10)
 b.add_theme_stylebox_override("normal",box("active" if accent else "key",5))
 b.add_theme_stylebox_override("hover",box("hover",5))
 b.add_theme_stylebox_override("pressed",box("selected",5))
 b.add_theme_stylebox_override("disabled",box("slot",5))
 var focus:=solid(Color.TRANSPARENT)
 focus.set_border_width_all(2)
 focus.border_color=Color("ffd17b")
 focus.set_corner_radius_all(7)
 b.add_theme_stylebox_override("focus",focus)
 for state in ["","focus_","hover_","pressed_","disabled_"]:
  var color:=WHITE
  if state=="disabled_":color=Color("a9b5ce")
  elif accent and state in ["","focus_"]:color=INK
  b.add_theme_color_override("font_"+state+"color",color)
  if index>=0:b.add_theme_color_override("icon_"+("normal_" if state=="" else state)+"color",color)
 if index>=0:
  b.icon=glyph(index)
  b.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT

static func heading(parent:Node,index:int,title:String) -> HBoxContainer:
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",12)
 var badge:=TextureRect.new()
 badge.texture=glyph(index)
 badge.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
 badge.modulate=MINT
 row.add_child(badge)
 var caption:=Label.new()
 caption.text=title
 caption.add_theme_color_override("font_color",MINT)
 caption.add_theme_font_size_override("font_size",18)
 row.add_child(caption)
 parent.add_child(row)
 return row

static func traces(parent:Control) -> void:
 var bg:=TextureRect.new()
 bg.texture=TRACES
 bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
 parent.add_child(bg)
