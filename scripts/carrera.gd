extends "res://scripts/oficina_iso.gd"
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")

const TOOLS = ["mouse","teclado","destornillador","cable","probador","usb","manual"]
const START = [1,1,2,2,3,4,5]
const BAG=3
const TEST_SECONDS=30
const PATCH_SECONDS=10
const RETURN_CHANCE=0.6
const PENALTY=" −5"
const Tickets = preload("res://scripts/misiones.gd")
const Ambience = preload("res://scripts/sonido.gd")
var music := Ambience.new()
var queue:Array=[]
var shift:=preload("res://scripts/turno.gd").new()
var notice:=Label.new()
var notice_seconds:=0.0
var deadline_label:=Label.new()
var gear:Dictionary={}
var obstructions:Array[Sprite2D]=[]
var fault:Equipment
var symptom := ""
const Guide = preload("res://scripts/diagnostico.gd")
enum Step { CONTACT, TEST, FIX }
var phase := Step.CONTACT
var remote := false
var destination := 0
var reporter := 1
const RemoteDesk = preload("res://scripts/remoto.gd")
var desk := RemoteDesk.new()
var desktop:=preload("res://scripts/escritorio.gd").new()
var acknowledged:=0
var pc_button:=Button.new()
var incident := -1
var cause := 0
var guess := 0
var questions := 0
var tested:Array=[]
var voice:Array=[]
var conclusion:=""

func reset_inquiry() -> void:
 desk.logs_seen=false
 desk.typing=false
 incident=-1
 questions=0
 tested.clear()
 conclusion=""
 phase=Step.CONTACT

var ticket_id := -1
var workstation := Vector2.ZERO
var broken := Vector2.ZERO
var people:Dictionary={}
var guest:AnimatedSprite2D
var previous_position:=Vector2.ZERO
var stage_text := ""
var foot_timer:=0.0
var alternate:=false
var last_area:=-1
var muted:=false
var toggle:=Button.new()


const FIRMS = preload("res://assets/oficina/sedes.gd").FIRMS
const COMMANDS = preload("res://scripts/empresas.gd").COMMANDS
var command := -1
var terminal:=ColorRect.new()
var actions:=VBoxContainer.new()
var caption:=Label.new()
var avatar:=TextureRect.new()
var history:=ScrollContainer.new()
var contract:=ColorRect.new()
var contract_title:Label
var status:=Label.new()
var terminal_open := false
var studying := false
var prompt := LineEdit.new()
var feedback:=RichTextLabel.new()
const SAVE = "user://carrera_1.json"
var day := 1
var company := 0
var salary := 850000
var mistakes := 0
var closed := 0
var cycle := 0
var selected := 0
var bag:Array=[0,1]
var bag_label:=Label.new()
var rebound:Array=[]
var last_note:=""
var note_seconds:=0.0
var reviewing := false
var jobs:=preload("res://scripts/ofertas.gd").new()
var performance:=preload("res://scripts/informe.gd").new()
var hud := Label.new()
var note := Label.new()
var choices := VBoxContainer.new()
var kit_panel := HBoxContainer.new()

var world := Node2D.new()
var marker := Label.new()
var mini := GridContainer.new()
var origin := Vector2.ZERO
var mission := 0
var tool := 0
var cooldown := 0.0

func tx(es:String,en:String) -> String:
 return en if P.values.en else es

func total() -> int:
 return 3 if queue.is_empty() else queue.size()

func staff(room:int) -> int:
 return FIRMS[company].staff[room]

# Quien trabaja en la sala. Si no hay nadie, atiende la persona de la sala 1, abierta desde el día 1.
func requester(key:int) -> int:
 var room:int=Tickets.CASES[key][0]
 if staff(room)>0:return staff(room)
 return 1+((room+company*3+key)%8) if key in Guide.REMOTE else staff(1)

func unlocked(i:int) -> bool:
 return cycle>0 or day>=START[i]

func title(i:int) -> String:
 return P.t(FIRMS[company].rooms[i])

func center(i:int) -> Vector2i:
 var f:Dictionary=FIRMS[company]
 var index:int=f.slots.find(i)
 var half:=int(f.size_cells/2)
 return Vector2i(index%f.width,int(index/f.width))*int(f.size_cells)+Vector2i(half,half)

func zone(c:Vector2i) -> int:
 var f:Dictionary=FIRMS[company]
 if not Rect2i(0,0,f.width*f.size_cells,f.height*f.size_cells).has_point(c):return -1
 return f.slots[int(c.x/f.size_cells)+f.width*int(c.y/f.size_cells)]

func corridor(c:Vector2i) -> bool:
 var side:int=FIRMS[company].size_cells
 return c.x%side in [0,side-1] or c.y%side in [0,side-1]

func inside(c:Vector2i) -> bool:
 var room:=zone(c)
 return room>=0 and (corridor(c) or FIRMS[company].days[room]<=day)

func load_shift() -> void:
 if FileAccess.file_exists(SAVE):
  var state = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
  restore_state(state)

func restore_state(state:Variant) -> void:
  if state is Array and state.size()>=8:
   day=int(state[0])
   company=int(state[1])
   salary=int(state[2])
   mistakes=int(state[3])
   closed=int(state[4])
   cycle=int(state[5])
   reviewing=bool(state[6])
   performance.restore(state[19] if state.size()>19 else null)
   var all:int=maxi(3,state[8].size()) if state.size()>8 and state[8] is Array else 3
   performance.pending=reviewing and closed==all and performance.pending
   jobs.letters.clear()
   if reviewing and day==5 and closed==all:
    jobs.prepare(self,state[20] if state.size()>20 and state[20] is Dictionary else {})
   selected=int(state[7])
   restore_bag(state[21] if state.size()>21 else null)
   if state.size()>=9:
    var stored:Array=state[8].map(func(n):return int(n))
    # Un caso reabierto pertenece al día anterior.
    var slot:=company*5+day-1
    var sorted:=stored.filter(func(n):return int(n/5)==slot)
    sorted.sort()
    var extra:=stored.filter(func(n):return int(n/5)!=slot)
    if (extra.is_empty() or (extra.size()==1 and day>1 and int(extra[0]/5)==slot-1)) and sorted in Tickets.PICKS[company*5+day-1]:queue=stored
   if state.size()>9 and not P.has_mute:
    P.values.mute=bool(state[9])
    P.audio()
   muted=P.values.mute
   acknowledged=int(state[17])&15 if state.size()>17 else 0
   shift.restore(queue,closed,state[18] if state.size()>18 else null)
   reset_inquiry()
   if state.size()>=16 and closed<total() and not queue.is_empty():
    var key:int=int(state[11])
    if key==queue[closed]:
     var is_remote:=RemoteDesk.CASES.has(key)
     var options:Array=RemoteDesk.CASES[key] if is_remote else Guide.CAUSES[key]
     if int(state[12]) in options and int(state[13]) in options:
      incident=key
      cause=int(state[12])
      guess=int(state[13])
      questions=int(state[14])
      for entry in state[15]:
       if int(entry) in options and int(entry) not in tested:tested.append(int(entry))
      phase=clampi(int(state[10]),0,2)
      if is_remote:
       desk.logs_seen=state.size()>16 and bool(state[16]) and questions!=0
       if not desk.logs_seen:
        phase=Step.CONTACT
        tested.clear()

func restore_bag(stored:Variant) -> void:
 bag.clear()
 if stored is Array:
  for n in stored:
   if int(n) in range(TOOLS.size()) and unlocked(int(n)) and int(n) not in bag and bag.size()<BAG:bag.append(int(n))
 else:
  # Partidas anteriores a la mochila: la herramienta en la mano y las primeras disponibles.
  if selected in range(TOOLS.size()):bag.append(selected)
  for i in TOOLS.size():
   if unlocked(i) and i not in bag and bag.size()<BAG:bag.append(i)
 if bag.is_empty():bag=[0]
 if selected not in bag:selected=bag[0]

func _ready() -> void:
 if not P.fresh:load_shift()
 P.fresh=false
 $Mundo.add_child(player)
 hit(player,Vector2(12,6))
 player.add_child(anim)
 anim.position.y=-20
 anim.sprite_frames=load(BASE+"alex_ti.tres")
 var camera := Camera2D.new()
 player.add_child(camera)
 camera.zoom=Vector2.ONE*P.values.zoom
 music.ambience=sound
 add_child(music)
 muted=P.values.mute
 music.muted=muted
 var layer := CanvasLayer.new()
 add_child(layer)
 for ui in [status,hud,note,kit_panel,mini]:layer.add_child(ui)
 UI.button(toggle,false,UI.Glyph.SOUND)
 toggle.custom_minimum_size.x=196
 status.position=Vector2(18,14)
 status.add_theme_stylebox_override("normal",UI.box("selected",9))
 status.add_theme_color_override("font_color",UI.MINT)
 status.custom_minimum_size.x=560
 layer.add_child(toggle)
 toggle.position=Vector2(1066,636)
 toggle.pressed.connect(toggle_sound)
 layer.add_child(bag_label)
 bag_label.position=Vector2(1066,601)
 bag_label.add_theme_font_size_override("font_size",16)
 bag_label.add_theme_color_override("font_color",UI.MINT)
 bag_label.add_theme_stylebox_override("normal",UI.solid(Color("141d34f7"),5))
 hud.custom_minimum_size.x=560
 hud.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 hud.position=Vector2(18,59)
 note.position=Vector2(18,543)
 kit_panel.add_theme_constant_override("separation",6)
 kit_panel.position=Vector2(18,610)
 for label in [hud,note,marker]:
  label.add_theme_stylebox_override("normal",UI.box("screen",9))
  label.add_theme_font_size_override("font_size",17)
 marker.add_theme_color_override("font_color",UI.INK)
 marker.add_theme_stylebox_override("normal",UI.box("active",6))
 for i in TOOLS.size():
  var b := Button.new()
  UI.button(b)
  b.add_theme_font_size_override("font_size",15)
  b.clip_text=true
  b.icon=load(BASE+"icono_"+TOOLS[i]+".png")
  b.expand_icon=true
  b.custom_minimum_size=Vector2(142,92)
  b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
  b.pressed.connect(select_tool.bind(i))
  kit_panel.add_child(b)
 add_child(marker)
 marker.z_index=10
 marker.text=" "+P.key(5)+" "
 marker.scale=Vector2(0.7,0.7)
 note.custom_minimum_size.x=1244
 note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 note.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var offers:=window_body(layer,contract)
 contract_title=UI.heading(offers,UI.Glyph.CASE,"").get_child(1)
 offers.add_child(choices)
 contract.hide()
 choices.hide()
 var stack:=window_body(layer,terminal)
 var header:=HBoxContainer.new()
 header.add_theme_constant_override("separation",14)
 avatar.custom_minimum_size=Vector2(54,54)
 avatar.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 avatar.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 avatar.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 header.add_child(avatar)
 caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 caption.add_theme_color_override("font_color",UI.MINT)
 caption.add_theme_font_size_override("font_size",19)
 header.add_child(caption)
 var exit:=Button.new()
 UI.button(exit,false,UI.Glyph.CANCEL)
 exit.text="Esc"
 exit.custom_minimum_size.x=94
 exit.pressed.connect(close_terminal)
 header.add_child(exit)
 stack.add_child(header)
 history.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 history.custom_minimum_size.y=96
 stack.add_child(history)
 feedback.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 feedback.fit_content=true
 feedback.scroll_active=false
 feedback.bbcode_enabled=true
 feedback.mouse_filter=Control.MOUSE_FILTER_IGNORE
 feedback.add_theme_font_size_override("normal_font_size",17)
 feedback.add_theme_stylebox_override("normal",UI.solid(Color("0b1426"),14))
 feedback.add_theme_constant_override("line_spacing",4)
 feedback.resized.connect(func():history.custom_minimum_size.y=clampf(feedback.size.y,96,384))
 history.add_child(feedback)
 prompt.add_theme_stylebox_override("normal",UI.box("selected"))
 prompt.add_theme_color_override("font_color",UI.MINT)
 prompt.add_theme_color_override("font_placeholder_color",Color("c4ebe4"))
 prompt.add_theme_font_size_override("font_size",18)
 stack.add_child(prompt)
 stack.add_child(actions)
 prompt.text_submitted.connect(submit)
 layer.add_child(pc_button)
 UI.button(pc_button,false,UI.Glyph.MONITOR)
 pc_button.position=Vector2(580,478)
 pc_button.custom_minimum_size.x=180
 pc_button.pressed.connect(use_pc)
 pc_button.hide()
 layer.add_child(desktop)
 desktop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 desktop.hide()
 layer.add_child(deadline_label)
 deadline_label.position=Vector2(18,191)
 deadline_label.add_theme_stylebox_override("normal",UI.box("screen",9))
 deadline_label.add_theme_font_size_override("font_size",15)
 layer.move_child(deadline_label,0)
 layer.add_child(notice)
 notice.mouse_filter=Control.MOUSE_FILTER_IGNORE
 notice.add_theme_stylebox_override("normal",UI.box("screen",14))
 notice.add_theme_font_size_override("font_size",17)
 notice.position=Vector2(862,445)
 notice.custom_minimum_size.x=397
 notice.hide()
 build()
 music.cue("inicio")
 if reviewing: review()

func window_body(layer:CanvasLayer,shade:ColorRect) -> VBoxContainer:
 layer.add_child(shade)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 shade.color=Color("050c1bb0")
 shade.hide()
 var center_box:=CenterContainer.new()
 shade.add_child(center_box)
 center_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var window:=PanelContainer.new()
 window.custom_minimum_size.x=916
 window.add_theme_stylebox_override("panel",UI.box("screen",20))
 center_box.add_child(window)
 var body:=VBoxContainer.new()
 body.add_theme_constant_override("separation",10)
 window.add_child(body)
 return body

func snapshot() -> Array:
 return [day,company,salary,mistakes,closed,cycle,reviewing,selected,queue.duplicate(),muted,phase,incident,cause,guess,questions,tested.duplicate(),desk.logs_seen,acknowledged,shift.snapshot(),performance.snapshot(),jobs.letters.duplicate(true),bag.duplicate()]

func save() -> void:
 var f := FileAccess.open(SAVE,FileAccess.WRITE)
 if f: f.store_string(JSON.stringify(snapshot()))

func prop(i:int,c:Vector2i) -> void:
 var body := StaticBody2D.new()
 world.add_child(body)
 body.position=$Piso.map_to_local(c)
 var s := Equipment.new()
 var asset:String=OBJETOS[i] if i<OBJETOS.size() else FIRMS[company].exclusive[i-OBJETOS.size()]
 s.configure(asset)
 body.add_child(s)
 gear[c]=s
 hit(body,Vector2(34,14))
 if i in [17,18,19,20]: walls.append(s)
 else:obstructions.append(s)

func toggle_sound() -> void:
 muted=not muted
 P.values.mute=muted
 P.audio()
 P.persist()
 music.muted=muted
 toggle.text=P.t("Activar sonido") if muted else P.t("Silenciar")
 music.cue("abrir")
 save()

func build() -> void:
 toggle.text=P.t("Activar sonido") if muted else P.t("Silenciar")
 fault=null
 gear.clear()
 obstructions.clear()
 people.clear()
 guest=null
 last_area=-1
 music.atmosphere(company)
 if queue.is_empty():
  acknowledged=0
  queue=Tickets.roll(company,day)
  if not rebound.is_empty():queue.push_front(rebound[0])
  shift.begin(queue,closed)
  if not rebound.is_empty():
   # Conserva la causa: lo que Alex averiguó ayer sigue sirviendo.
   var again:=shift.record(rebound[0])
   again.returned=true
   again.data=[Step.CONTACT,rebound[0],rebound[1],rebound[2],0,[],false]
   rebound=[]
  notice.hide()
  save()
 elif queue.any(func(key):return not shift.cases.has(str(key))):
  shift.begin(queue,closed,true)
 if world.is_inside_tree():
  $Mundo.remove_child(world)
  world.queue_free()
  world=Node2D.new()
 world.y_sort_enabled=true
 $Mundo.add_child(world)
 walls.clear()
 $Piso.clear()
 var f:Dictionary=FIRMS[company]
 var half:=int(f.size_cells/2)
 mini.columns=f.width
 mini.position=Vector2(1260-112*f.width,14)
 mini.add_theme_constant_override("h_separation",2)
 mini.add_theme_constant_override("v_separation",2)
 for old in mini.get_children():
  mini.remove_child(old)
  old.queue_free()
 for id in f.slots:
  var cell:=Label.new()
  cell.custom_minimum_size=Vector2(110,31)
  if id>=0:cell.add_theme_stylebox_override("normal",UI.solid(Color("141d34f7"),2))
  cell.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  cell.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  cell.add_theme_font_size_override("font_size",13)
  cell.add_theme_color_override("font_outline_color",Color("161929"))
  cell.add_theme_constant_override("outline_size",1)
  mini.add_child(cell)
 for x in f.width*f.size_cells:
  for y in f.height*f.size_cells:
   var pos:=Vector2i(x,y)
   var id:=zone(pos)
   if id<0:continue
   var tile:int=4 if corridor(pos) else (f.floor[id] if inside(pos) else 3)
   $Piso.set_cell(pos,0,Vector2i(tile%4,int(tile/4)))
 for i in f.rooms.size():
  var c := center(i)
  var sign := Label.new()
  world.add_child(sign)
  sign.position=$Piso.map_to_local(c)+Vector2(-62,-120)
  sign.z_index=3
  sign.text=title(i) if day>=FIRMS[company].days[i] else P.t("Día %d · %s")%[FIRMS[company].days[i],title(i)]
  sign.add_theme_color_override("font_outline_color",Color("141526"))
  sign.add_theme_constant_override("outline_size",5)
  for k in range(1-half,half):
   if k in [-1,0]: continue
   prop(19 if company in [0,2] and k>0 else 17,c+Vector2i(k,1-half))
   prop(20 if company==2 and k<0 else 18,c+Vector2i(1-half,k))
  if day<FIRMS[company].days[i]:
   prop(16,c)
   continue
  var ids:Array=FIRMS[company].items[i]
  for j in ids.size():
   prop(ids[j],c+Vector2i(f.offsets[j][0],f.offsets[j][1]))
  if i==0:
   var desk_offset:Array=f.offsets[0]
   workstation=$Piso.map_to_local(c+Vector2i(desk_offset[0],desk_offset[1]))
  if staff(i)>0:
   var npc := AnimatedSprite2D.new()
   world.add_child(npc)
   people[staff(i)]=npc
   npc.position=$Piso.map_to_local(c+Vector2i(1,-2))-Vector2(0,20)
   npc.sprite_frames=load(BASE+PERSONAS[staff(i)]+".tres")
   npc.play("reposo_suroeste")
 player.position=$Piso.map_to_local(center(0))
 update_job()
 if closed==0 and shift.elapsed==0 and ticket_id>=0:notify_ticket(ticket_id,tx("Volvió la falla de ayer","Yesterday's issue is back") if shift.record(ticket_id).get("returned",false) else tx("Nuevo ticket","New ticket"))

func select_tool(i:int) -> void:
 if terminal_open or reviewing or not unlocked(i):return
 if i not in bag:
  if zone($Piso.local_to_map(player.position))!=0:
   music.cue("error",-6)
   note.text=tx("%s está en Soporte TI. Vuelve para cambiar la mochila.","%s is in IT Support. Go back to swap your backpack.")%P.t(TOOLS[i]).capitalize()
   return
  if bag.size()<BAG:
   bag.append(i)
   note.text=tx("Guardaste %s en la mochila.","Packed: %s.")%P.t(TOOLS[i])
  else:
   var slot:=maxi(0,bag.find(selected))
   note.text=tx("Dejaste %s y guardaste %s.","Left %s, packed %s.")%[P.t(TOOLS[bag[slot]]),P.t(TOOLS[i])]
   bag[slot]=i
 selected=i
 music.cue("kit")
 update_kit()
 save()

func update_kit() -> void:
 bag_label.text=tx("Mochila  %d / %d","Backpack  %d / %d")%[bag.size(),BAG]
 for i in TOOLS.size():
  var b:Button=kit_panel.get_child(i)
  b.disabled=not unlocked(i) or reviewing
  b.add_theme_color_override("icon_normal_color",Color.WHITE if i in bag else Color(1,1,1,0.4))
  b.text=P.t("Día %d")%START[i] if not unlocked(i) else "%s %s"%[P.key(8+i),P.t(TOOLS[i])]
  b.add_theme_stylebox_override("normal",UI.box("selected" if selected==i else ("key" if i in bag else "slot"),5))
  b.add_theme_color_override("font_color",UI.MINT if selected==i else (UI.WHITE if i in bag else Color("a9b5ce")))
  b.tooltip_text=b.text if i in bag or not unlocked(i) else b.text+tx(" · en Soporte TI"," · in IT Support")

func update_job() -> void:
 if is_instance_valid(guest):
  guest.position=previous_position
  guest=null
 fault=null
 remote=false
 ticket_id=-1
 stage_text=P.t("Cerrar jornada en TI")
 mission=0
 command=-1
 tool=0
 symptom=""
 origin=$Piso.map_to_local(center(0))
 if waiting():
  stage_text="Waiting for requests · Alex’s PC" if P.values.en else "En espera de solicitudes · PC de Alex"
 elif closed<total():
  ticket_id=queue[closed]
  resume_inquiry(ticket_id)
  var ticket:Array=Tickets.CASES[ticket_id]
  mission=ticket[0]
  var offset:Array=FIRMS[company].offsets[ticket[1]]
  var cell:=center(mission)+Vector2i(offset[0],offset[1])
  fault=gear[cell]
  fault.break_down()
  broken=$Piso.map_to_local(cell)
  symptom=P.t(ticket[3])
  command=ticket[2] if ticket[2]>=0 else -1
  tool=maxi(0,-ticket[2]-1)

  remote=ticket_id in Guide.REMOTE
  if remote:
   desk.setup(self)
  else:
   reporter=requester(ticket_id)
   voice=P.row(Guide.VOICES[reporter])
   if incident!=ticket_id:
    reset_inquiry()
    incident=ticket_id
    var pool:Array=Guide.CAUSES[incident].duplicate()
    cause=pool.pick_random()
    pool.erase(cause)
    guess=pool.pick_random() if randf()<[0.35,0.45,0.55,0.60][company] else cause
    save()
   command=cause if cause>=0 else -1
   tool=maxi(0,-cause-1)
   if phase==Step.FIX:conclusion=P.row(Guide.EVIDENCE[cause])[0]
   guest=people[reporter]
   previous_position=guest.position
   guest.position=$Piso.map_to_local(center(mission))-Vector2(0,20)
  if not notice.visible:music.cue("aviso",-9)
 point_to_step()
 note.text=P.t("{0}{2}{1}{3} · Caminar    {4} · Correr    {5} · Interactuar    {6} · Manual    Esc · Pausa")+tx("    1–7 · Mochila, en Soporte TI","    1–7 · Backpack, in IT Support")
 if phase==Step.FIX and not remote:note.text=conclusion+P.t(" · {5} para intervenir.")
 update_kit()

func point_to_step() -> void:
 destination=0 if remote or ticket_id<0 else mission
 if closed==total():
  origin=$Piso.map_to_local(center(0))
 elif waiting():
  origin=workstation
 elif remote:
  origin=workstation
  stage_text=P.t("Remoto · PC de Alex → ")+title(mission)
 elif phase==Step.CONTACT:
  origin=guest.position+Vector2(0,20)
  stage_text=P.t("Habla con ")+Guide.NAMES[reporter]+P.t(" en ")+title(mission)
 else:
  origin=broken
  stage_text=(P.t("Diagnostica en ")+title(mission)) if phase==Step.TEST else title(mission)+" · "+conclusion
 marker.text=" "+P.key(5)+" "
 marker.position=origin-Vector2(16,88)

func pending_count() -> int:
 var count:=0
 for i in range(closed,queue.size()):
  if shift.arrived(queue[i]):count+=1
 return count

func waiting() -> bool:
 return closed<queue.size() and not shift.arrived(queue[closed])

func next_delay() -> float:
 return maxf(0,shift.record(queue[closed]).at-shift.elapsed) if waiting() else 0.0

func wait_for_ticket() -> void:
 if desktop.visible and waiting():advance_shift(next_delay())

func change_ticket(index:int) -> void:
 if not desktop.visible or index<=closed or index>=queue.size() or not shift.arrived(queue[index]):return
 var old:int=queue[closed]
 var target:int=queue[index]
 shift.record(old).data=[phase,incident,cause,guess,questions,tested.duplicate(),desk.logs_seen]
 # The prefix of the queue is the closed history. Keep mail flags with their ticket.
 if bool(acknowledged & (1<<closed))!=bool(acknowledged & (1<<index)):
  acknowledged^=(1<<closed)|(1<<index)
 queue[closed]=target
 queue[index]=old
 close_terminal()
 if is_instance_valid(fault):fault.suspend_alarm()
 reset_inquiry()
 update_job()
 save()
 desktop.enter(self)
 desktop.ticket_view(closed)

func resume_inquiry(key:int) -> void:
 var data:Array=shift.record(key).data
 if data.size()!=7:return
 phase=int(data[0])
 incident=key
 cause=int(data[2])
 guess=int(data[3])
 questions=int(data[4])
 tested=data[5].map(func(n):return int(n))
 desk.logs_seen=bool(data[6])
 shift.record(key).data=[]

func notify_ticket(key:int,message:String) -> void:
 var room:int=Tickets.CASES[key][0]
 notice.text="%s   ·   #%03d   /   %s\n%s   ·   %s"%[message,key+1,title(room),shift.priority(key),shift.timing(key)]
 notice.add_theme_color_override("font_color",shift.color(key))
 notice.show()
 notice_seconds=5.0
 music.cue("aviso",-5)

func advance_shift(delta:float) -> void:
 if reviewing or closed>=queue.size():return
 var before:=shift.elapsed
 var idle:=waiting()
 shift.elapsed+=delta
 if int(before)==int(shift.elapsed):return
 var changed:=false
 for i in range(closed,queue.size()):
  var key:int=queue[i]
  var item:=shift.record(key)
  var deadline:float=item.at+shift.LIMITS[int(item.priority)]
  if before<item.at and shift.elapsed>=item.at:
   changed=true
   notify_ticket(key,"New ticket" if P.values.en else "Nuevo ticket")
  elif before<deadline and shift.elapsed>=deadline:
   changed=true
   notify_ticket(key,"Overdue" if P.values.en else "Plazo vencido")
  elif before<deadline-30 and shift.elapsed>=deadline-30:
   notify_ticket(key,"30 seconds left" if P.values.en else "Quedan 30 segundos")
 if idle and not waiting():
  update_job()
  if desktop.visible:desktop.new_assignment()
 if desktop.visible:desktop.refresh_timers(changed)
 if changed or int(before/10)!=int(shift.elapsed/10):save()

func shift_status() -> String:
 if waiting():return ("Next ticket   " if P.values.en else "Próximo ticket   ")+shift.stamp(next_delay())
 if ticket_id<0:return ""
 var count:=pending_count()
 return "#%03d   ·   %s   %s   /   %d %s"%[ticket_id+1,shift.priority(ticket_id),shift.timing(ticket_id),count,"open" if P.values.en else "abiertos" if count>1 else "abierto"]

func end_shift() -> void:
 if closed!=total() or reviewing:return
 reviewing=true
 performance.pending=true
 if day==5:jobs.prepare(self)
 music.cue("turno")
 review()
 save()

func advance_report() -> void:
 if not reviewing or not performance.pending:return
 performance.pending=false
 if day==5:
  music.cue("contrato")
  review()
 else:
  reviewing=false
  contract.hide()
  choices.hide()
  rebound=[]
  for key in shift.cases:
   var item:Dictionary=shift.cases[key]
   if item.get("patched",false) and item.get("back",false):rebound=[int(key),int(item.cause),int(item.guess)]
  queue=[]
  reset_inquiry()
  day+=1
  closed=0
  build()
 save()

func near_pc() -> bool:
 return player.position.distance_to(workstation)<=55 and zone($Piso.local_to_map(player.position))==0

func use_pc() -> void:
 if not reviewing and not terminal_open and near_pc():desktop.enter(self)

func interact() -> void:
 if reviewing or terminal_open or cooldown>0:return
 var at_target:=player.position.distance_to(origin)<=55 and zone($Piso.local_to_map(player.position))==destination
 if near_pc() and not at_target:
  use_pc()
  return
 if not at_target:
  note.text=stage_text+P.t(" · Acércate a la marca {5}.")
  return
 cooldown=0.4
 if closed==total():
  end_shift()
 elif remote or waiting():
  use_pc()
  return
 elif not remote and phase==Step.CONTACT:
  contact()
  return
 elif not remote and phase==Step.TEST:
  inspect()
  return
 elif command>=0:
  open_terminal(false)
  return
 elif tool not in bag:
  missing_tool()
  return
 elif selected!=tool:
  failed_attempt()
  music.cue("error")
  fault.reject()
  note.text=P.t("Esa herramienta no sirve para el diagnóstico confirmado · ")+conclusion
 else:
  music.cue(["raton","tecla","ajuste","conector","medidor","usb","abrir"][tool])
  finish_case(P.t("Intervención confirmada."))
 save()

func review() -> void:
 for child in choices.get_children():
  choices.remove_child(child)
  child.queue_free()
 contract.show()
 choices.show()
 update_kit()
 if performance.pending:
  performance.render(self)
  return
 contract.hide()
 choices.hide()
 if jobs.letters.is_empty():jobs.prepare(self)
 if not desktop.visible:desktop.enter(self)

func accept(i:int) -> void:
 if not reviewing or performance.pending or day!=5 or not desktop.visible:return
 if i==-1:
  if jobs.remaining()!=0:return
  i=company
 else:
  if not jobs.available(i):return
  salary=jobs.terms(self,i)
 desktop.leave()
 terminal_open=false
 jobs.letters.clear()
 performance.restore(null)
 queue=[]
 company=i
 cycle+=1
 day=1
 selected=bag[0]
 mistakes=0
 closed=0
 reviewing=false
 contract.hide()
 choices.hide()
 build()
 save()

func _unhandled_key_input(event:InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo:return
 if terminal_open:return
 if event.keycode==P.values["keys"][6] and not reviewing:
  if remote:desk.manual()
  else:open_terminal(true)
 if event.keycode==P.values["keys"][7] and not reviewing and closed<total() and questions!=0:
  if remote:desk.notes()
  else:journal()
 if event.keycode==P.values["keys"][5]: interact()
 var slot:=int(P.values["keys"].find(event.keycode))-8
 if slot>=0:select_tool(slot)

func _physics_process(delta:float) -> void:
 if notice.visible:
  notice_seconds-=delta
  if notice_seconds<=0:notice.hide()
 advance_shift(delta)
 # Con un diálogo abierto el aviso baja sobre la mochila para no tapar las respuestas.
 if notice.visible:notice.position.y=559 if desktop.visible else (632 if terminal_open else 445)
 if terminal_open:
  if not desktop.visible:deadline_label.text=shift_status()
  return
 cooldown=maxf(cooldown-delta,0.0)
 if note.text!=last_note:
  last_note=note.text
  note_seconds=8.0
  note.show()
 elif note_seconds>0:
  note_seconds-=delta
  if note_seconds<=0:note.hide()
 var prev:=player.position
 if not reviewing:
  var v:=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
  if v==Vector2.ZERO:v=Vector2(int(P.held(3))-int(P.held(2)),int(P.held(1))-int(P.held(0))).normalized()
  if v!=Vector2.ZERO:facing=("sur" if v.x+v.y>=0 else "nor")+("este" if v.x>=v.y else "oeste")
  anim.play(("usar" if cooldown>0 else ("caminar" if v!=Vector2.ZERO else "reposo"))+"_"+facing)
  player.velocity=Vector2(v.x-v.y,(v.x+v.y)*0.5)*(205 if P.held(4) else 123)
  player.move_and_slide()
  if not inside($Piso.local_to_map(player.position)):player.position=prev
 for wall in walls:
  var gap:=wall.global_position-player.position
  wall.modulate.a=0.22 if abs(gap.x)<46 and gap.y>=0 and gap.y<95 else 0.82
 for object in obstructions:
  var offset:Vector2=object.global_position-player.position
  object.modulate.a=0.32 if absf(offset.x)<34 and offset.y>=0 and offset.y<56 else 1.0
 var here:=zone($Piso.local_to_map(player.position))
 if here!=last_area:
  if here==destination and last_area!=-1:music.cue("acceso")
  last_area=here
 foot_timer-=delta
 if player.position.distance_to(prev)>0.1 and foot_timer<=0:
  alternate=not alternate
  music.cue("paso" if alternate else "pisada",-7)
  foot_timer=0.21 if P.held(4) else 0.34
 var marker_y:=origin.y-88.0
 if absf(origin.x-player.position.x)<38 and absf(origin.y-player.position.y)<72:
  marker_y=minf(marker_y,player.position.y-78.0)
 var bob:=sin(Time.get_ticks_msec()*0.005)*3.0 if P.values.motion else 0.0
 marker.position=Vector2(origin.x-marker.size.x*marker.scale.x/2.0,marker_y+bob)
 refresh_hud(here)

func refresh_hud(here:int) -> void:
 for slot in FIRMS[company].slots.size():
  var i:int=FIRMS[company].slots[slot]
  if i<0:continue
  var box:Label=mini.get_child(slot)
  box.text=("D%d "%FIRMS[company].days[i] if day<FIRMS[company].days[i] else ("» " if destination==i else ""))+title(i)
  box.add_theme_color_override("font_color",Color("68edc7") if here==i else (Color("ffcb68") if destination==i else (Color("8a95b0") if day<FIRMS[company].days[i] else Color.WHITE)))
 
 var details:=P.t("%s   ·   Día %d/5   ·   Ciclo %d   ·   $%d CLP/mes   ·   %d/%d\n%s   ·   %d m   ·   {4} para correr\n%s")%[FIRMS[company].name,day,cycle+1,salary,closed,total(),stage_text,int(player.position.distance_to(origin)/32),(symptom+(P.t("\n{6} · Manual de comandos") if command>=0 or remote else "")) if closed<total() else P.t("Vuelve a TI y pulsa {5} para cerrar la jornada.")]
 deadline_label.visible=closed<total() and not reviewing
 deadline_label.position.y=hud.position.y+hud.size.y+3
 deadline_label.text=shift_status()
 deadline_label.add_theme_color_override("font_color",shift.color(ticket_id) if ticket_id>=0 else UI.MINT)
 status.text=details.get_slice("\n",0)
 hud.text=details.substr(details.find("\n")+1)
 pc_button.visible=not reviewing and near_pc()
 if pc_button.visible:
  var shortcut:=P.key(5)+"  ·  " if remote or waiting() or player.position.distance_to(origin)>55 else ""
  pc_button.text=shortcut+("Alex’s PC" if P.values.en else "PC de Alex")

func missing_tool() -> void:
 panel(P.t("Diagnóstico confirmado · ")+conclusion+"\n\n"+tx("Nada de lo que llevas sirve para esta reparación. Busca la herramienta en Soporte TI. El plazo sigue corriendo.","Nothing in your backpack fits this repair. Get the right tool from IT Support. The timer keeps running."))
 patch_button()
 terminal_button(P.t("Volver"),close_terminal)

func can_patch() -> bool:
 if day==5 or ticket_id<0 or questions==0 or shift.record(ticket_id).get("returned",false):return false
 return not shift.cases.values().any(func(item):return item.get("patched",false))

func patch_button() -> void:
 if can_patch():terminal_button(tx("Arreglo provisional · %d s · una vez al día, puede volver mañana","Temporary fix · %d s · once a day, may return tomorrow")%PATCH_SECONDS,patch)

func patch() -> void:
 if not can_patch():return
 advance_shift(PATCH_SECONDS)
 var item:=shift.record(ticket_id)
 item.patched=true
 item.back=randf()<RETURN_CHANCE
 item.cause=cause
 item.guess=guess
 var reopen:bool=desktop.visible and closed<total()-1
 var reply:=tx("Funciona por ahora. Ojalá aguante.","It works for now. Let's hope it holds.")
 close_terminal()
 finish_case(reply)
 if reopen:
  desktop.enter(self)
  desktop.body_text(reply)

func failed_attempt() -> void:
 mistakes+=1
 var item:=shift.record(ticket_id)
 item.errors=int(item.get("errors",0))+1

func finish_case(result:String) -> void:
 fault.restore()
 music.cue("cerrar",-3)
 if not remote and not shift.record(ticket_id).get("patched",false):result=voice[2]+" "+P.row(Guide.EVIDENCE[cause])[6]
 if shift.finish(ticket_id):
  mistakes+=1
  result+=(" · Late −5" if P.values.en else " · Fuera de plazo −5")
 var item:=shift.record(ticket_id)
 var contacted:=bool(acknowledged & (1<<closed)) or questions in [3,5,6,7]
 performance.rate(item,shift.LIMITS[int(item.priority)],contacted,reporter)
 notice.hide()
 closed+=1
 reset_inquiry()
 update_job()
 note.text=result+" · "+stage_text
 save()

func terminal_button(label:String, callback:Callable) -> void:
 if desktop.visible:
  desktop.remote_action(label,callback)
  return
 var b:=Button.new()
 UI.button(b,false,UI.Glyph.NEXT)
 b.text=label
 b.alignment=HORIZONTAL_ALIGNMENT_LEFT
 b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 b.pressed.connect(callback)
 actions.add_child(b)
 if actions.get_child_count()==1 and not prompt.visible:b.grab_focus()

func highlight(text:String) -> String:
 var lines:=text.split("\n")
 for i in lines.size():
  var line:=lines[i]
  if line.begins_with("Alex   ") or line.begins_with("> "):
   lines[i]="[color=#72f0cd]"+line+"[/color]"
  elif line.begins_with(Guide.NAMES[reporter]+"   "):
   lines[i]="[color=#c1d6ff]"+line+"[/color]"
  elif line.begins_with("09:") and ("AVISO" in line or "WARN" in line):
   lines[i]="[color=#ffcf80]"+line+"[/color]"
 return "\n".join(lines)

func panel(text:String) -> void:
 history.scroll_vertical=0
 var frames:SpriteFrames=load(BASE+PERSONAS[reporter]+".tres")
 avatar.texture=frames.get_frame_texture("reposo_suroeste",0)
 var channel:=("REMOTE" if P.values.en else "REMOTO") if remote else ("ON SITE" if P.values.en else "EN TERRENO")
 caption.text=channel+"   /   "+Guide.NAMES[reporter]+"   /   "+title(mission)
 terminal_open=true
 studying=true
 prompt.hide()
 feedback.text=highlight(text)
 terminal.show()
 for child in actions.get_children():
  actions.remove_child(child)
  child.queue_free()

func open_terminal(study:bool) -> void:
 music.cue("abrir" if study else "terminal")
 panel("")
 avatar.texture=UI.BOOT
 caption.text=("HANDBOOK" if P.values.en else "MANUAL") if study else ("TERMINAL" if P.values.en else "CONSOLA")
 studying=study
 if not study:anim.play("teclear_"+facing)
 prompt.visible=not study and company>=2
 feedback.text=FIRMS[company].name+"   /   "+P.t(FIRMS[company].level)+P.t("   /   Consola simulada\n")
 if study:
  feedback.text+=P.t("Manual de Alex · Comandos de esta empresa\n")
  for i in COMMANDS.size():
   if i in FIRMS[company].jobs:
    feedback.text+="\n  "+P.row(COMMANDS[i])[0]+"    —    "+P.row(COMMANDS[i])[1]
  terminal_button(P.t("Volver al recorrido"),close_terminal)
  return
 feedback.text+=(P.t("PC de Alex · Sesión remota · ") if remote else P.t("Consola local · "))+title(mission)+"\n"+symptom+"\n"+P.row(COMMANDS[command])[1]+"\n"+P.t(FIRMS[company].help)
 if company<2:
  var options:Array=[command]
  for n in FIRMS[company].jobs:
   if n>=0 and not n in options and options.size()<company+2:options.append(n)
  options.shuffle()
  for n in options:
   terminal_button(P.row(COMMANDS[n])[0]+("   ·   "+P.row(COMMANDS[n])[1] if company==0 else ""),submit.bind(P.row(COMMANDS[n])[0]))
 else:
  prompt.clear()
  prompt.placeholder_text=P.row(COMMANDS[command])[0].get_slice(" ",0)+" …" if company==2 else P.t("Escribe el comando y pulsa Enter")
  prompt.grab_focus()
  terminal_button(P.t("Ejecutar"),submit_input)
 terminal_button(P.t("Cancelar y volver a estudiar"),close_terminal)

func submit_input() -> void:
 submit(prompt.text)

func submit(value:String) -> void:
 if remote:
  if desk.typing:desk.execute(value)
  return
 if not terminal_open or studying or value.strip_edges().is_empty():return
 if " ".join(value.strip_edges().to_lower().split(" ",false))!=P.row(COMMANDS[command])[0]:
  failed_attempt()
  music.cue("error")
  fault.reject()
  save()
  feedback.text=P.row(COMMANDS[command])[1]+P.t("\nComando incorrecto · −5 puntos. Puedes cancelar y consultar {6}.")
  if prompt.visible:
   prompt.select_all()
   prompt.grab_focus()
  return
 var result:String=P.row(COMMANDS[command])[2]
 close_terminal()
 finish_case(result)

func close_terminal() -> void:
 var leaving_mail:=desktop.visible and reviewing and day==5 and not performance.pending
 if desktop.visible:desktop.leave()
 desk.typing=false
 terminal.hide()
 terminal_open=false
 cooldown=0.25
 if leaving_mail:
  performance.pending=true
  review()
  save()

func _input(event:InputEvent) -> void:
 if desktop.visible:return
 if terminal_open and event is InputEventKey and event.pressed and event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
  history.scroll_vertical+=220 if event.keycode==KEY_PAGEDOWN else -220
  get_viewport().set_input_as_handled()
  return
 if terminal_open and prompt.has_focus() and event is InputEventKey and event.pressed and not event.echo:music.cue("tecla",-10)
 if terminal_open and event.is_action_pressed("ui_cancel"):
  close_terminal()
  get_viewport().set_input_as_handled()
func testimony(index:int) -> String:
 match index:
  0:return P.row(Guide.EVIDENCE[cause])[4]
  1:return voice[1]+" "+[P.t("Mis compañeros siguen trabajando."),P.t("Ya había pasado algo parecido la semana pasada."),P.t("Ayer este puesto funcionaba bien.")][ticket_id%3]
  _:return P.t("Yo diría que ")+P.row(Guide.EVIDENCE[guess])[5]+P.t(". Es una suposición.")

func contact(last:int=-1) -> void:
 music.cue("abrir")
 var body:String=voice[0]+" "+(tx("Volvió a fallar. ","It failed again. ") if shift.record(ticket_id).get("returned",false) else "")+symptom
 if last>=0:body+="\n\n«"+testimony(last)+"»"
 panel(body)
 var topics:=[P.t("¿Qué observaste al repetir el fallo?"),P.t("¿Cuándo empezó?"),P.t("¿Qué crees que lo provoca?")]
 for k in topics.size():
  terminal_button(("✓  " if questions & (1<<k) else "")+topics[k],ask.bind(k))
 if questions!=0:terminal_button(P.t("Pasar al diagnóstico"),begin_test)
 terminal_button(P.t("Volver"),close_terminal)

func ask(index:int) -> void:
 questions|=1<<index
 save()
 contact(index)

func begin_test() -> void:
 if questions==0:return
 phase=Step.TEST
 point_to_step()
 note.text=P.t("Busca el equipo con la alerta · {5} para comprobar · {7} para leer las notas.")
 save()
 close_terminal()

func report() -> String:
 var lines:=PackedStringArray()
 for key in tested:
  var row:Array=P.row(Guide.EVIDENCE[key])
  lines.append("• "+row[2 if key==cause else 3])
 return "\n".join(lines)

func journal() -> void:
 var body:String=P.t("Notas de Alex · ")+Guide.NAMES[reporter]+" · "+title(mission)+"\n"+symptom
 for k in 3:
  if questions & (1<<k):
   body+="\n"+[P.t("Observación"),P.t("Contexto"),P.t("Sospecha")][k]+" · "+testimony(k)
 if not tested.is_empty():body+=P.t("\n\nPruebas\n")+report()
 if phase==Step.FIX:body+=P.t("\nDiagnóstico · ")+conclusion
 panel(body)
 terminal_button(P.t("Volver"),close_terminal)

func inspect(message:String="") -> void:
 if phase!=Step.TEST:return
 anim.play("usar_"+facing)
 var body:String=P.t("Diagnóstico · ")+title(mission)+"    /    "+symptom
 if questions & 4:body+=P.t("\nSospecha de ")+Guide.NAMES[reporter]+" · "+P.row(Guide.EVIDENCE[guess])[5]
 body+="\n"+(tx("Diagnostica con lo que te contaron o asegúrate con una prueba de %d s. Equivocarte resta 5 puntos.","Diagnose from what you heard, or make sure with a %d s test. A wrong diagnosis costs 5 points.")%TEST_SECONDS if tested.is_empty() else tx("Ya puedes diagnosticar. Equivocarte resta 5 puntos.","You can make a diagnosis now. A wrong one costs 5 points."))
 if not tested.is_empty():body+="\n"+report()
 if message!="":body+="\n"+message
 panel(body)
 var options:Array=Guide.CAUSES[incident].duplicate()
 options.sort()
 for key in options:
  if key not in tested:terminal_button(P.row(Guide.EVIDENCE[key])[1]+"   ·   %d s"%TEST_SECONDS,diagnose.bind(key))
 terminal_button(P.t("Elegir diagnóstico"),hypotheses)
 patch_button()
 terminal_button(P.t("Consultar notas"),journal)
 terminal_button(P.t("Volver"),close_terminal)

func diagnose(choice:int) -> void:
 if phase!=Step.TEST or choice not in Guide.CAUSES[incident] or choice in tested:return
 tested.append(choice)
 advance_shift(TEST_SECONDS)
 music.cue("medidor")
 save()
 inspect()

func hypotheses(message:String="") -> void:
 if phase!=Step.TEST:return
 panel(P.t("¿Qué explica los resultados?\n")+(tx("Observación · ","Observation · ")+testimony(0)+"\n" if questions&1 else "")+report()+"\n"+message)
 var options:Array=Guide.CAUSES[incident].duplicate()
 options.sort()
 for key in options:terminal_button(P.row(Guide.EVIDENCE[key])[0],confirm_cause.bind(key))
 terminal_button(P.t("Revisar pruebas"),inspect)

func confirm_cause(choice:int) -> void:
 if phase!=Step.TEST:return
 if choice!=cause:
  failed_attempt()
  save()
  music.cue("error",-6)
  hypotheses(P.t("La hipótesis no explica todas las pruebas. Revisa los resultados.")+PENALTY)
  return
 phase=Step.FIX
 conclusion=P.row(Guide.EVIDENCE[cause])[0]
 point_to_step()
 save()
 note.text=P.t("Pulsa {5} para usar la consola local.") if command>=0 else P.t("Selecciona la herramienta y pulsa {5}.")
 var reply:String=P.t("Entonces sí era eso. Gracias por comprobarlo.")
 if (questions & 4)==0:reply=P.t("Ahora entiendo qué pasó.")
 elif guess!=cause:reply=P.t("Me equivoqué con mi primera impresión. Gracias por revisarlo.")
 panel(P.t("Diagnóstico confirmado · ")+conclusion+"\n\n"+Guide.NAMES[reporter]+" · «"+reply+"»\n"+note.text)
 music.cue("acceso")
 terminal_button(P.t("Continuar"),close_terminal)


func refresh_options(relabel:=true) -> void:
 var here:Vector2=player.position
 muted=P.values.mute
 music.muted=muted
 toggle.text=P.t("Activar sonido") if muted else P.t("Silenciar")
 for child in player.get_children():
  if child is Camera2D:child.zoom=Vector2.ONE*P.values.zoom
 if not relabel:return
 build()
 player.position=here
 refresh_hud(zone($Piso.local_to_map(here)))
 if reviewing:review()
