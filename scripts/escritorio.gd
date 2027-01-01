extends Control

const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Blocks=preload("res://scripts/bloques.gd")
const Skyline=preload("res://scripts/skyline.gd")
const ICONS=preload("res://assets/ui/apps.svg")
const APPS=["tickets","chat","mail","logs","console","guide"]
const START=[Vector2(156,48),Vector2(330,60),Vector2(214,66),Vector2(388,52),Vector2(272,64),Vector2(180,58)]
const SIZE=Vector2(850,584)
var pc
var windows:Dictionary={}
var tasks:Dictionary={}
var active:=""
var drag:=""
var grab:=Vector2.ZERO
var bar:HBoxContainer
var content:VBoxContainer
var footer:HBoxContainer
var options:GridContainer
var editor:LineEdit
var draft:=""
var clock_label:Label
var ticker:Label
var passive:=false
var ticket_list:=false
var mail_list:=false

func t(es:String,en:String) -> String:
 return en if P.values.en else es

func title(app:String) -> String:
 return [t("Tickets","Tickets"),"Chat",t("Correo","Mail"),t("Registros","Logs"),t("Consola","Console"),t("Manual","Manual")][APPS.find(app)]

func icon(app:String) -> AtlasTexture:
 var a:=AtlasTexture.new()
 a.atlas=ICONS
 a.region=Rect2(32*APPS.find(app),0,32,32)
 a.filter_clip=true
 return a

func label(parent:Control,s:String,px:=17,color:=UI.WHITE) -> Label:
 return UI.text(parent,s,px,color,"bold" if px>=18 else "")

func button(parent:Control,s:String,fn:Callable) -> Button:
 var b:=Button.new()
 b.text=s
 UI.button(b)
 b.pressed.connect(fn)
 parent.add_child(b)
 return b

func clear(parent:Node) -> void:
 for child in parent.get_children():
  parent.remove_child(child)
  child.queue_free()

func enter(host) -> void:
 pc=host
 pc.terminal_open=true
 pc.world.pose("teclear")
 pc.music.cue("terminal")
 draft=pc.shift.record(pc.ticket_id).draft if pc.ticket_id>=0 else ""
 ticket_list=false
 mail_list=false
 show()
 Skyline.new().setup(self,pc.company)
 var top:=Panel.new()
 top.add_theme_stylebox_override("panel",UI.solid(Color("0c152af0")))
 add_child(top)
 top.size=Vector2(1280,40)
 var line:=HBoxContainer.new()
 line.add_theme_constant_override("separation",18)
 top.add_child(line)
 line.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 line.offset_left=19
 line.offset_right=-19
 label(line,"SHIFT OS",18,UI.MINT)
 label(line,pc.FIRMS[pc.company].name+"   ·   "+t("Soporte TI","IT Support"),16,UI.SOFT).size_flags_horizontal=SIZE_EXPAND_FILL
 ticker=UI.chip(line,"",UI.MINT,15)
 clock_label=label(line,"",16)
 for part in line.get_children():part.size_flags_vertical=SIZE_SHRINK_CENTER
 update_clock()
 for i in APPS.size():
  var app:String=APPS[i]
  var b:=button(self,title(app),launch.bind(app))
  b.position=Vector2(16,54+i*98)
  b.size=Vector2(122,86)
  b.icon=icon(app)
  b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
  b.add_theme_font_size_override("font_size",16)
  b.add_theme_stylebox_override("normal",UI.solid(Color("0d172cce"),8))
 var task_panel:=Panel.new()
 task_panel.add_theme_stylebox_override("panel",UI.solid(Color("0e172efa")))
 task_panel.position=Vector2(0,652)
 task_panel.size=Vector2(1280,68)
 add_child(task_panel)
 var home:=button(task_panel,t("Escritorio","Desktop"),minimize_all)
 home.position=Vector2(12,10)
 home.size=Vector2(145,48)
 home.icon=UI.glyph(UI.Glyph.WINDOW)
 bar=HBoxContainer.new()
 bar.position=Vector2(169,10)
 task_panel.add_child(bar)
 var leave:=button(task_panel,t("Salir del PC","Sign out")+"  ·  Esc",pc.close_terminal)
 leave.position=Vector2(1073,10)
 leave.size=Vector2(194,48)
 launch("mail" if pc.reviewing else "tickets")

func update_clock() -> void:
 ticker.text=pc.shift_status()
 ticker.visible=ticker.text!=""
 UI.tint(ticker,pc.shift.color(pc.ticket_id) if pc.ticket_id>=0 else UI.MINT)
 clock_label.text=t("Día ","Day ")+str(pc.day)+"   ·   %d/%d "%[pc.closed,pc.total()]+t("resueltos","solved")+"   ·   "+pc.shift.hour(pc.shift.elapsed)

func new_assignment() -> void:
 for app in ["chat","logs","console","guide"]:
  if windows.has(app):close_app(app)
 draft=""

func refresh_timers(arrival:bool) -> void:
 update_clock()
 if arrival:
  # Refresh lists in place without taking focus from the console or chat.
  var previous:=content
  var previous_footer:=footer
  var previous_options:=options
  passive=true
  if ticket_list and windows.has("tickets"):ticket_view(-1)
  if mail_list and windows.has("mail"):mail_view(-1)
  passive=false
  content=previous
  footer=previous_footer
  options=previous_options
 if not windows.has("tickets"):return
 for node in windows.tickets.get_node("Box/Scroll/Body").get_children():
  if node.has_meta("request"):update_time(node,node.get_meta("request"))

func update_time(node:Control,i:int) -> void:
 var key:int=pc.queue[i]
 var mark:Label=node.get_meta("clock")
 mark.text=pc.shift.priority(key)+"  "+pc.shift.timing(key)
 UI.tint(mark,pc.shift.color(key) if i>=pc.closed else Color("b6bfd5"))

func leave() -> void:
 hide()
 drag=""
 active=""
 windows.clear()
 tasks.clear()
 editor=null
 clear(self)

func focus_app(app:String) -> void:
 active=app
 if not app.is_empty():
  windows[app].show()
  move_child(windows[app],-1)
 for key in tasks:
  tasks[key].add_theme_stylebox_override("normal",UI.box("selected" if key==app else "key",5))
  tasks[key].modulate=Color.WHITE if windows[key].visible else Color("9ea7ca")
  # Las ventanas de atrás se apagan: se lee una a la vez.
  windows[key].self_modulate=Color.WHITE if key==app else Color("a4adc4")
  windows[key].get_node("Box").modulate=Color.WHITE if key==app else Color(1,1,1,0.45)

func minimize_all() -> void:
 for win in windows.values():win.hide()
 focus_app("")

func minimize(app:String) -> void:
 windows[app].hide()
 var next:=""
 var last:=-1
 for key in windows:
  if windows[key].visible and windows[key].get_index()>last:
   next=key
   last=windows[key].get_index()
 focus_app(next)

func close_app(app:String) -> void:
 minimize(app)
 windows[app].queue_free()
 tasks[app].queue_free()
 windows.erase(app)
 tasks.erase(app)
 if app=="console":
  editor=null
  set_draft("")

func task_click(app:String) -> void:
 if active==app:minimize(app)
 elif app=="tickets":ticket_view(-1)
 else:focus_app(app)

func _input(event:InputEvent) -> void:
 if not visible:return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  if not event.pressed:
   drag=""
   return
  for i in range(get_child_count()-1,-1,-1):
   var win=get_child(i)
   if not win.visible or not win.has_meta("app") or not win.get_global_rect().has_point(event.position):continue
   var key:String=win.get_meta("app")
   focus_app(key)
   grab=event.position-win.position
   if grab.y<58 and grab.x<win.size.x-120:drag=key
   break
 if event is InputEventMouseMotion and drag!="" and windows.has(drag):
  var win:Control=windows[drag]
  win.position=(event.position-grab).clamp(Vector2(0,40),Vector2(1280,652)-win.size)
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode==KEY_ESCAPE:
   pc.close_terminal()
   get_viewport().set_input_as_handled()
  elif event.keycode==P.values["keys"][6] and (event.keycode==KEY_F1 or not (is_instance_valid(editor) and editor.has_focus())):
   launch("guide")
   get_viewport().set_input_as_handled()
  elif event.keycode==P.values["keys"][7] and pc.remote and (event.keycode==KEY_F2 or not (is_instance_valid(editor) and editor.has_focus())):
   pc.desk.notes()
   get_viewport().set_input_as_handled()
  elif active!="" and not (is_instance_valid(editor) and editor.has_focus()) and Blocks.press(windows[active].get_node("Box/Choices"),event.keycode):
   get_viewport().set_input_as_handled()
  elif event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN] and active!="":
   var scroll:ScrollContainer=windows[active].get_node("Box/Scroll")
   scroll.scroll_vertical+=250 if event.keycode==KEY_PAGEDOWN else -250
   get_viewport().set_input_as_handled()

func make_window(app:String) -> void:
 var frame:=PanelContainer.new()
 frame.set_meta("app",app)
 frame.add_theme_stylebox_override("panel",UI.box("screen",12))
 frame.position=START[APPS.find(app)]
 frame.size=SIZE
 add_child(frame)
 windows[app]=frame
 var column:=VBoxContainer.new()
 column.name="Box"
 column.add_theme_constant_override("separation",10)
 frame.add_child(column)
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",10)
 column.add_child(row)
 var logo:=TextureRect.new()
 logo.texture=icon(app)
 logo.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
 row.add_child(logo)
 var nameplate:=label(row,title(app),21,UI.MINT)
 nameplate.size_flags_horizontal=SIZE_EXPAND_FILL
 for action in [["−",minimize],["×",close_app]]:
  var b:=button(row,action[0],action[1].bind(app))
  b.custom_minimum_size=Vector2(46,40)
  b.add_theme_font_size_override("font_size",21)
  b.tooltip_text=t("Minimizar","Minimize") if action[0]=="−" else t("Cerrar","Close")
 var scroll:=ScrollContainer.new()
 scroll.name="Scroll"
 scroll.size_flags_vertical=SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.follow_focus=true
 column.add_child(scroll)
 var body:=VBoxContainer.new()
 body.name="Body"
 body.size_flags_horizontal=SIZE_EXPAND_FILL
 body.add_theme_constant_override("separation",8)
 scroll.add_child(body)
 # Las opciones quedan fuera del texto que se desplaza: siempre se ven.
 var grid:=GridContainer.new()
 grid.name="Choices"
 grid.add_theme_constant_override("h_separation",10)
 grid.add_theme_constant_override("v_separation",6)
 column.add_child(grid)
 var foot:=HBoxContainer.new()
 foot.name="Foot"
 foot.alignment=BoxContainer.ALIGNMENT_END
 foot.add_theme_constant_override("separation",10)
 column.add_child(foot)
 if not passive:UI.appear(frame,true)
 var task:=button(bar,title(app),task_click.bind(app))
 task.icon=icon(app)
 task.custom_minimum_size=Vector2(141,48)
 task.add_theme_font_size_override("font_size",15)
 tasks[app]=task

func render(app:String) -> void:
 if not windows.has(app):make_window(app)
 if app=="tickets":ticket_list=false
 if app=="mail":mail_list=false
 if not passive:focus_app(app)
 content=windows[app].get_node("Box/Scroll/Body")
 footer=windows[app].get_node("Box/Foot")
 clear(content)
 options=windows[app].get_node("Box/Choices")
 clear(footer)
 clear(options)
 content.get_parent().scroll_vertical=0

func body_text(s:String) -> void:
 var panel:=PanelContainer.new()
 panel.add_theme_stylebox_override("panel",UI.card(Blocks.DARK,14,8,Color("2b3a5c")))
 content.add_child(panel)
 UI.prose(panel,s,17).add_theme_constant_override("line_spacing",4)

func show_blocks(blocks:Array) -> void:
 Blocks.fill(content,blocks)

# Resultado del caso recién cerrado, arriba de la lista.
func announce(s:String) -> void:
 show_blocks([["good",s]])
 content.move_child(content.get_child(-1),0)

func action(s:String,fn:Callable,look:="",tag:="") -> Button:
 if look=="back":return Blocks.exit(footer,s,fn)
 var b:=Blocks.choice(options,s,fn,look,tag)
 options.columns=2 if options.get_child_count()>3 else 1
 return b

func command_input() -> void:
 editor=LineEdit.new()
 editor.placeholder_text=t("Comando de diagnóstico","Diagnostic command")
 editor.text=draft
 editor.custom_minimum_size.y=46
 editor.add_theme_stylebox_override("normal",UI.box("selected",9))
 editor.add_theme_color_override("font_color",UI.MINT)
 editor.add_theme_font_override("font",UI.font("mono"))
 editor.add_theme_font_size_override("font_size",18)
 content.add_child(editor)
 editor.text_changed.connect(set_draft)
 editor.text_submitted.connect(run_command)
 editor.grab_focus()
 editor.caret_column=draft.length()
 action(t("Ejecutar","Run"),submit,"test","%d min"%pc.routine.test_minutes())

func set_draft(value:String) -> void:
 draft=value
 if pc.ticket_id>=0:pc.shift.record(pc.ticket_id).draft=value

func submit() -> void:
 run_command(editor.text)

func run_command(value:String) -> void:
 if value.strip_edges().is_empty():return
 set_draft("")
 pc.music.cue("tecla")
 pc.desk.execute(value)

func ticket_name(i:int) -> String:
 var key:int=pc.queue[i]
 return "#%03d   %s"%[key+1,pc.title(pc.Tickets.CASES[key][0])]

# Dónde se atiende y si volvió de ayer.
func ticket_marks(i:int) -> Array:
 var key:int=pc.queue[i]
 var marks:=[[t("Remoto","Remote"),UI.SKY] if key in pc.Guide.REMOTE else [t("Presencial","On site"),UI.SOFT]]
 if pc.shift.record(key).get("returned",false):marks.append([t("Reabierto","Reopened"),UI.RED])
 if pc.shift.record(key).get("carried",false):marks.append([t("De ayer","From yesterday"),UI.GOLD])
 return marks

# Título del ticket con sus etiquetas. La primera es el reloj y se actualiza sola.
func ticket_head(i:int) -> void:
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",8)
 content.add_child(row)
 label(row,ticket_name(i),20).size_flags_horizontal=SIZE_EXPAND_FILL
 row.set_meta("clock",UI.chip(row,"",UI.SOFT))
 row.set_meta("request",i)
 update_time(row,i)
 for mark in ticket_marks(i)+[[state_name(i),UI.MINT]]:UI.chip(row,mark[0],mark[1])

func state_name(i:int) -> String:
 if i<pc.closed:return t("Resuelto","Resolved")
 if i>pc.closed:
  if not pc.shift.record(pc.queue[i]).data.is_empty():return t("En pausa","On hold")
  return t("En cola","Queued")
 return [t("Asignado","Assigned"),t("Diagnóstico","Testing"),t("Intervención","Repair")][pc.phase]

func ticket_view(i:int) -> void:
 if i>=0 and not pc.shift.arrived(pc.queue[i]):return
 render("tickets")
 ticket_list=i==-1
 if i==-1:
  label(content,t("Bandeja de soporte","Support queue"),19)
  for j in pc.queue.size():
   if not pc.shift.arrived(pc.queue[j]):continue
   var key:int=pc.queue[j]
   var b:=Blocks.entry(content,ticket_view.bind(j),pc.shift.color(key) if j>=pc.closed else Color("53607f"),ticket_name(j),P.t(pc.Tickets.CASES[key][3]),[["",UI.SOFT]]+ticket_marks(j)+[[state_name(j),UI.MINT if j<=pc.closed else UI.SOFT]],j==pc.closed)
   b.set_meta("request",j)
   update_time(b,j)
   if j<pc.closed:b.modulate.a=0.7
  if pc.reviewing:
   action(t("Abrir ofertas en Correo","View offers in Mail"),mail_view.bind(-1),"go")
  elif pc.waiting():
   show_blocks([["soft",t("No hay solicitudes pendientes por ahora.","No requests waiting right now.")]])
   action(t("Adelantar hasta el próximo ticket","Skip to next ticket"),pc.wait_for_ticket,"go")
  elif pc.closed==pc.total():
   action(t("Cerrar jornada","End shift"),end_shift,"go")
  else:
   action(t("Continuar el ticket activo","Continue active ticket"),continue_case,"go")
  if not pc.reviewing and pc.closed<pc.total() and pc.can_close():
   action(t("Cerrar la jornada con %d pendientes","End shift with %d pending")%(pc.total()-pc.closed),confirm_close,"patch")
  return
 ticket_head(i)
 var entry:Dictionary=pc.shift.record(pc.queue[i])
 show_blocks([["text",P.t(pc.Tickets.CASES[pc.queue[i]][3])],
  ["fact",t("Llegada","Received"),pc.shift.hour(entry.at),UI.SKY],
  ["fact",t("Límite","Due"),pc.shift.hour(pc.shift.due(pc.queue[i]))+t("   Fuera de plazo resta 5 puntos","   A late fix costs 5 points"),UI.GOLD]])
 if i==pc.closed:
  show_blocks([["soft",pc.stage_text+".  "+progress_text()]])
  action(t("Continuar","Continue"),continue_case,"go")
 elif i>pc.closed:
  show_blocks([["soft",t("Conservarás las pistas del caso actual. Ambos plazos seguirán corriendo.","Your current findings are saved. Both timers keep running.")]])
  action(t("Atender ahora","Work on this ticket"),pc.change_ticket.bind(i),"go")
 action(t("Ver correo","View email"),mail_view.bind(i),"back")
 action(t("Todos los tickets","All tickets"),ticket_view.bind(-1),"back")

func confirm_close() -> void:
 render("tickets")
 label(content,t("¿Cerrar la jornada?","End the shift?"),19)
 var tomorrow:=0
 var lost:=0
 for key in pc.queue.slice(pc.closed):
  if int(pc.shift.record(key).priority)==2 and pc.day<5:tomorrow+=1
  else:lost+=1
 var blocks:=[]
 if tomorrow>0:blocks.append(["text",t("Quedan para mañana, sin perder puntos: %d.","Moved to tomorrow, at no cost: %d.")%tomorrow])
 if lost>0:blocks.append(["bad",t("Sin atender, −5 puntos cada uno: %d.","Unattended, −5 points each: %d.")%lost])
 show_blocks(blocks)
 action(t("Cerrar la jornada","End shift"),end_shift,"go")
 action(t("Seguir trabajando","Keep working"),ticket_view.bind(-1),"back")

func end_shift() -> void:
 if not pc.can_close():return
 pc.close_terminal()
 pc.end_shift()

func progress_text() -> String:
 if not pc.remote:return t("Acércate a la marca en la oficina.","Follow the marker in the office.")
 if pc.phase==pc.Step.FIX:return pc.conclusion
 if not pc.questions:return t("Pregunta al usuario qué ocurrió.","Ask the user what happened.")
 if not pc.desk.logs_seen:return t("Revisa los registros del puesto.","Check the workstation logs.")
 if not pc.tested.is_empty():return t("Elige una causa o gasta tiempo en otra prueba.","Pick a cause or spend time on another test.")
 return t("Compara el chat con los registros. Prueba algo o elige una causa.","Compare the chat with the logs. Run a test or pick a cause.")

func continue_case() -> void:
 if not pc.remote:
  pc.close_terminal()
  return
 if pc.phase==pc.Step.FIX:pc.desk.solutions()
 elif not pc.questions:launch("chat")
 elif not pc.desk.logs_seen:launch("logs")
 elif not pc.tested.is_empty():pc.desk.hypotheses()
 else:launch("console")

func mail_view(i:int) -> void:
 if i>=0 and not pc.shift.arrived(pc.queue[i]):return
 render("mail")
 mail_list=i==-1
 if i==-1:
  label(content,t("Entrada","Inbox"),19)
  UI.text(content,"alex@"+str(pc.FIRMS[pc.company].name).to_lower().replace(" ","")+".local",15,UI.SOFT)
  if pc.reviewing:pc.jobs.inbox(self)
  Blocks.entry(content,mail_view.bind(-2),UI.SKY,t("Operaciones","Operations"),t("Plan de hoy y reglas de la jornada","Today's plan and shift rules"),[])
  for j in pc.queue.size():
   if not pc.shift.arrived(pc.queue[j]):continue
   var key:int=pc.queue[j]
   var status:=[t("Sin responder","Unanswered"),UI.GOLD]
   if j<pc.closed:status=[t("Cerrado","Closed"),UI.SOFT]
   elif pc.acknowledged & (1<<j):status=[t("Respondido","Replied"),UI.MINT]
   var b:=Blocks.entry(content,mail_view.bind(j),status[1],pc.Guide.NAMES[pc.requester(key)]+"   ·   "+pc.title(pc.Tickets.CASES[key][0]),P.t(pc.Tickets.CASES[key][3]),[status])
   if j<pc.closed:b.modulate.a=0.7
  return
 if i==-2:
  label(content,t("Plan de hoy","Today's plan"),19)
  body_text(t("Alex, hoy tienes %d solicitudes entre las 8:00 y las 18:00. Elige el orden según la urgencia. Cada cierre fuera de plazo resta 5 puntos.\n\n• Desde las 18:00 puedes cerrar la jornada. Lo normal queda para mañana; lo urgente y lo alto sin atender restan 5 puntos.\n• Cada prueba gasta %d minutos y cada hipótesis equivocada resta 5 puntos. Si las pistas son claras, puedes diagnosticar sin probar.\n• En la mochila caben %d herramientas. Cámbialas gratis en Soporte TI o pide una desde cualquier sala por %d minutos.\n• Una vez por jornada, hasta el día 4, puedes dejar un arreglo provisional. Es rápido, pero baja la satisfacción y el caso suele volver al día siguiente como urgente.\n\n","Alex, you have %d requests between 8:00 and 18:00 today. Choose their order by urgency. Each late resolution costs 5 points.\n\n• From 18:00 you can end the shift. Normal tickets move to tomorrow; unattended urgent and high ones cost 5 points.\n• Each test takes %d minutes and each wrong theory costs 5 points. If the clues are clear, you can diagnose without testing.\n• Your backpack holds %d tools. Swap them for free in IT Support, or have one delivered anywhere in %d minutes.\n• Once per shift, up to day 4, you can apply a temporary fix. It is quick, but it lowers satisfaction and the issue often returns the next day as urgent.\n\n")%[pc.total(),pc.TEST_MINUTES,pc.BAG,pc.FETCH_MINUTES]+P.t(pc.FIRMS[pc.company].help))
  show_blocks([["title",t("Tareas sin apuro: +1 punto cada una","No-rush tasks: +1 point each")]])
  for task in pc.routine.tasks:show_blocks([["good" if task[2] else "soft",pc.routine.name_of(task)+"   ·   "+pc.routine.floor_name(pc.plan.level(pc.routine.cell_of(task)))]])
 else:
  var key:int=pc.queue[i]
  var room:int=pc.Tickets.CASES[key][0]
  var author:int=pc.requester(key)
  ticket_head(i)
  show_blocks([["say",pc.Guide.NAMES[author]+"   ·   "+pc.title(room),P.t(pc.Guide.VOICES[author][0])+" "+P.t(pc.Tickets.CASES[key][3]),false]])
  if pc.acknowledged & (1<<i):
   show_blocks([["say","Alex",t("Recibido. Te aviso cuando esté resuelto.","Got it. I'll let you know when it's fixed."),true]])
  elif i>=pc.closed:
   action(t("Responder que recibiste la solicitud","Acknowledge request"),reply.bind(i),"ask")
  if i<pc.closed:show_blocks([["good",t("Servicio restablecido. Ticket cerrado.","Service restored. Ticket closed.")]])
  action(t("Abrir ticket","Open ticket"),ticket_view.bind(i))
 action(t("Volver a entrada","Back to inbox"),mail_view.bind(-1),"back")

func reply(i:int) -> void:
 pc.acknowledged|=1<<i
 pc.music.cue("aviso",-8)
 pc.save()
 mail_view(i)

func launch(app:String) -> void:
 if app=="tickets":
  ticket_view(-1)
  return
 if app=="mail":
  mail_view(-1)
  return
 if app=="guide" and not pc.remote:
  render(app)
  var pages:=[["title",t("Comandos de esta empresa","Commands used at this company")],["soft",P.t(pc.FIRMS[pc.company].help)]]
  for key in pc.FIRMS[pc.company].jobs:
   if key>=0:
    var row:=P.row(pc.COMMANDS[key])
    pages.append(["cmd",row[0],row[1]])
  show_blocks(pages)
  return
 if not pc.remote:
  render(app)
  show_blocks([["title",t("No hay una sesión remota activa","No active remote session")],["soft",pc.stage_text]])
  action(t("Ver tickets","View tickets"),ticket_view.bind(-1),"go")
  return
 if app=="guide":
  pc.desk.manual()
  action(t("Notas de Alex","Alex’s notes"),pc.desk.notes,"back")
 elif app=="chat":
  pc.desk.chat()
 elif app=="logs" and pc.questions!=0:
  pc.desk.logs()
 elif app=="console" and pc.phase==pc.Step.FIX:
  pc.desk.solutions()
 elif app=="console" and pc.desk.logs_seen:
  pc.desk.console()
 else:
  render(app)
  show_blocks([["title",progress_text()]])
  action(t("Continuar","Continue"),continue_case,"go")

func remote_view(app:String,blocks:Array) -> void:
 render(app)
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",12)
 content.add_child(row)
 UI.text(row,ticket_name(pc.closed)+"   ·   "+pc.desk.person(),16,UI.SOFT).size_flags_horizontal=SIZE_EXPAND_FILL
 Blocks.steps(row,pc.desk.stages(),pc.desk.stage())
 show_blocks(blocks)
 # Un chat se lee desde el último mensaje.
 if app=="chat":
  await get_tree().process_frame
  await get_tree().process_frame
  if is_instance_valid(row) and row.is_inside_tree():row.get_parent().get_parent().scroll_vertical=99999

func remote_action(s:String,fn:Callable,look:="",tag:="") -> void:
 if fn==pc.close_terminal:
  action(t("Volver a tickets","Back to tickets"),ticket_view.bind(-1),"back")
 elif fn==pc.desk.dashboard:
  action(t("Ver progreso","View progress"),fn,look)
 else:action(s,fn,look,tag)
