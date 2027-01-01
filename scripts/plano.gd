extends RefCounted
# Planta de una sede en casillas. No sabe cómo se dibuja: sirve igual para un mundo 2D o 3D.
const FIRMS=preload("res://assets/oficina/sedes.gd").FIRMS
const COMMON=["puesto","soporte","recepcion","reunion","gerencia","silla","planta","rack","switch","impresora","cajas","archivo","pizarra","cafe","sofa","router","puerta","muro_izq","muro_der","ventana_izq","ventana_der","banco"]
const PEOPLE=["alex_ti","ines_recepcion","luis_finanzas","sol_diseno","omar_operaciones","eva_gerencia","luz_sistemas","nico_ventas","ana_rrhh"]
const LOCKED_FLOOR=3
const CORRIDOR_FLOOR=4
var company:=0
var day:=1

func _init(firm:int,today:int) -> void:
 company=firm
 day=today

func firm() -> Dictionary:
 return FIRMS[company]

func size() -> Vector2i:
 return Vector2i(firm().width,firm().height)*int(firm().size_cells)

func center(room:int) -> Vector2i:
 var f:=firm()
 var index:int=f.slots.find(room)
 var half:=int(f.size_cells/2)
 return Vector2i(index%int(f.width),int(index/f.width))*int(f.size_cells)+Vector2i(half,half)

func zone(c:Vector2i) -> int:
 var f:=firm()
 if not Rect2i(Vector2i.ZERO,size()).has_point(c):return -1
 return f.slots[int(c.x/f.size_cells)+int(f.width)*int(c.y/f.size_cells)]

func corridor(c:Vector2i) -> bool:
 var side:int=firm().size_cells
 return c.x%side in [0,side-1] or c.y%side in [0,side-1]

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
 var half:=int(f.size_cells/2)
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
