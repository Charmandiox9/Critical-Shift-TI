extends Node
# Reglas, interfaz y guardado. El espacio está en plano.gd (casillas) y en el nodo Mundo (dibujo y movimiento).
const Plan=preload("res://scripts/plano.gd")
const BASE="res://assets/oficina/"
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Blocks=preload("res://scripts/bloques.gd")
const Portrait=preload("res://scripts/retrato.gd")
const Icon=preload("res://scripts/icono_3d.gd")

const TOOLS = ["mouse","teclado","destornillador","cable","probador","usb","manual"]
const START = [1,1,2,2,3,4,5]
const BAG=3
const TEST_MINUTES=30
const PATCH_MINUTES=10
const FETCH_MINUTES=10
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
const NOWHERE=Vector2i(-1,-1)
@onready var world=$Mundo
var plan:=Plan.new(0,1)
var sound:=AudioStreamPlayer.new()
var fault:=NOWHERE
var symptom := ""
const Guide = preload("res://scripts/diagnostico.gd")
enum Step { CONTACT, TEST, FIX }
var phase := Step.CONTACT
var remote := false
var destination := 0
# Casilla donde está lo que sigue. Si queda en otro piso, la marca (origin) apunta al ascensor.
var goal := Vector2i(-1,-1)
var _storey := -1
var curtain := ColorRect.new()
var routine_label := Label.new()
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
var actions:=GridContainer.new()
var exits:=HBoxContainer.new()
var caption:=Label.new()
var place:=Label.new()
var clock:=Label.new()
var progress:=HBoxContainer.new()
var avatar:=Portrait.new()
var history:=ScrollContainer.new()
var script_body:=VBoxContainer.new()
var contract:=ColorRect.new()
var contract_title:Label
var status:=Label.new()
var terminal_open := false
var studying := false
var prompt := LineEdit.new()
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
var icons:=[]
var rebound:Array=[]
var last_note:=""
var note_seconds:=0.0
var reviewing := false
var jobs:=preload("res://scripts/ofertas.gd").new()
var performance:=preload("res://scripts/informe.gd").new()
var routine:=preload("res://scripts/jornada.gd").new()
var hud := Label.new()
var symptom_label:=Label.new()
var card:=PanelContainer.new()
var note := Label.new()
var choices := VBoxContainer.new()
var kit_panel := HBoxContainer.new()

const MapView=preload("res://scripts/mapa.gd")
var mini:=MapView.new()
var big_map:=MapView.new()
var origin := NOWHERE
var mission := 0
var tool := 0
var cooldown := 0.0

func tx(es:String,en:String) -> String:
 return en if P.values.en else es

func total() -> int:
 return 5 if queue.is_empty() else queue.size()

# Quien trabaja en la sala. Si no hay nadie, atiende la persona de la sala 1, abierta desde el día 1.
func requester(key:int) -> int:
 var room:int=Tickets.CASES[key][0]
 if plan.staff(room)>0:return plan.staff(room)
 return 1+((room+company*3+key)%8) if key in Guide.REMOTE else plan.staff(1)

func unlocked(i:int) -> bool:
 return cycle>0 or day>=START[i]

func title(i:int) -> String:
 return P.t(FIRMS[company].rooms[i])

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
   routine.restore(state[22] if state.size()>22 else null)
   var all:int=state[8].size() if state.size()>8 and state[8] is Array and not state[8].is_empty() else 3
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
    # Desde que llegan cinco al día están todos; las partidas anteriores traían tres.
    if extra.all(func(n):return n>=company*25 and n<slot*5) and (sorted==range(slot*5,slot*5+5) or sorted in Tickets.PICKS[slot]):queue=stored
   if state.size()>9 and not P.has_mute:
    P.values.mute=bool(state[9])
    P.audio()
   muted=P.values.mute
   acknowledged=int(state[17])&4095 if state.size()>17 else 0
   shift.restore(queue,closed,state[18] if state.size()>18 else null)
   reset_inquiry()
   if state.size()>=16 and closed<total() and not queue.is_empty():
    var key:int=int(state[11])
    if key==queue[closed]:
     var is_remote:=RemoteDesk.CASES.has(key)
     var options:=options_of(key)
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

func options_of(key:int) -> Array:
 return RemoteDesk.CASES[key] if RemoteDesk.CASES.has(key) else Guide.CAUSES[key]

func cause_name(key:int) -> String:
 return P.row(RemoteDesk.DATA[key] if remote else Guide.EVIDENCE[key])[0]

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
 routine.setup(self)
 if not P.fresh:load_shift()
 P.fresh=false
 music.ambience=sound
 add_child(music)
 muted=P.values.mute
 music.muted=muted
 var layer := CanvasLayer.new()
 add_child(layer)
 for ui in [card,note,kit_panel,mini]:layer.add_child(ui)
 _build_card()
 UI.button(toggle,false,UI.Glyph.SOUND)
 toggle.custom_minimum_size=Vector2(36,36)
 toggle.focus_mode=Control.FOCUS_NONE
 layer.add_child(toggle)
 toggle.position=Vector2(1016,12)
 toggle.pressed.connect(toggle_sound)
 layer.add_child(bag_label)
 bag_label.position.y=604
 bag_label.add_theme_font_size_override("font_size",14)
 bag_label.add_theme_color_override("font_color",UI.WHITE)
 bag_label.add_theme_stylebox_override("normal",UI.card(Color("10162ad8"),5,6))
 note.position.y=562
 kit_panel.add_theme_constant_override("separation",4)
 kit_panel.position.y=634
 note.add_theme_stylebox_override("normal",UI.card(Color("10162af0"),8,8,Color("526587")))
 note.add_theme_font_size_override("font_size",16)
 for i in TOOLS.size():
  var b := Button.new()
  UI.button(b)
  b.add_theme_font_size_override("font_size",12)
  b.focus_mode=Control.FOCUS_NONE
  b.clip_text=true
  # El icono es la misma herramienta 3D que Alex lleva en la mano.
  var model:=Icon.new()
  b.add_child(model)
  model.setup(i)
  b.icon=model.get_texture()
  b.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  icons.append(model)
  b.expand_icon=true
  b.custom_minimum_size=Vector2(72,72)
  var number:=UI.text(b,"",13,UI.WHITE,"bold")
  number.name="Tecla"
  number.position=Vector2(8,3)
  number.mouse_filter=Control.MOUSE_FILTER_IGNORE
  b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.vertical_icon_alignment=VERTICAL_ALIGNMENT_CENTER
  b.pressed.connect(select_tool.bind(i))
  kit_panel.add_child(b)
 note.mouse_filter=Control.MOUSE_FILTER_IGNORE
 note.hide()
 var offers:=window_body(layer,contract)
 contract_title=UI.heading(offers,UI.Glyph.CASE,"").get_child(1)
 choices.add_theme_constant_override("separation",8)
 offers.add_child(choices)
 contract.hide()
 choices.hide()
 var stack:=_build_dialog(layer)
 prompt.add_theme_stylebox_override("normal",UI.box("selected"))
 prompt.add_theme_color_override("font_color",UI.MINT)
 prompt.add_theme_color_override("font_placeholder_color",Color("c4ebe4"))
 prompt.add_theme_font_override("font",UI.font("mono"))
 prompt.add_theme_font_size_override("font_size",18)
 stack.add_child(prompt)
 actions.add_theme_constant_override("h_separation",10)
 actions.add_theme_constant_override("v_separation",6)
 stack.add_child(actions)
 exits.alignment=BoxContainer.ALIGNMENT_END
 exits.add_theme_constant_override("separation",10)
 stack.add_child(exits)
 prompt.text_submitted.connect(submit)
 # Entre piso y piso la pantalla se abre desde negro, como las puertas del ascensor.
 layer.add_child(curtain)
 curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 curtain.color=Color("080b16")
 curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
 curtain.hide()
 layer.add_child(pc_button)
 UI.button(pc_button,false,UI.Glyph.MONITOR)
 pc_button.add_theme_font_size_override("font_size",15)
 pc_button.custom_minimum_size=Vector2(148,38)
 pc_button.pressed.connect(func():use_at_hand())
 pc_button.hide()
 layer.add_child(desktop)
 desktop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 desktop.hide()
 layer.add_child(notice)
 notice.mouse_filter=Control.MOUSE_FILTER_IGNORE
 notice.add_theme_stylebox_override("normal",UI.box("screen",10))
 notice.add_theme_font_size_override("font_size",15)
 notice.position=Vector2(956,650)
 notice.custom_minimum_size.x=310
 notice.hide()
 mini.setup(self,false)
 mini.position=Vector2(1060,12)
 mini.size=Vector2(206,128)
 layer.add_child(big_map)
 big_map.setup(self,true)
 big_map.position=Vector2(40,30)
 big_map.size=Vector2(1200,660)
 big_map.hide()
 build()
 music.cue("inicio")
 if reviewing: review()

# Tarjeta de arriba a la izquierda: jornada, plazo, qué hacer y qué falla.
func _build_card() -> void:
 card.position=Vector2(14,12)
 card.custom_minimum_size.x=424
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card.add_theme_stylebox_override("panel",UI.box("screen",11))
 var column:=VBoxContainer.new()
 column.add_theme_constant_override("separation",3)
 card.add_child(column)
 var top:=HBoxContainer.new()
 column.add_child(top)
 for part in [[status,14,UI.SOFT],[hud,18,UI.WHITE],[symptom_label,15,UI.SOFT],[routine_label,14,UI.SKY]]:
  part[0].add_theme_font_size_override("font_size",part[1])
  part[0].add_theme_color_override("font_color",part[2])
 status.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 top.add_child(status)
 top.add_child(deadline_label)
 routine_label.clip_text=true
 routine_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 for label in [hud,symptom_label,routine_label]:
  if label!=routine_label:label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  column.add_child(label)
 hud.add_theme_font_override("font",UI.font("bold"))
 for label in [deadline_label,clock]:
  label.add_theme_font_override("font",UI.font("bold"))
  label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 deadline_label.add_theme_font_size_override("font_size",14)
 clock.add_theme_font_size_override("font_size",15)

# Conversación abajo, como en una aventura: deja ver a la persona y el equipo.
func _build_dialog(layer:CanvasLayer) -> VBoxContainer:
 layer.add_child(terminal)
 terminal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 terminal.color=Color("050c1b80")
 terminal.hide()
 var edge:=MarginContainer.new()
 terminal.add_child(edge)
 edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 edge.add_theme_constant_override("margin_bottom",16)
 var window:=PanelContainer.new()
 window.custom_minimum_size.x=1080
 window.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 window.size_flags_vertical=Control.SIZE_SHRINK_END
 window.add_theme_stylebox_override("panel",UI.box("screen",18))
 edge.add_child(window)
 var sides:=HBoxContainer.new()
 sides.add_theme_constant_override("separation",20)
 window.add_child(sides)
 var who:=VBoxContainer.new()
 who.custom_minimum_size.x=168
 who.add_theme_constant_override("separation",2)
 sides.add_child(who)
 avatar.custom_minimum_size=Vector2(168,168)
 who.add_child(avatar)
 caption.add_theme_font_override("font",UI.font("bold"))
 caption.add_theme_font_size_override("font_size",21)
 caption.add_theme_color_override("font_color",UI.MINT)
 place.add_theme_font_size_override("font_size",15)
 place.add_theme_color_override("font_color",UI.SOFT)
 for label in [caption,place]:
  label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  who.add_child(label)
 var stack:=VBoxContainer.new()
 stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 stack.add_theme_constant_override("separation",10)
 sides.add_child(stack)
 var header:=HBoxContainer.new()
 header.add_theme_constant_override("separation",12)
 stack.add_child(header)
 progress.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 header.add_child(progress)
 header.add_child(clock)
 var exit:=Blocks.exit(header,"Esc",close_terminal)
 exit.custom_minimum_size.x=64
 exit.focus_mode=Control.FOCUS_NONE
 history.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 stack.add_child(history)
 script_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 script_body.add_theme_constant_override("separation",8)
 script_body.resized.connect(func():history.custom_minimum_size.y=clampf(script_body.size.y,40,270))
 history.add_child(script_body)
 return stack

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
 return [day,company,salary,mistakes,closed,cycle,reviewing,selected,queue.duplicate(),muted,phase,incident,cause,guess,questions,tested.duplicate(),desk.logs_seen,acknowledged,shift.snapshot(),performance.snapshot(),jobs.letters.duplicate(true),bag.duplicate(),routine.snapshot()]

func save() -> void:
 var f := FileAccess.open(SAVE,FileAccess.WRITE)
 if f: f.store_string(JSON.stringify(snapshot()))

func show_mute() -> void:
 toggle.tooltip_text=P.t("Activar sonido") if muted else P.t("Silenciar")
 toggle.modulate=Color(1,1,1,0.4) if muted else Color.WHITE

func toggle_sound() -> void:
 muted=not muted
 P.values.mute=muted
 P.audio()
 P.persist()
 music.muted=muted
 show_mute()
 music.cue("abrir")
 save()

func build() -> void:
 show_mute()
 fault=NOWHERE
 last_area=-1
 plan=Plan.new(company,day)
 _storey=-1
 music.atmosphere(company)
 if queue.is_empty():
  acknowledged=0
  queue=Tickets.roll(company,day)
  # Abren la jornada: primero lo que volvió a fallar y después lo que quedó pendiente ayer.
  queue=rebound.map(func(entry):return entry[0])+routine.later.map(func(entry):return entry[0])+queue
  shift.begin(queue,closed)
  for entry in rebound:
   # Conserva la causa: lo que Alex averiguó ayer sigue sirviendo.
   var again:=shift.record(entry[0])
   again.priority=0
   again.returned=true
   again.data=[Step.CONTACT,entry[0],entry[1],entry[2],0,[],false]
  for entry in routine.later:
   var held:=shift.record(entry[0])
   held.priority=1
   held.carried=true
   held.data=entry[1]
  rebound=[]
  routine.later=[]
  routine.begin_day()
  notice.hide()
  save()
 elif queue.any(func(key):return not shift.cases.has(str(key))):
  shift.begin(queue,closed,true)
 var f:Dictionary=FIRMS[company]
 world.build(plan)
 world.set_hour(shift.hours())
 update_job()
 if closed==0 and shift.elapsed==0 and ticket_id>=0:notify_ticket(ticket_id,tx("Volvió la falla de ayer","Yesterday's issue is back") if shift.record(ticket_id).get("returned",false) else tx("Nuevo ticket","New ticket"))

func select_tool(i:int) -> void:
 if terminal_open or reviewing or not unlocked(i):return
 if i not in bag:
  # Fuera de TI un compañero la trae: cuesta plazo en lugar de una vuelta.
  var away:bool=world.room()!=0
  if away:advance_shift(FETCH_MINUTES)
  if bag.size()<BAG:
   bag.append(i)
   note.text=tx("Guardaste %s en la mochila.","Packed: %s.")%tool_name(i)
  else:
   var slot:=maxi(0,bag.find(selected))
   note.text=tx("Dejaste %s y guardaste %s.","Left %s, packed %s.")%[tool_name(bag[slot]),tool_name(i)]
   bag[slot]=i
  if away:note.text=tx("Te trajeron %s  ·  %d min","Delivered: %s  ·  %d min")%[tool_name(i),FETCH_MINUTES]
 selected=i
 routine.showing=false
 music.cue("kit")
 update_kit()
 save()

func tool_name(i:int) -> String:
 return "USB" if TOOLS[i]=="usb" else P.t(TOOLS[i]).capitalize()

func update_kit() -> void:
 bag_label.text=tx("En la mano: %s   ·   Mochila %d/%d","In hand: %s   ·   Backpack %d/%d")%[tool_name(selected),bag.size(),BAG]
 if world.room()!=0:bag_label.text+=tx("  ·  pedir %d min","  ·  fetch %d min")%FETCH_MINUTES
 if routine.cup:bag_label.text+=tx("  ·  café para llevar","  ·  coffee to go")
 if world.has_method("hold"):world.hold(routine.CUP if routine.showing else selected)
 for i in TOOLS.size():
  var b:Button=kit_panel.get_child(i)
  b.disabled=not unlocked(i) or reviewing
  b.add_theme_color_override("icon_normal_color",Color.WHITE if i in bag else Color(1,1,1,0.4))
  var number:Label=b.get_node("Tecla")
  number.text=P.key(8+i)
  b.add_theme_stylebox_override("normal",UI.box("selected" if selected==i else ("key" if i in bag else "slot"),5))
  number.add_theme_color_override("font_color",UI.MINT if selected==i else (UI.WHITE if i in bag else Color("a9b5ce")))
  b.visible=unlocked(i)
  icons[i].show_as(selected==i)
  b.tooltip_text=tool_name(i)+"  ·  "+P.key(8+i) if i in bag or not unlocked(i) else tool_name(i)+tx(" · en Soporte TI o pídela por %d min"," · in IT Support, or get it delivered in %d min")%FETCH_MINUTES

# Mochila, mano y avisos van al centro, abajo.
func center_hud() -> void:
 var middle:=get_viewport().get_visible_rect().size.x/2
 for node in [kit_panel,bag_label,note]:
  node.reset_size()
  node.position.x=roundf(middle-node.size.x/2)

func update_job() -> void:
 world.send_back()
 fault=NOWHERE
 remote=false
 ticket_id=-1
 stage_text=P.t("Cerrar jornada en TI")
 mission=0
 command=-1
 tool=0
 symptom=""
 goal=plan.center(0)
 if waiting():
  stage_text="Waiting for requests · Alex’s PC" if P.values.en else "En espera de solicitudes · PC de Alex"
 elif closed<total():
  ticket_id=queue[closed]
  resume_inquiry(ticket_id)
  var ticket:Array=Tickets.CASES[ticket_id]
  mission=ticket[0]
  fault=plan.item_cell(mission,ticket[1])
  world.break_down(fault)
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
    guess=pool.pick_random() if routine.trust_of(reporter)<routine.FRIEND and randf()<[0.35,0.45,0.55,0.60][company] else cause
    save()
   command=cause if cause>=0 else -1
   tool=maxi(0,-cause-1)
   if phase==Step.FIX:conclusion=P.row(Guide.EVIDENCE[cause])[0]
   world.bring(reporter,plan.center(mission))
  if not notice.visible:music.cue("aviso",-9)
 point_to_step()
 # Los controles solo se recuerdan al empezar la carrera; después están en la guía y en Teclas.
 note.text=""
 if cycle==0 and day==1 and closed==0:note.text=P.t("{0}{2}{1}{3} · Caminar    {4} · Correr    {5} · Interactuar    {6} · Manual    Esc · Pausa")+tx("    %s · Mapa","    %s · Map")%P.key(15)+(tx("    Ratón · Mirar","    Mouse · Look") if world.has_method("look_dir") else "")
 if phase==Step.FIX and not remote:note.text=conclusion+P.t(" · {5} para intervenir.")
 update_kit()

func point_to_step() -> void:
 destination=0 if remote or ticket_id<0 else mission
 if closed==total():
  goal=plan.center(0)
 elif waiting():
  goal=plan.desk()
 elif remote:
  goal=plan.desk()
  stage_text=P.t("Remoto · PC de Alex → ")+title(mission)
 elif phase==Step.CONTACT:
  goal=plan.center(mission)
  stage_text=P.t("Habla con ")+Guide.NAMES[reporter]+P.t(" en ")+title(mission)
 else:
  goal=fault
  stage_text=(P.t("Diagnostica en ")+title(mission)) if phase==Step.TEST else title(mission)+" · "+conclusion
 steer()

# Piso donde está Alex, desde 0.
func level() -> int:
 return plan.level(Vector2i(world.where().round()))

# La marca apunta a lo que sigue o, si está en otro piso, al ascensor.
func steer() -> void:
 _storey=level()
 var there:int=plan.level(goal)
 origin=goal if _storey<0 or there==_storey else plan.lift(_storey)
 world.point_to(origin,P.key(5))

func doors() -> void:
 if not P.values.motion:return
 curtain.show()
 curtain.modulate.a=1.0
 var tween:=curtain.create_tween()
 tween.tween_interval(0.25)
 tween.tween_property(curtain,"modulate:a",0.0,0.45)
 tween.tween_callback(curtain.hide)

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
 put_aside()
 # The prefix of the queue is the closed history. Keep mail flags with their ticket.
 if bool(acknowledged & (1<<closed))!=bool(acknowledged & (1<<index)):
  acknowledged^=(1<<closed)|(1<<index)
 queue[closed]=target
 queue[index]=old
 close_terminal()
 if fault!=NOWHERE:world.suspend_alarm(fault)
 reset_inquiry()
 update_job()
 save()
 desktop.enter(self)
 desktop.ticket_view(closed)

# Guarda lo averiguado del caso activo en su ticket.
func put_aside() -> void:
 shift.record(queue[closed]).data=[phase,incident,cause,guess,questions,tested.duplicate(),desk.logs_seen]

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
 notice.text="%s   ·   #%03d %s\n%s   ·   %s"%[message,key+1,title(room),shift.priority(key),shift.timing(key)]
 notice.add_theme_color_override("font_color",shift.color(key))
 notice.show()
 notice_seconds=5.0
 music.cue("aviso",-5)

func announce(title_text:String,detail:String,color:Color) -> void:
 notice.text=title_text+"\n"+detail
 notice.add_theme_color_override("font_color",color)
 notice.show()
 notice_seconds=6.0
 music.cue("aviso",-5)

func advance_shift(delta:float) -> void:
 if reviewing:return
 var before:=shift.elapsed
 var idle:=waiting()
 # El edificio cierra a las 23:00.
 shift.elapsed=minf(shift.elapsed+delta,900.0)
 if int(before)==int(shift.elapsed):return
 if int(before/5)!=int(shift.elapsed/5):world.set_hour(shift.hours())
 var changed:=false
 for i in range(closed,queue.size()):
  var key:int=queue[i]
  var item:=shift.record(key)
  var deadline:=shift.due(key)
  if before<item.at and shift.elapsed>=item.at:
   changed=true
   notify_ticket(key,"New ticket" if P.values.en else "Nuevo ticket")
  elif before<deadline and shift.elapsed>=deadline:
   changed=true
   notify_ticket(key,"Overdue" if P.values.en else "Plazo vencido")
  elif before<deadline-30 and shift.elapsed>=deadline-30:
   notify_ticket(key,"30 minutes left" if P.values.en else "Quedan 30 minutos")
 if before<shift.DAY and shift.elapsed>=shift.DAY:
  announce(tx("18:00   ·   Terminó tu horario","18:00   ·   Your shift is over"),tx("Cierra la jornada en Soporte TI","Close the day in IT Support"),UI.GOLD)
  changed=true
 if idle and not waiting():
  update_job()
  if desktop.visible:desktop.new_assignment()
 if desktop.visible:desktop.refresh_timers(changed)
 if changed or int(before/10)!=int(shift.elapsed/10):save()

func shift_status() -> String:
 if waiting():return ("Next ticket   " if P.values.en else "Próximo ticket   ")+shift.stamp(next_delay())
 if ticket_id<0:return ""
 var count:=pending_count()
 return "#%03d   ·   %s   %s   ·   %d %s"%[ticket_id+1,shift.priority(ticket_id),shift.timing(ticket_id),count,"open" if P.values.en else "abiertos" if count>1 else "abierto"]

# Se puede cerrar con todo resuelto o desde las 18:00.
func can_close() -> bool:
 return closed==total() or shift.elapsed>=shift.DAY

# Lo normal queda para mañana con su avance. Lo urgente y lo alto cuentan como sin atender.
func leave_pending() -> void:
 routine.later=[]
 if closed>=queue.size():return
 if incident==queue[closed]:put_aside()
 for key in queue.slice(closed):
  var item:=shift.record(key)
  if int(item.priority)==2 and day<5:
   routine.later.append([key,item.data])
   queue.erase(key)
   shift.cases.erase(str(key))
  else:
   item.errors=0
   item.missed=true
   shift.finish(key)
   item.late=true
   mistakes+=1
   performance.miss(item,requester(key))
 closed=queue.size()
 reset_inquiry()

func end_shift() -> void:
 if not can_close() or reviewing:return
 leave_pending()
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
   if item.get("patched",false) and item.get("back",false):rebound.append([int(key),int(item.cause),int(item.guess)])
  queue=[]
  reset_inquiry()
  day+=1
  closed=0
  build()
 save()

func near_pc() -> bool:
 return world.reaches(plan.desk()) and world.room()==0

func use_pc() -> void:
 if not reviewing and not terminal_open and near_pc():desktop.enter(self)

# Ascensor, cafetera, tarea o compañero que esté al alcance.
func use_at_hand() -> bool:
 if reviewing or terminal_open:return false
 var option:=routine.at_hand()
 if option.is_empty():return false
 option.go.call()
 return true

func at_goal() -> bool:
 return origin==goal and world.reaches(goal) and world.room()==destination

func interact() -> void:
 if reviewing or terminal_open or cooldown>0:return
 if not at_goal():
  if use_at_hand():return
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
  world.reject(fault)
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
 routine.later=[]
 rebound=[]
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

# Hay una ventana abierta: el mundo no debe quedarse con el ratón.
func occupied() -> bool:
 return terminal_open or reviewing or desktop.visible

func open_map() -> void:
 if terminal_open or reviewing or desktop.visible:return
 terminal_open=true
 pc_button.hide()
 world.pose("reposo")
 big_map.show()
 music.cue("abrir",-6)

# La rueda recorre los mismos niveles de zoom que Configuraciones.
func _unhandled_input(event:InputEvent) -> void:
 if terminal_open or reviewing or not event is InputEventMouseButton or not event.pressed:return
 if event.button_index not in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:return
 var levels:=P.ZOOMS
 var at:=clampi(levels.find(P.values.zoom)+(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1),0,levels.size()-1)
 if levels[at]==P.values.zoom:return
 var from:float=P.values.zoom
 P.values.zoom=levels[at]
 P.persist()
 create_tween().tween_method(world.set_zoom,from,levels[at],0.15)

func _unhandled_key_input(event:InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo:return
 if event.keycode==P.values["keys"][15]:
  if big_map.visible:close_terminal()
  else:open_map()
  return
 if terminal_open:return
 if event.keycode==P.values["keys"][6] and not reviewing:
  if remote:desk.manual()
  else:open_terminal(true)
 if event.keycode==P.values["keys"][7] and not reviewing and closed<total() and questions!=0:
  if remote:desk.notes()
  else:journal()
 if event.keycode==P.values["keys"][5]: interact()
 var slot:=int(P.values["keys"].find(event.keycode))-8
 if slot in range(TOOLS.size()):select_tool(slot)

func _physics_process(delta:float) -> void:
 if notice.visible:
  notice_seconds-=delta
  if notice_seconds<=0:notice.hide()
 advance_shift(delta)
 # Con un diálogo abierto el aviso sube bajo el minimapa para no tapar las respuestas.
 if notice.visible:notice.position.y=578 if desktop.visible else (150 if terminal_open else 642)
 if terminal_open:
  if not desktop.visible:show_deadline(clock)
  return
 cooldown=maxf(cooldown-delta,0.0)
 if note.text!=last_note:
  last_note=note.text
  note_seconds=8.0
  note.visible=not note.text.is_empty()
  # Una etiqueta no se encoge sola al cambiar a un texto más corto.
  note.reset_size()
 elif note_seconds>0:
  note_seconds-=delta
  if note_seconds<=0:note.hide()
 var moved:=false
 if not reviewing:
  var v:=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
  if v==Vector2.ZERO:v=Vector2(int(P.held(3))-int(P.held(2)),int(P.held(1))-int(P.held(0))).normalized()
  moved=world.walk(v,P.held(4),cooldown>0)
 var here:int=world.room()
 if here!=last_area:
  if here==destination and last_area!=-1:music.cue("acceso")
  last_area=here
  update_kit()
 foot_timer-=delta
 if moved and foot_timer<=0:
  alternate=not alternate
  music.cue("paso" if alternate else "pisada",-7)
  foot_timer=0.21 if P.held(4) else 0.34
 if level()!=_storey:steer()
 world.refresh()
 refresh_hud()

# Prioridad y tiempo del caso activo, con el color de su urgencia.
func show_deadline(label:Label) -> void:
 label.visible=closed<total() and not reviewing and not queue.is_empty()
 if not label.visible:return
 if waiting():label.text=tx("Próximo ticket ","Next ticket ")+shift.stamp(next_delay())
 elif ticket_id>=0:label.text=shift.priority(ticket_id)+"  "+shift.timing(ticket_id)
 UI.tint(label,shift.color(ticket_id) if ticket_id>=0 else UI.MINT)

func refresh_hud() -> void:
 status.text=tx("%s   ·   Día %d/5   ·   %d/%d resueltos","%s   ·   Day %d/5   ·   %d/%d solved")%[shift.hour(shift.elapsed),day,closed,total()]
 var open:=pending_count()
 if open>1:status.text+=tx("   ·   %d abiertos","   ·   %d open")%open
 symptom_label.text=symptom
 symptom_label.visible=closed<total() and not symptom.is_empty()
 if closed<total():hud.text=stage_text if symptom.is_empty() else "%s   ·   %s"%[stage_text,"%d m"%world.meters(goal) if origin==goal else routine.floor_name(plan.level(goal))]
 else:hud.text=P.t("Vuelve a TI y pulsa {5} para cerrar la jornada.")
 routine_label.text=routine.summary()
 routine_label.visible=not routine_label.text.is_empty()
 show_deadline(deadline_label)
 card.reset_size()
 center_hud()
 var option:={} if reviewing else routine.at_hand()
 pc_button.visible=not option.is_empty() and not terminal_open
 if pc_button.visible:
  var busy:=at_goal() and not (remote or waiting())
  var words:String=("" if busy else P.key(5)+"  ·  ")+option.label
  if pc_button.text!=words:
   pc_button.text=words
   pc_button.reset_size()
  pc_button.position=Vector2(roundf(get_viewport().get_visible_rect().size.x/2-pc_button.size.x/2),512)

func missing_tool() -> void:
 panel([["good",P.t("Diagnóstico confirmado · ")+conclusion],["text",tx("Nada de lo que llevas sirve para esta reparación. Pide la herramienta correcta; reemplaza a la que tienes en la mano si la mochila está llena.","Nothing in your backpack fits this repair. Ask for the right tool; it replaces the one in your hand if the backpack is full.")]])
 for i in TOOLS.size():
  if unlocked(i) and i not in bag:terminal_button(tx("Pedir %s","Ask for: %s")%tool_name(i),fetch.bind(i),"tool","%d min"%FETCH_MINUTES)
 patch_button()
 terminal_button(P.t("Volver"),close_terminal,"back")

func fetch(i:int) -> void:
 close_terminal()
 select_tool(i)

func can_patch() -> bool:
 if day==5 or ticket_id<0 or questions==0 or shift.record(ticket_id).get("returned",false):return false
 return not shift.cases.values().any(func(item):return item.get("patched",false))

func patch_button() -> void:
 if can_patch():terminal_button(tx("Arreglo provisional","Temporary fix"),patch,"patch",tx("%d min · puede volver","%d min · may return")%PATCH_MINUTES)

func patch() -> void:
 if not can_patch():return
 advance_shift(PATCH_MINUTES)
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
  desktop.announce(reply)

func failed_attempt() -> void:
 mistakes+=1
 var item:=shift.record(ticket_id)
 item.errors=int(item.get("errors",0))+1

func finish_case(result:String) -> void:
 if fault!=NOWHERE:world.restore(fault)
 music.cue("cerrar",-3)
 if not remote and not shift.record(ticket_id).get("patched",false):result=voice[2]+" "+P.row(Guide.EVIDENCE[cause])[6]
 if shift.finish(ticket_id):
  mistakes+=1
  result+=(" · Late −5" if P.values.en else " · Fuera de plazo −5")
 var item:=shift.record(ticket_id)
 var contacted:=bool(acknowledged & (1<<closed)) or questions in [3,5,6,7]
 performance.rate(item,shift.allowed(ticket_id),contacted,reporter)
 notice.hide()
 closed+=1
 reset_inquiry()
 update_job()
 note.text=stage_text if result.is_empty() else result+" · "+stage_text
 save()

# look: "ask", "done", "test", "pick", "go", "patch", "fix", "tool" o "back". tag dice qué cuesta.
func terminal_button(label:String,callback:Callable,look:="",tag:="") -> void:
 if desktop.visible:
  desktop.remote_action(label,callback,look,tag)
  return
 if look=="back":
  var leave:=Blocks.exit(exits,label,callback)
  if actions.get_child_count()==0 and not prompt.visible:leave.grab_focus()
  return
 Blocks.choice(actions,label,callback,look,tag)
 # Con muchas opciones, dos columnas: caben sin tapar la escena.
 actions.columns=2 if actions.get_child_count()>3 else 1
 if not prompt.visible:Blocks.focus(actions)

func say(blocks:Array) -> void:
 history.scroll_vertical=0
 Blocks.clear(script_body)
 Blocks.fill(script_body,blocks)

func panel(blocks:Array) -> void:
 avatar.person(reporter)
 caption.text=Guide.NAMES[reporter]
 place.text=title(mission)+(tx("\nEn remoto","\nRemote") if remote else "")
 Blocks.clear(progress)
 if not remote:Blocks.steps(progress,[tx("Preguntar","Ask"),tx("Diagnosticar","Diagnose"),tx("Reparar","Repair")],phase)
 show_deadline(clock)
 var opening:=not terminal.visible
 terminal_open=true
 pc_button.hide()
 studying=true
 prompt.hide()
 say(blocks)
 terminal.show()
 if opening:UI.appear(terminal)
 Blocks.clear(actions)
 Blocks.clear(exits)
 actions.columns=1

# Diálogo que no es de un ticket: una persona (id) o un objeto hecho por maker.
func scene(who:String,where_text:String,maker:Callable,grow:=1.0,id:=-1) -> void:
 music.cue("abrir",-6)
 panel([])
 if id>=0:avatar.person(id)
 else:avatar.thing(maker,grow)
 caption.text=who
 place.text=where_text
 Blocks.clear(progress)

func open_terminal(study:bool) -> void:
 music.cue("abrir" if study else "terminal")
 panel([])
 avatar.machine()
 caption.text=tx("Manual","Handbook") if study else tx("Consola","Console")
 place.text=FIRMS[company].name+"\n"+P.t(FIRMS[company].level)
 studying=study
 if not study:world.pose("teclear")
 prompt.visible=not study and company>=2
 if study:
  Blocks.clear(progress)
  var pages:=[["title",tx("Comandos de esta empresa","Commands used at this company")]]
  for i in COMMANDS.size():
   if i in FIRMS[company].jobs:pages.append(["cmd",P.row(COMMANDS[i])[0],P.row(COMMANDS[i])[1]])
  pages.append(["soft",tx("Con la causa confirmada, usa el comando que corresponda en la consola del equipo.","Once the cause is confirmed, run the matching command at the equipment's console.")])
  say(pages)
  terminal_button(P.t("Volver al recorrido"),close_terminal,"back")
  return
 say(console_page())
 if company<2:
  var options:Array=[command]
  for n in FIRMS[company].jobs:
   if n>=0 and not n in options and options.size()<company+2:options.append(n)
  options.shuffle()
  for n in options:
   terminal_button(P.row(COMMANDS[n])[0]+("   ·   "+P.row(COMMANDS[n])[1] if company==0 else ""),submit.bind(P.row(COMMANDS[n])[0]),"test")
 else:
  prompt.clear()
  prompt.placeholder_text=P.row(COMMANDS[command])[0].get_slice(" ",0)+" …" if company==2 else P.t("Escribe el comando y pulsa Enter")
  prompt.grab_focus()
  terminal_button(P.t("Ejecutar"),submit_input,"go")
 terminal_button(P.t("Cancelar y volver a estudiar"),close_terminal,"back")

func console_page() -> Array:
 return [["title",P.row(COMMANDS[command])[1]],["text",symptom],["soft",P.t(FIRMS[company].help)]]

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
  world.reject(fault)
  save()
  say(console_page()+[["bad",P.t("Comando incorrecto · −5 puntos. Puedes cancelar y consultar {6}.")]])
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
 if terminal.visible:world.attend(-1)
 terminal.hide()
 big_map.hide()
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
 # Las respuestas van numeradas: 1 a 9 las elige sin ratón.
 if terminal.visible and not prompt.has_focus() and event is InputEventKey and event.pressed and not event.echo and Blocks.press(actions,event.keycode):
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
 var topics:=[P.t("¿Qué observaste al repetir el fallo?"),P.t("¿Cuándo empezó?"),P.t("¿Qué crees que lo provoca?")]
 var words:String=voice[0]+" "+(tx("Volvió a fallar. ","It failed again. ") if shift.record(ticket_id).get("returned",false) else "")+symptom
 var blocks:=[["speech",words]]
 if last>=0:blocks=[["soft","— "+topics[last]],["speech",testimony(last)]]
 if last==0:blocks.append(["good",tx("Pista fiable: lo vio con sus propios ojos.","Reliable clue: they saw it happen.")])
 panel(blocks)
 for k in topics.size():
  terminal_button(topics[k],ask.bind(k),"done" if questions & (1<<k) else "ask")
 if questions!=0:terminal_button(P.t("Pasar al diagnóstico"),begin_test,"go")
 terminal_button(P.t("Volver"),close_terminal,"back")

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

# Lo averiguado hasta ahora: lo que contó la persona y el resultado de cada prueba.
func clues() -> Array:
 var list:=[]
 var names:=[tx("Observó","Saw"),tx("Contexto","Context"),tx("Sospecha","Suspects")]
 for k in 3:
  if questions & (1<<k):list.append(["fact",names[k],testimony(k),[UI.MINT,UI.SKY,UI.GOLD][k]])
 for key in tested:
  list.append(["fact",tx("Prueba","Test"),P.row(Guide.EVIDENCE[key])[2 if key==cause else 3],UI.WHITE])
 return list

func journal() -> void:
 var blocks:=[["title",tx("Notas de Alex","Alex's notes")],["text",symptom]]+clues()
 if phase==Step.FIX:blocks.append(["good",P.t("Diagnóstico confirmado · ")+conclusion])
 panel(blocks)
 terminal_button(P.t("Volver"),close_terminal,"back")

func inspect(message:String="") -> void:
 if phase!=Step.TEST:return
 world.pose("usar")
 var blocks:=[["title",symptom]]+clues()
 if message!="":blocks.append(["bad",message])
 blocks.append(["soft",tx("Diagnostica con lo que sabes o asegúrate con una prueba. Equivocarte resta 5 puntos.","Diagnose from what you know, or make sure with a test. A wrong diagnosis costs 5 points.")])
 panel(blocks)
 var options:Array=Guide.CAUSES[incident].duplicate()
 options.sort()
 for key in options:
  if key not in tested:terminal_button(P.row(Guide.EVIDENCE[key])[1],diagnose.bind(key),"test","%d min"%routine.test_minutes())
 terminal_button(P.t("Elegir diagnóstico"),hypotheses,"go")
 patch_button()
 terminal_button(P.t("Volver"),close_terminal,"back")

func diagnose(choice:int) -> void:
 if phase!=Step.TEST or choice not in Guide.CAUSES[incident] or choice in tested:return
 tested.append(choice)
 advance_shift(routine.test_minutes())
 music.cue("medidor")
 save()
 inspect()

func hypotheses(message:String="") -> void:
 if phase!=Step.TEST:return
 var blocks:=[["title",tx("¿Qué está causando la falla?","What is causing the fault?")]]+clues()
 if message!="":blocks.append(["bad",message])
 panel(blocks)
 var options:Array=Guide.CAUSES[incident].duplicate()
 options.sort()
 for key in options:terminal_button(P.row(Guide.EVIDENCE[key])[0],confirm_cause.bind(key),"pick")
 terminal_button(P.t("Revisar pruebas"),inspect,"back")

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
 panel([["good",P.t("Diagnóstico confirmado · ")+conclusion],["speech",reply],["soft",note.text]])
 music.cue("acceso")
 terminal_button(tx("Continuar","Continue"),close_terminal,"go")


func refresh_options(relabel:=true) -> void:
 var here=world.spot()
 muted=P.values.mute
 music.muted=muted
 show_mute()
 world.set_zoom(P.values.zoom)
 if not relabel:return
 build()
 world.return_to(here)
 steer()
 refresh_hud()
 if reviewing:review()
