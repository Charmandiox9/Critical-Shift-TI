extends RefCounted
# Lo que Alex hace entre tickets: subir en ascensor, tomar café, adelantar tareas sin apuro y conversar.
# Cada cosa gasta minutos de la jornada, igual que una prueba.
const P=preload("res://scripts/preferencias.gd")
const Tools=preload("res://scripts/herramientas_3d.gd")
const Extra=preload("res://scripts/muebles_extra.gd")
const Blocks=preload("res://scripts/bloques.gd")
const CUP=7
const DRINK_MINUTES=10
const SERVE_MINUTES=5
const TALK_MINUTES=2
# Con café las pruebas tardan menos durante este tiempo.
const AWAKE_MINUTES=120
const TEST_AWAKE=20
# Confianza desde la que alguien ayuda de verdad.
const FRIEND=3
const PER_DAY=3
# Tareas de sala: texto y minutos. La última se hace con una persona.
const CHORES=[["Actualizar el equipo de %s","Update the computer in %s",15],["Ordenar los cables de %s","Tidy the cables in %s",10],
 ["Limpiar el teclado de %s","Clean the keyboard in %s",10],["Hacer el inventario de %s","Take inventory in %s",20],
 ["Llevarle un café a %s","Take a coffee to %s",0]]
const NEWS=[["Bien, aunque el lunes me sigue persiguiendo.","Good, though Monday is still chasing me."],["Con sueño. La cafetera es mi mejor colega.","Sleepy. The coffee machine is my best coworker."],
 ["Todo tranquilo por acá. Da hasta miedo.","All quiet here. It's almost scary."],["Con tres entregas para hoy, pero vamos bien.","Three deadlines today, but we're doing fine."],
 ["Mejor desde que arreglaste la impresora.","Better since you fixed the printer."],["Estrené silla. Es lo mejor que me ha pasado este mes.","I got a new chair. Best thing this month."],
 ["Cerrando pendientes. ¿Tú cómo vas con los tickets?","Closing tasks. How are your tickets going?"],["Subí por la escalera y me arrepentí en el segundo piso.","I took the stairs and regretted it by the second floor."],
 ["Hoy almorcé mirando la ciudad. Recomendado.","I had lunch looking at the city. Recommended."],["Ganando en el futbolín, perdiendo en los correos.","Winning at foosball, losing at email."]]
const TIPS=[["Los urgentes no esperan: si puedes, parte por esos.","Urgent ones can't wait: start there if you can."],["Lo que la gente vio suele ser cierto. Lo que sospecha, no tanto.","What people saw is usually true. What they suspect, not so much."],
 ["Con un café encima trabajas más rápido. Comprobado.","You work faster after a coffee. Proven."],["Lleva el cable y el destornillador: casi siempre sirven.","Carry the cable and the screwdriver: they nearly always help."],
 ["Lo normal puede quedar para mañana, pero mañana llega con más apuro.","Normal tickets can wait until tomorrow, but then they get more pressing."]]
var game
# Cada tarea: [tipo, sala o persona, hecha].
var tasks:=[]
var cup:=false
var showing:=false
var awake:=-1.0
var trust:={}
var met:=[]
var helped:=false
# Tickets que quedaron para mañana: [caso, avance].
var later:=[]

func setup(host) -> void:
 game=host

func t(es:String,en:String) -> String:
 return en if P.values.en else es

func line(pair:Array) -> String:
 return pair[1] if P.values.en else pair[0]

# --- Guardado ---

func snapshot() -> Dictionary:
 return {"tasks":tasks.duplicate(true),"cup":cup,"awake":awake,"trust":trust.duplicate(),"met":met.duplicate(),"helped":helped,"later":later.duplicate(true)}

func restore(saved:Variant) -> void:
 if not saved is Dictionary:saved={}
 tasks=[]
 for task in saved.get("tasks",[]):
  if task is Array and task.size()==3 and int(task[0]) in range(CHORES.size()):tasks.append([int(task[0]),int(task[1]),bool(task[2])])
 cup=bool(saved.get("cup",false))
 showing=cup
 awake=float(saved.get("awake",-1))
 trust={}
 for id in saved.get("trust",{}):trust[str(id)]=int(saved.trust[id])
 met=saved.get("met",[]).map(func(n):return int(n))
 helped=bool(saved.get("helped",false))
 later=[]
 for entry in saved.get("later",[]):
  if entry is Array and entry.size()==2 and entry[1] is Array:later.append([int(entry[0]),entry[1]])

# Dos tareas en salas abiertas y un café para alguien que trabaja hoy.
func begin_day() -> void:
 cup=false
 showing=false
 awake=-1.0
 met=[]
 helped=false
 tasks=[]
 var rooms:=range(1,game.plan.firm().rooms.size()).filter(func(r):return game.plan.is_open(r) and r!=game.plan.cafeteria())
 rooms.shuffle()
 var kinds:=range(CHORES.size()-1)
 kinds.shuffle()
 for i in PER_DAY-1:tasks.append([kinds[i],rooms[i],false])
 var people:=rooms.map(func(r):return game.plan.staff(r)).filter(func(id):return id>0)
 tasks.append([CHORES.size()-1,people.pick_random(),false])

# --- Tareas ---

func for_person(task:Array) -> bool:
 return task[0]==CHORES.size()-1

func name_of(task:Array) -> String:
 return line(CHORES[task[0]])%(game.Guide.NAMES[task[1]] if for_person(task) else game.title(task[1]))

# Dónde se hace: el primer equipo de la sala o el puesto de la persona.
func cell_of(task:Array) -> Vector2i:
 return game.plan.staff_cell(game.plan.firm().staff.find(task[1])) if for_person(task) else game.plan.item_cell(task[1],0)

func open_tasks() -> Array:
 return tasks.filter(func(task):return not task[2])

func done() -> int:
 return tasks.size()-open_tasks().size()

func summary() -> String:
 if tasks.is_empty():return ""
 var left:=open_tasks()
 if left.is_empty():return t("Sin apuro: todo listo","No rush: all done")
 var at:int=game.plan.level(cell_of(left[0]))
 return t("Sin apuro %d/%d: %s","No rush %d/%d: %s")%[done(),tasks.size(),name_of(left[0])]+"  ·  "+floor_name(at)

func complete(task:Array) -> void:
 task[2]=true
 game.performance.bonus+=1
 game.music.cue("cerrar",-6)

func work(task:Array) -> void:
 if task[2]:return
 var minutes:int=CHORES[task[0]][2]
 game.cooldown=0.9
 game.advance_shift(minutes)
 complete(task)
 game.note.text=name_of(task)+t("  ·  listo en %d min, +1 punto","  ·  done in %d min, +1 point")%minutes
 game.save()

# --- Café ---

func test_minutes() -> int:
 return TEST_AWAKE if game.shift.elapsed<awake else game.TEST_MINUTES

func coffee() -> void:
 game.scene(t("Cafetera","Coffee machine"),game.title(game.plan.cafeteria()),func():
  var root:=Node3D.new()
  Tools.coffee_cup(root)
  return root,7.0)
 game.say([["title",t("Recién molido","Freshly ground")],["text",t("Si lo tomas ahora, cada prueba tarda %d minutos en vez de %d durante las próximas dos horas. También puedes llevarle un vaso a alguien.","Drink it now and each test takes %d minutes instead of %d for the next two hours. You can also take a cup to someone.")%[TEST_AWAKE,game.TEST_MINUTES]]])
 if game.shift.elapsed<awake:game.terminal_button(t("Tomar otro café","Have another coffee"),drink,"ask","%d min"%DRINK_MINUTES)
 else:game.terminal_button(t("Tomar un café","Have a coffee"),drink,"go","%d min"%DRINK_MINUTES)
 if not cup:game.terminal_button(t("Llevar un vaso","Take a cup to go"),serve,"ask","%d min"%SERVE_MINUTES)
 game.terminal_button(P.t("Volver"),game.close_terminal,"back")

func drink() -> void:
 game.close_terminal()
 game.advance_shift(DRINK_MINUTES)
 awake=game.shift.elapsed+AWAKE_MINUTES
 game.music.cue("kit")
 game.note.text=t("Café tomado  ·  las pruebas tardan %d min hasta las %s","Coffee down  ·  tests take %d min until %s")%[TEST_AWAKE,game.shift.hour(awake)]
 game.save()

func serve() -> void:
 game.close_terminal()
 game.advance_shift(SERVE_MINUTES)
 cup=true
 showing=true
 game.music.cue("kit")
 game.update_kit()
 game.note.text=t("Llevas un café. Habla con alguien para dárselo.","You have a coffee. Talk to someone to hand it over.")
 game.save()

# --- Ascensor ---

func floor_name(at:int) -> String:
 return t("Piso %d","Floor %d")%(at+1)

func elevator() -> void:
 var here:int=game.level()
 game.scene(t("Ascensor","Elevator"),floor_name(here),Extra.elevator_model.bind(here,game.plan.levels()),0.34)
 game.say([["title",t("¿A qué piso vas?","Which floor?")]])
 for at in range(game.plan.levels()-1,-1,-1):
  if at==here:continue
  var names:=PackedStringArray()
  for room in game.plan.firm().floors[at]:
   if room>=0:names.append(game.title(room))
  var wanted:bool=game.plan.level(game.goal)==at and game.closed<game.total()
  game.terminal_button(floor_name(at)+"   ·   "+", ".join(names),ride.bind(at),"go" if wanted else "ask",t("Destino","Goal") if wanted else "")
 game.terminal_button(P.t("Volver"),game.close_terminal,"back")

func ride(at:int) -> void:
 game.close_terminal()
 game.world.put_player(game.plan.lift(at))
 if game.world.has_method("face"):game.world.face(game.plan.lift(at)+Vector2i(0,5))
 game.music.cue("acceso")
 game.doors()
 game.steer()

# --- Compañeros ---

func trust_of(id:int) -> int:
 return int(trust.get(str(id),0))

func friendly(id:int,more:int) -> void:
 trust[str(id)]=mini(9,trust_of(id)+more)

func closeness(id:int) -> String:
 var level:=trust_of(id)
 if level>=FRIEND:return t("Te ayuda con gusto","Glad to help you")
 return t("Te conoce un poco","Knows you a little") if level>0 else t("Apenas se conocen","You barely know each other")

func talk(id:int,blocks:=[]) -> void:
 game.world.attend(id)
 var place:int=game.world.room()
 game.scene(game.Guide.NAMES[id],game.title(place) if place>=0 else "",Callable(),1.0,id)
 game.say((blocks if not blocks.is_empty() else [["speech",t("Hola, Alex. ¿Qué tal?","Hi, Alex. How's it going?")]])+[["soft",closeness(id)]])
 if cup:game.terminal_button(t("Darle el café","Hand over the coffee"),give.bind(id),"go")
 game.terminal_button(t("¿Cómo va todo?","How's everything?"),chat.bind(id),"done" if id in met else "ask","" if id in met else "%d min"%TALK_MINUTES)
 if can_help(id):game.terminal_button(t("¿Me ayudas con el caso de ahora?","Can you help with my current case?"),help.bind(id),"ask",t("1 vez al día","once a day"))
 else:game.terminal_button(t("¿Algún consejo?","Any advice?"),talk.bind(id,[["speech",line(TIPS[(id+game.day)%TIPS.size()])]]),"ask")
 game.terminal_button(t("Chocar los cinco","High five"),greet.bind(id),"ask")
 game.terminal_button(t("Seguir trabajando","Back to work"),game.close_terminal,"back")

func chat(id:int) -> void:
 if id not in met:
  met.append(id)
  friendly(id,1)
  game.advance_shift(TALK_MINUTES)
  game.save()
 talk(id,[["speech",line(NEWS[(id*3+game.day+game.cycle)%NEWS.size()])]])

func greet(id:int) -> void:
 game.music.cue("raton")
 talk(id,[["speech",t("¡Esa es la actitud!","That's the spirit!")]])
 game.world.attend(id,"saludar")

func give(id:int) -> void:
 if not cup:return
 cup=false
 showing=false
 friendly(id,2)
 game.update_kit()
 var blocks:=[["speech",t("¿Para mí? Justo lo que necesitaba. Te debo una.","For me? Just what I needed. I owe you one.")]]
 for task in open_tasks():
  if for_person(task) and task[1]==id:
   complete(task)
   blocks.append(["good",t("Tarea lista: +1 punto.","Task done: +1 point.")])
 game.save()
 talk(id,blocks)

# Alguien de confianza descarta una causa falsa sin gastar tiempo.
func can_help(id:int) -> bool:
 return trust_of(id)>=FRIEND and not helped and game.ticket_id>=0 and game.phase==game.Step.TEST and (not game.remote or game.desk.logs_seen) and not wrong().is_empty()

func wrong() -> Array:
 return game.options_of(game.ticket_id).filter(func(key):return key!=game.cause and key not in game.tested)

func help(id:int) -> void:
 if not can_help(id):return
 helped=true
 var key:int=wrong().pick_random()
 game.tested.append(key)
 game.save()
 talk(id,[["speech",t("Eso me pasó una vez. Revisé y no era «%s». Descártalo.","That happened to me once. I checked, and it wasn't “%s”. Rule it out.")%game.cause_name(key)],["good",t("Quedó en tus notas.","Added to your notes.")]])

# --- Qué hay a mano ---

# Lo que Alex puede usar aquí aparte de su destino: {"label","go"} o vacío.
func at_hand() -> Dictionary:
 var plan=game.plan
 if game.near_pc():return {"label":t("PC de Alex","Alex’s PC"),"go":game.use_pc}
 var here:int=game.level()
 if here<0:return {}
 if plan.levels()>1 and game.world.near(plan.lift(here)):return {"label":t("Ascensor","Elevator"),"go":elevator}
 if game.world.near(plan.coffee()):return {"label":t("Café","Coffee"),"go":coffee}
 for task in open_tasks():
  if not for_person(task) and game.world.near(cell_of(task)):return {"label":name_of(task),"go":work.bind(task)}
 var id:int=game.world.neighbor()
 if id>0:return {"label":t("Hablar con ","Talk to ")+game.Guide.NAMES[id],"go":talk.bind(id)}
 return {}
