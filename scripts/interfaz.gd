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

# --- Texto ---
const SOFT=Color("b4c4df")
const GOLD=Color("ffd17b")
const RED=Color("ff9e97")
const SKY=Color("b9d0ff")
static var _fonts:={}

# "bold" para títulos y nombres, "mono" para comandos y registros.
static func font(kind:String) -> Font:
 if not _fonts.has(kind):
  if kind=="mono":
   var mono:=SystemFont.new()
   mono.font_names=PackedStringArray(["Cascadia Mono","Consolas","DejaVu Sans Mono","Courier New","monospace"])
   _fonts[kind]=mono
  else:
   var bold:=FontVariation.new()
   bold.base_font=ThemeDB.fallback_font
   bold.variation_embolden=0.75
   _fonts[kind]=bold
 return _fonts[kind]

static func text(parent:Node,s:String,px:=17,color:=WHITE,kind:="") -> Label:
 var label:=Label.new()
 label.text=s
 label.add_theme_font_size_override("font_size",px)
 label.add_theme_color_override("font_color",color)
 if kind!="":label.add_theme_font_override("font",font(kind))
 parent.add_child(label)
 return label

# Igual que text, pero ocupa el ancho disponible y baja de línea.
static func prose(parent:Node,s:String,px:=17,color:=WHITE,kind:="") -> Label:
 var label:=text(parent,s,px,color,kind)
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 return label

static func card(color:Color,pad:=12,radius:=8,border:=Color.TRANSPARENT) -> StyleBoxFlat:
 var style:=solid(color,pad)
 style.set_corner_radius_all(radius)
 if border.a>0:
  style.set_border_width_all(1)
  style.border_color=border
 return style

# Etiqueta corta de color: prioridad, costo, estado.
static func chip(parent:Node,s:String,color:Color,px:=14) -> Label:
 var label:=text(parent,s,px,color,"bold")
 label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 tint(label,color)
 return label

static func tint(label:Label,color:Color) -> void:
 if label.has_meta("tint") and label.get_meta("tint")==color:return
 label.set_meta("tint",color)
 label.add_theme_color_override("font_color",color)
 var style:=card(Color(color.darkened(0.55),0.5),0,5,Color(color,0.35))
 style.content_margin_left=8
 style.content_margin_right=8
 style.content_margin_top=2
 style.content_margin_bottom=2
 label.add_theme_stylebox_override("normal",style)

# Aparición breve. Sin animación ambiental queda fija.
static func appear(node:Control,grow:=false) -> void:
 if not preload("res://scripts/preferencias.gd").values.motion:return
 node.modulate.a=0
 var tween:=node.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
 tween.tween_property(node,"modulate:a",1.0,0.14)
 if grow:
  node.pivot_offset=node.size/2
  node.scale=Vector2(0.97,0.97)
  tween.tween_property(node,"scale",Vector2.ONE,0.16)

# Listas desplegables, avisos emergentes y barras con el mismo aspecto que el resto.
static func dress() -> void:
 var theme:=ThemeDB.get_default_theme()
 var sheet:=card(Color("141d34"),8,8,Color("526587"))
 theme.set_stylebox("panel","PopupMenu",sheet)
 theme.set_stylebox("hover","PopupMenu",card(Color("1f5a58"),4,5))
 theme.set_font_size("font_size","PopupMenu",17)
 theme.set_color("font_color","PopupMenu",WHITE)
 theme.set_color("font_hover_color","PopupMenu",MINT)
 theme.set_constant("v_separation","PopupMenu",10)
 theme.set_stylebox("panel","TooltipPanel",card(Color("0d1528"),8,6,Color("526587")))
 theme.set_font_size("font_size","TooltipLabel",15)
 theme.set_color("font_color","TooltipLabel",WHITE)
 for state in ["grabber","grabber_highlight","grabber_pressed"]:
  theme.set_stylebox(state,"VScrollBar",card(Color("526587") if state=="grabber" else MINT,4,4))
 theme.set_stylebox("scroll","VScrollBar",card(Color("0d152880"),4,4))
