extends RefCounted

const P=preload("res://scripts/preferencias.gd")
# El reloj avanza un minuto por segundo real. elapsed son los minutos desde las 8:00.
const LIMITS=[120,240,360]
const OPENS=8*60
# Minutos de jornada: a las 18:00 se puede cerrar.
const DAY=600
const COLORS=[Color("ff918c"),Color("ffd278"),Color("83e5dc")]
var elapsed:=0.0
var cases:Dictionary={}

func begin(queue:Array,closed:int,legacy:=false) -> void:
 elapsed=0.0
 cases.clear()
 # Llegan cinco repartidos hasta las 14:00. Las partidas anteriores traían tres.
 var fresh:=3 if queue.size()<5 else 5
 var times:=[0,randi_range(30,45),randi_range(65,90)] if fresh==3 else [0,randi_range(20,45),randi_range(90,130),randi_range(180,230),randi_range(290,350)]
 var levels:=[0,1,2] if fresh==3 else [0,1,1,2,2]
 levels.shuffle()
 # Lo que viene de ayer se suma a los nuevos y abre la jornada.
 var old:=maxi(0,queue.size()-fresh)
 if old>0:times[0]=randi_range(15,30)
 for i in old:
  times.push_front(0)
  levels.push_front(0)
 for i in queue.size():
  var arrival:int=0 if legacy or i<=closed else times[i]
  cases[str(queue[i])]={"at":arrival,"priority":levels[i],"duration":-1,"data":[],"draft":""}

func restore(queue:Array,closed:int,saved:Variant) -> void:
 # Older careers already exposed all three requests.
 begin(queue,closed,true)
 if not saved is Dictionary or not saved.get("cases") is Dictionary:return
 for key in queue:
  var entry=saved.cases.get(str(key))
  if not entry is Dictionary or not entry.get("data") is Array:return
  if int(entry.get("priority",-1)) not in [0,1,2] or not entry.has("at") or not entry.has("duration"):return
  if not entry.get("draft") is String:return
 elapsed=maxf(0,float(saved.get("elapsed",0)))
 cases=saved.cases.duplicate(true)

func snapshot() -> Dictionary:
 return {"elapsed":elapsed,"cases":cases.duplicate(true)}

func record(key:int) -> Dictionary:
 return cases[str(key)]

func arrived(key:int) -> bool:
 return elapsed>=record(key).at

# Minuto en que vence. Lo normal vence como tarde al cierre, salvo que haya llegado después.
func due(key:int) -> float:
 var item:=record(key)
 var limit:float=item.at+LIMITS[int(item.priority)]
 return minf(limit,DAY) if int(item.priority)==2 and item.at<DAY-60 else limit

func allowed(key:int) -> int:
 return int(due(key)-record(key).at)

func remaining(key:int) -> int:
 return ceili(due(key)-elapsed)

# Hora del reloj para un minuto de la jornada.
func hour(minute:float) -> String:
 var n:=OPENS+int(minute)
 return "%d:%02d"%[n/60,n%60]

func hours() -> float:
 return (OPENS+elapsed)/60.0

func priority(key:int) -> String:
 var level:=int(record(key).priority)
 return (["Urgent","High","Normal"] if P.values.en else ["Urgente","Alta","Normal"])[level]

func color(key:int) -> Color:
 return COLORS[int(record(key).priority)]

func stamp(seconds:float) -> String:
 var n:=ceili(absf(seconds))
 return "%d:%02d h"%[n/60,n%60] if n>=60 else "%d min"%n

func timing(key:int) -> String:
 var item:=record(key)
 if item.get("missed",false):return "Unattended" if P.values.en else "Sin atender"
 if item.duration>=0:
  if item.get("late",false):
   return ("Late " if P.values.en else "Tarde ")+stamp(item.duration)
  return ("On time " if P.values.en else "A tiempo ")+stamp(item.duration)
 var left:=remaining(key)
 if left<=0:return ("Overdue " if P.values.en else "Vencido ")+stamp(left)
 return stamp(left)

func finish(key:int) -> bool:
 var item:=record(key)
 item.duration=ceili(elapsed-item.at)
 item.late=remaining(key)<=0
 item.data=[]
 item.draft=""
 return item.late
