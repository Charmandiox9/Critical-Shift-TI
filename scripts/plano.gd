extends RefCounted
# Planta de una sede en casillas. No sabe cómo se dibuja: sirve igual para un mundo 2D o 3D.
# Los pisos del edificio van uno al lado del otro, separados por GAP casillas vacías: cada casilla dice en qué piso está.
const FIRMS=preload("res://assets/oficina/sedes.gd").FIRMS
const COMMON=["puesto","soporte","recepcion","reunion","gerencia","silla","planta","rack","switch","impresora","cajas","archivo","pizarra","cafe","sofa","router","puerta","muro_izq","muro_der","ventana_izq","ventana_der","banco"]
const PEOPLE=["alex_ti","ines_recepcion","luis_finanzas","sol_diseno","omar_operaciones","eva_gerencia","luz_sistemas","nico_ventas","ana_rrhh"]
const LOCKED_FLOOR=3
const CORRIDOR_FLOOR=4
# Salas por lado de cada piso.
const WIDE=2
const GAP=20
# Compañeros que no piden tickets: del 9 en adelante. Solo se ven en 3D.
const EXTRAS=8
var company:=0
var day:=1

func _init(firm:int,today:int) -> void:
 company=firm
 day=today

func firm() -> Dictionary:
 return FIRMS[company]

func side() -> int:
 return firm().size_cells

# --- Pisos ---

func levels() -> int:
 return firm().floors.size()

func span() -> int:
 return side()*WIDE

# Esquina de un piso.
func base(level:int) -> Vector2i:
 return Vector2i(level*(span()+GAP),0)

# Piso de una casilla, desde 0; -1 entre un piso y otro.
func level(c:Vector2i) -> int:
 if c.x<0 or c.y<0 or c.y>=span() or c.x>=size().x or c.x%(span()+GAP)>=span():return -1
 return int(c.x/(span()+GAP))

func room_level(room:int) -> int:
 for i in levels():
  if room in firm().floors[i]:return i
 return -1

# Casilla frente al ascensor: el mismo lugar en todos los pisos.
func lift(at:int) -> Vector2i:
 return base(at)+Vector2i(side(),0)

func size() -> Vector2i:
 return Vector2i(levels()*(span()+GAP)-GAP,span())

# --- Salas ---

func center(room:int) -> Vector2i:
 var at:=room_level(room)
 var index:int=firm().floors[at].find(room)
 var half:=int(side()/2)
 return base(at)+Vector2i(index%WIDE,int(index/WIDE))*side()+Vector2i(half,half)

func zone(c:Vector2i) -> int:
 var at:=level(c)
 if at<0:return -1
 var d:=c-base(at)
 return firm().floors[at][int(d.x/side())+WIDE*int(d.y/side())]

func corridor(c:Vector2i) -> bool:
 var at:=level(c)
 if at<0:return false
 var d:=c-base(at)
 return d.x%side() in [0,side()-1] or d.y%side() in [0,side()-1]

func is_open(room:int) -> bool:
 return firm().days[room]<=day

func walkable(c:Vector2i) -> bool:
 var room:=zone(c)
 return room>=0 and (corridor(c) or is_open(room))

func floor_kind(c:Vector2i) -> int:
 if corridor(c):return CORRIDOR_FLOOR
 return firm().floor[zone(c)] if walkable(c) else LOCKED_FLOOR

func staff(room:int) -> int:
 return firm().staff[room]

func item_cell(room:int,index:int) -> Vector2i:
 var offset:Array=firm().offsets[index]
 return center(room)+Vector2i(offset[0],offset[1])

func desk() -> Vector2i:
 return item_cell(0,0)

func staff_cell(room:int) -> Vector2i:
 return center(room)+Vector2i(1,-2)

func cafeteria() -> int:
 return firm().rooms.find("Cafetería")

# La cafetera es el primer mueble de la cafetería.
func coffee() -> Vector2i:
 return item_cell(cafeteria(),0)

# Gente de ambiente: [persona, sala, casilla]. Primero las salas sin nadie y luego una segunda persona.
func extras() -> Array:
 var list:=[]
 for second in [false,true]:
  for at in levels():
   var here:=list.filter(func(e):return room_level(e[1])==at).size()
   for room in firm().floors[at]:
    if here>=2 or list.size()>=EXTRAS or room<=0 or not is_open(room) or (staff(room)>0)!=second:continue
    list.append([9+list.size(),room,center(room)+Vector2i(0,2) if second else staff_cell(room)])
    here+=1
 return list

func asset(id:int) -> String:
 return COMMON[id] if id<COMMON.size() else firm().exclusive[id-COMMON.size()]

# Muebles de una sala que aún no abre, para verlos tras el vidrio: [nombre del recurso, casilla].
func stored(room:int) -> Array:
 var items:Array=firm().items[room]
 return range(items.size()).map(func(j):return [asset(items[j]),item_cell(room,j)])

# Paredes y muebles: [nombre del recurso, casilla, es pared].
func pieces() -> Array:
 var result:=[]
 var f:=firm()
 var half:=int(side()/2)
 for room in f.rooms.size():
  var c:=center(room)
  for k in range(1-half,half):
   if k in [-1,0]:continue
   result.append([asset(19 if company in [0,2] and k>0 else 17),c+Vector2i(k,1-half),true])
   result.append([asset(20 if company==2 and k<0 else 18),c+Vector2i(1-half,k),true])
  if not is_open(room):
   result.append([asset(16),c,false])
   continue
  for j in f.items[room].size():
   result.append([asset(f.items[room][j]),item_cell(room,j),false])
 return result
