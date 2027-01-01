extends RefCounted
# Contenido de diálogos y ventanas del PC. Cada bloque es una lista que empieza con su tipo:
#   ["say",quién,texto,es_alex]   viñeta de chat
#   ["speech",texto]              lo que dice la persona que tienes enfrente
#   ["title",texto]  ["text",texto]  ["soft",texto]  ["good",texto]  ["bad",texto]
#   ["fact",etiqueta,texto,color] pista
#   ["log",hora,nivel,texto]      línea de registro
#   ["cmd",comando,resultado]     orden de consola y su respuesta
#   ["steps",nombres,actual]      en qué paso va el caso
const UI=preload("res://scripts/interfaz.gd")
const DARK=Color("0b1428")
const SHEETS=["fact","log","cmd"]

static func clear(parent:Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

static func fill(parent:Control,blocks:Array) -> void:
	var sheet:VBoxContainer
	var previous:=""
	for block in blocks:
		var kind:String=block[0]
		# Las pistas, registros y órdenes seguidas comparten una hoja.
		if kind in SHEETS and kind!=previous:sheet=_sheet(parent,8 if kind=="fact" else 6)
		previous=kind
		match kind:
			"say":_bubble(parent,block[1],block[2],block[3])
			"speech":UI.prose(parent,block[1],21)
			"title":UI.prose(parent,block[1],20,UI.WHITE,"bold")
			"text":UI.prose(parent,block[1],17)
			"soft":UI.prose(parent,block[1],16,UI.SOFT)
			"good":_banner(parent,block[1],UI.MINT,UI.Glyph.CHECK)
			"bad":_banner(parent,block[1],UI.RED,UI.Glyph.CANCEL)
			"steps":steps(parent,block[1],block[2])
			"fact":
				var row:=_row(sheet,14)
				var tag:=UI.text(row,block[1],15,block[3],"bold")
				tag.custom_minimum_size.x=118
				tag.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
				UI.prose(row,block[2],17)
			"log":
				var row:=_row(sheet,14)
				UI.text(row,block[1],16,UI.SOFT,"mono")
				var tone:Color={"AVISO":UI.GOLD,"WARN":UI.GOLD,"OK":UI.MINT}.get(block[2],UI.SOFT)
				UI.text(row,block[2],16,tone,"mono").custom_minimum_size.x=58
				UI.prose(row,block[3],16,UI.GOLD if tone==UI.GOLD else UI.WHITE,"mono")
			"cmd":
				UI.prose(sheet,"> "+block[1],17,UI.MINT,"mono")
				UI.prose(sheet,"  "+block[2],17,UI.WHITE,"mono")

static func _row(parent:Control,gap:int) -> HBoxContainer:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",gap)
	parent.add_child(row)
	return row

static func _sheet(parent:Control,gap:int) -> VBoxContainer:
	var panel:=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",UI.card(DARK,14,8,Color("2b3a5c")))
	parent.add_child(panel)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",gap)
	panel.add_child(column)
	return column

static func _bubble(parent:Control,who:String,words:String,mine:bool) -> void:
	var row:=_row(parent,0)
	row.alignment=BoxContainer.ALIGNMENT_END if mine else BoxContainer.ALIGNMENT_BEGIN
	var panel:=PanelContainer.new()
	var style:=UI.card(Color("1b4f52") if mine else Color("263759"),12,12)
	if mine:style.corner_radius_bottom_right=2
	else:style.corner_radius_bottom_left=2
	style.content_margin_top=7
	style.content_margin_bottom=9
	panel.add_theme_stylebox_override("panel",style)
	row.add_child(panel)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",0)
	panel.add_child(column)
	UI.text(column,who,14,UI.MINT if mine else UI.SKY,"bold")
	var line:=UI.prose(column,words,17)
	# El ancho sigue al texto hasta un máximo; después baja de línea.
	line.custom_minimum_size.x=minf(540,ThemeDB.fallback_font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+4)

static func _banner(parent:Control,words:String,color:Color,index:int) -> void:
	var panel:=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",UI.card(Color(color.darkened(0.6),0.55),10,8,Color(color,0.5)))
	parent.add_child(panel)
	var row:=_row(panel,10)
	var icon:=TextureRect.new()
	icon.texture=UI.glyph(index)
	icon.modulate=color
	icon.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(icon)
	UI.prose(row,words,17,color.lightened(0.35))

static func steps(parent:Control,names:Array,at:int) -> HBoxContainer:
	var row:=_row(parent,6)
	for i in names.size():
		if i>0:UI.text(row,"›",18,Color("6f7c9c"))
		var mark:=UI.text(row,("✓ " if i<at else "")+names[i],14,UI.INK if i==at else (UI.MINT if i<at else Color("8a95b0")),"bold")
		mark.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		if i==at:
			var style:=UI.card(UI.MINT,0,5)
			style.content_margin_left=8
			style.content_margin_right=8
			style.content_margin_top=1
			style.content_margin_bottom=1
			mark.add_theme_stylebox_override("normal",style)
	return row

# --- Opciones ---

const LOOKS={"":UI.Glyph.NEXT,"ask":UI.Glyph.CHAT,"done":UI.Glyph.CHECK,"test":UI.Glyph.COMMAND,"pick":UI.Glyph.NOTES,"go":UI.Glyph.NEXT,"patch":UI.Glyph.DAY,"fix":UI.Glyph.SETTINGS,"tool":UI.Glyph.CASE}

# Una opción numerada. La etiqueta de la derecha dice qué cuesta.
static func choice(parent:Control,words:String,fn:Callable,look:="",tag:="") -> Button:
	var b:=Button.new()
	UI.button(b,look=="go",LOOKS[look])
	b.text=words
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.set_meta("choice",true)
	parent.add_child(b)
	var number:=0
	for other in parent.get_children():number+=int(other.has_meta("choice"))
	var side:=HBoxContainer.new()
	side.mouse_filter=Control.MOUSE_FILTER_IGNORE
	side.add_theme_constant_override("separation",8)
	b.add_child(side)
	if tag!="":UI.chip(side,tag,UI.INK if look=="go" else UI.GOLD)
	if number<10:UI.text(side,str(number),14,Color(UI.INK,0.7) if look=="go" else Color("8a95b0"),"bold").size_flags_vertical=Control.SIZE_SHRINK_CENTER
	side.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	side.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	side.offset_right=-14
	# Deja sitio a la etiqueta para que el texto no pase por debajo.
	var room:=side.get_combined_minimum_size().x+26
	for state in ["normal","hover","pressed","disabled"]:
		var frame:StyleBox=b.get_theme_stylebox(state)
		frame.content_margin_left=12
		frame.content_margin_right=room
	if look=="done":b.modulate=Color(1,1,1,0.72)
	b.pressed.connect(fn)
	return b

# Salida secundaria: más chica y sin número.
static func exit(parent:Control,words:String,fn:Callable) -> Button:
	var b:=Button.new()
	UI.button(b)
	b.text=words
	b.custom_minimum_size=Vector2(130,38)
	b.add_theme_font_size_override("font_size",15)
	for state in ["normal","hover","pressed"]:
		var frame:StyleBox=b.get_theme_stylebox(state)
		frame.content_margin_left=16
		frame.content_margin_right=16
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

# Tecla 1 a 9: pulsa esa opción si existe.
static func press(parent:Node,code:int) -> bool:
	var wanted:=code-KEY_1
	if wanted<0 or wanted>8:return false
	for child in parent.get_children():
		if not child.has_meta("choice") or child.is_queued_for_deletion():continue
		if wanted==0:
			if not child.disabled:child.pressed.emit()
			return true
		wanted-=1
	return false

# Foco en lo primero que falta por hacer.
static func focus(parent:Node) -> void:
	var first:Button
	for child in parent.get_children():
		if not child.has_meta("choice"):continue
		if first==null:first=child
		if child.modulate.a==1.0:
			child.grab_focus()
			return
	if first!=null:first.grab_focus()

# Fila que se pulsa entera: barra de color, título, detalle y etiquetas a la derecha.
# chips es una lista de [texto,color]; la primera queda en la propiedad "clock" para actualizarla.
static func entry(parent:Control,fn:Callable,color:Color,title:String,detail:String,chips:Array,active:=false) -> Button:
	var b:=Button.new()
	UI.button(b)
	if active:b.add_theme_stylebox_override("normal",UI.box("selected",5))
	b.custom_minimum_size.y=68 if detail!="" else 46
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(fn)
	parent.add_child(b)
	var row:=_row(b,12)
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left=12
	row.offset_right=-14
	row.offset_top=8
	row.offset_bottom=-11
	var bar:=Panel.new()
	bar.custom_minimum_size.x=5
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("panel",UI.card(color,0,2))
	row.add_child(bar)
	var column:=VBoxContainer.new()
	column.mouse_filter=Control.MOUSE_FILTER_IGNORE
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",0)
	row.add_child(column)
	for line in [[title,17,UI.WHITE,"bold"],[detail,16,UI.SOFT,""]]:
		if line[0]=="":continue
		var label:=UI.text(column,line[0],line[1],line[2],line[3])
		label.clip_text=true
		label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	for item in chips:
		var mark:=UI.chip(row,item[0],item[1])
		if not b.has_meta("clock"):b.set_meta("clock",mark)
	return b
