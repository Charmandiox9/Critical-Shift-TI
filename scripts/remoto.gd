extends RefCounted
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")

# Causa, comando, etiqueta, observación, registro, hallazgo, control, reparación y respuesta.
const DATA = [
 ["Perfil de entrada alterado","perfil leer","Preferencias","Mis ajustes cambiaron al abrir sesión.","PERFIL importación parcial del usuario","Perfil activo distinto al asignado","Perfil correcto","Restaurar las preferencias del usuario","Los controles volvieron a la normalidad."],
 ["Eventos de entrada duplicados","entrada contar","Pulsaciones","Con una sola pulsación a veces hago lo mismo dos veces.","ENTRADA ráfaga de eventos repetidos","2 eventos por pulsación","1 evento por pulsación","Reiniciar el filtro de entrada","Cada acción se registra una sola vez."],
 ["Sesión con retraso","sesion tiempo","Sesión","Todo se queda quieto y luego se mueve de golpe.","SESION respuesta fuera del plazo","Retardo de 930 ms","Retardo de 18 ms","Reconectar la sesión de escritorio","El escritorio vuelve a responder al instante."],
 ["Puerto suspendido","red estado","Conectividad","Me pasa al volver de una pausa.","PUERTO sin actividad tras reanudación","Puerto en suspensión","Puerto activo","Reactivar el puerto virtual","Recuperé la conexión."],
 ["Pérdida de paquetes","enlace errores","Transmisión","Las transferencias se cortan por la mitad.","ENLACE reintentos por encima del umbral","17 descartes por minuto","Sin descartes","Usar el enlace alternativo","La transferencia llegó completa."],
 ["Resolución de nombres fallida","dns comprobar","Nombres","Solo funciona cuando uso la dirección numérica.","NOMBRES tiempo de espera agotado","Nombre sin respuesta","Nombre resuelto","Renovar el registro de nombres","El servicio abre por su nombre."],
 ["Trabajo de impresión bloqueado","cola listar","Trabajos","Todo se paró después de un documento muy grande.","COLA tiempo de espera del primer lote","Primer trabajo retenido","Cola sin bloqueos","Reprocesar el primer trabajo","El documento pendiente ya salió."],
 ["Destino de impresión incorrecto","impresora destino","Destino","Desde que cambié de mesa no veo mis documentos aquí.","IMPRESION destino heredado de otra sala","Destino fuera del área","Destino local","Reasignar la impresora de la sala","Ahora sale en la impresora correcta."],
 ["Servicio de impresión detenido","impresora estado","Servicio","A quienes usan la misma impresora les pasa igual.","IMPRESION sin respuesta del servicio","Servicio en pausa","Servicio activo","Reanudar el servicio de impresión","Ya podemos imprimir otra vez."],
 ["Ruta sin validar","ruta validar","Despacho","Solo falla cuando el envío va a la zona nueva.","RUTA falta asignación de destino","Destino sin asignar","Ruta válida","Actualizar la tabla de destinos","El envío tiene una ruta válida."],
 ["Catálogo desactualizado","lector version","Catálogo","Los códigos antiguos todavía funcionan.","LECTOR catálogo con versión anterior","Versión local 12, central 13","Versiones coincidentes","Sincronizar el catálogo del lector","Ya reconoce el lote nuevo."],
 ["Cola de despacho detenida","lote estado","Lotes","El panel acepta el código, pero no avanza el contador.","LOTE sin avance durante tres ciclos","Lote en espera","Procesamiento normal","Reanudar el lote de despacho","El contador avanza otra vez."],
 ["Retardo de imagen","video latencia","Vídeo","Veo el movimiento después del sonido.","VIDEO búfer por encima del objetivo","Retardo de 7 cuadros","Retardo de 1 cuadro","Ajustar el búfer de vídeo","Ya coinciden el gesto y la voz."],
 ["Desfase de audio","audio reloj","Audio","Al empezar se oye bien y al rato aparece el eco.","AUDIO deriva entre referencias","Dos relojes distintos","Referencia común","Unificar la referencia de audio","La voz se mantiene sincronizada."],
 ["Salida de emisión inestable","flujo validar","Emisión","Aquí en el estudio va bien, pero el público ve saltos.","FLUJO discontinuidad en la salida","Salida con cortes","Emisión estable","Conmutar a la salida de reserva","La señal volvió a estar estable."],
 ["Exportación duplicada","render cola","Tareas","Pulsé exportar otra vez porque no veía avance.","RENDER dos solicitudes con la misma firma","Dos copias en cola","Una solicitud por proyecto","Consolidar los trabajos repetidos","Quedó una sola versión válida."],
 ["Motor de render en pausa","render motor","Motor","El porcentaje lleva varios minutos congelado.","MOTOR sin cuadros procesados","Motor en pausa","Motor disponible","Reanudar el motor de render","Volvió a avanzar la exportación."],
 ["Cuota de salida agotada","volumen uso","Espacio","Las pruebas cortas salen, el montaje completo no.","VOLUMEN reserva insuficiente para el lote","Quedan 12 MB de cuota","Cuota suficiente","Asignar espacio temporal de exportación","El montaje se exportó completo."],
 ["Nodo saturado","nodo carga","Carga","Va peor cuando empieza el turno de mañana.","NODO latencia alta bajo carga","Carga sostenida al 99 %","Carga al 32 %","Redistribuir la carga del nodo","Los tiempos de respuesta se normalizaron."],
 ["Clúster degradado","cluster salud","Miembros","Tras el mantenimiento desapareció un servidor del panel.","CLUSTER falta una confirmación de miembro","2 de 3 miembros activos","3 miembros disponibles","Reincorporar el nodo de reserva","El panel vuelve a mostrar los tres nodos."],
 ["Volumen casi lleno","volumen uso","Almacenamiento","Los lotes pequeños entran y los grandes fallan.","VOLUMEN reserva por debajo del mínimo","Ocupación del 99 %","Ocupación del 54 %","Ampliar la reserva de almacenamiento","El volumen admite el siguiente lote."],
 ["Réplica atrasada","replica estado","Copia secundaria","En el segundo panel todavía veo los datos de ayer.","REPLICA retraso superior al límite","Desfase de 94 minutos","Sin desfase","Reanudar la sincronización de la réplica","Las dos versiones ya coinciden."],
 ["Índice de almacenamiento atrasado","indice estado","Índice","Los archivos nuevos aparecen tarde en las búsquedas.","INDICE faltan entradas del último lote","84 entradas pendientes","Índice actualizado","Actualizar el índice pendiente","Ya aparecen todos los archivos."]
]
const CASES = {
 2: [0,1,2],
 3: [0,1,2],
 7: [0,1,2],
 8: [0,1,2],
 14: [3,4,5],
 16: [3,4,5],
 17: [6,7,8],
 20: [6,7,8],
 22: [6,7,8],
 25: [9,10,11],
 26: [6,7,8],
 31: [9,10,11],
 33: [3,4,5],
 36: [9,10,11],
 38: [3,4,5],
 41: [3,4,5],
 42: [6,7,8],
 45: [9,10,11],
 46: [6,7,8],
 50: [12,13,14],
 51: [12,13,14],
 56: [15,16,17],
 58: [12,13,14],
 59: [3,4,5],
 61: [15,16,17],
 62: [12,13,14],
 65: [3,4,5],
 68: [15,16,17],
 69: [12,13,14],
 70: [15,16,17],
 74: [15,16,17],
 75: [18,19,4],
 77: [3,4,5],
 78: [18,19,4],
 80: [20,21,22],
 83: [18,19,4],
 84: [20,21,22],
 87: [3,4,5],
 89: [20,21,22],
 90: [20,21,22],
 92: [20,21,22],
 94: [3,4,5],
 96: [18,19,4],
 98: [20,21,22],
 99: [20,21,22]
}
var pc
var logs_seen:=false
var typing:=false

func setup(host) -> void:
 pc=host
 pc.reporter=pc.requester(pc.ticket_id)
 if pc.incident!=pc.ticket_id:
  pc.reset_inquiry()
  pc.incident=pc.ticket_id
  var pool:Array=CASES[pc.ticket_id].duplicate()
  pc.cause=pool.pick_random()
  pool.erase(pc.cause)
  pc.guess=pool.pick_random() if randf()<[0.35,0.45,0.55,0.60][pc.company] else pc.cause
  pc.save()
 if pc.phase==pc.Step.FIX:pc.conclusion=P.row(DATA[pc.cause])[0]

func person() -> String:
 return pc.Guide.NAMES[pc.reporter]

func panel(blocks:Array,app:="console") -> void:
 typing=false
 if pc.desktop.visible:pc.desktop.remote_view(app,blocks)
 else:pc.panel(blocks)
 pc.world.pose("teclear")

# Chat, registros, diagnóstico y solución: en cuál va el caso.
func stage() -> int:
 if pc.phase==pc.Step.FIX:return 3
 return 0 if pc.questions==0 else (2 if logs_seen else 1)

func stages() -> Array:
 return ["Chat",pc.tx("Registros","Logs"),pc.tx("Diagnóstico","Diagnosis"),pc.tx("Solución","Fix")]

func open() -> void:
 pc.music.cue("terminal")
 if pc.phase==pc.Step.FIX:
  solutions()
 elif pc.questions==0:
  chat()
 else:
  dashboard()

func dashboard() -> void:
 if pc.phase==pc.Step.FIX:
  solutions()
  return
 var blocks:=[["title",pc.symptom]]+clues()
 if not logs_seen:blocks.append(["soft",pc.tx("Falta revisar los registros del puesto.","The workstation logs still need checking.")])
 panel(blocks,"tickets")
 pc.terminal_button(P.t("Conversar con ")+person(),chat,"done" if pc.questions==7 else "ask")
 pc.terminal_button(P.t("Revisar registros"),logs,"done" if logs_seen else "")
 if logs_seen:
  pc.terminal_button(P.t("Abrir consola"),console,"test","%d min"%pc.routine.test_minutes())
  pc.terminal_button(P.t("Elegir diagnóstico"),hypotheses,"go")
 pc.patch_button()
 pc.terminal_button(P.t("Cerrar sesión"),pc.close_terminal,"back")

func answers() -> Array:
 return [P.row(DATA[pc.cause])[3],P.t("Empezó cerca de las 09:12. A primera hora funcionaba."),P.t("Mi sospecha es «")+P.row(DATA[pc.guess])[0]+P.t("», aunque puedo equivocarme.")]

# Todo lo averiguado, en el orden en que sirve para decidir.
func clues() -> Array:
 var list:=[]
 var said:=[P.row(DATA[pc.cause])[3],answers()[1],P.row(DATA[pc.guess])[0]]
 var names:=[pc.tx("Observó","Saw"),pc.tx("Desde","Since"),pc.tx("Sospecha","Suspects")]
 for i in 3:
  if pc.questions & (1<<i):list.append(["fact",names[i],said[i],[UI.MINT,UI.SKY,UI.GOLD][i]])
 if logs_seen:list.append(["fact",pc.tx("Registro","Log"),"09:12  "+P.row(DATA[pc.cause])[4],UI.WHITE])
 for key in pc.tested:
  var row:Array=P.row(DATA[key])
  list.append(["fact",pc.tx("Prueba","Test"),row[1]+":  "+row[5 if key==pc.cause else 6],UI.WHITE])
 return list

func topics() -> Array:
 return [P.t("¿Qué pasa cuando lo intentas de nuevo?"),P.t("¿Desde qué hora ocurre?"),P.t("¿Qué crees que está fallando?")]

func chat() -> void:
 var who:=person()
 var blocks:=[["say",who,P.t(pc.Guide.VOICES[pc.reporter][0])+" "+pc.symptom,false]]
 for i in 3:
  if pc.questions & (1<<i):blocks+=[["say","Alex",topics()[i],true],["say",who,answers()[i],false]]
 panel(blocks,"chat")
 for i in 3:
  if not (pc.questions & (1<<i)):pc.terminal_button(topics()[i],ask.bind(i),"ask")
 if pc.questions!=0 and not logs_seen:pc.terminal_button(P.t("Revisar registros"),logs,"go")
 if pc.questions!=0:pc.terminal_button(P.t("Volver al escritorio"),dashboard,"back")
 pc.terminal_button(P.t("Cerrar sesión"),pc.close_terminal,"back")

func ask(i:int) -> void:
 pc.questions|=1<<i
 pc.music.cue("aviso",-8)
 pc.save()
 chat()

func entries() -> Array:
 var warn:String=pc.tx("AVISO","WARN")
 return [["log","08:54","INFO",pc.tx("Inicio normal del servicio","Service started normally")],
  ["log","09:03",warn,pc.tx("Demora en la consulta de inventario","Inventory query delayed")],
  ["log","09:04","OK",pc.tx("Inventario actualizado","Inventory updated")],
  ["log","09:12",warn,P.row(DATA[pc.cause])[4]],
  ["log","09:14","INFO",pc.tx("Solicitud de soporte recibida","Support request received")]]

func logs() -> void:
 if pc.questions==0:return
 logs_seen=true
 if pc.phase!=pc.Step.FIX:pc.phase=pc.Step.TEST
 pc.save()
 panel([["soft",pc.tx("Compara la hora del fallo con los avisos.","Compare the time of the failure with the warnings.")]]+entries(),"logs")
 if pc.phase!=pc.Step.FIX:
  pc.terminal_button(P.t("Abrir consola"),console,"test","%d min"%pc.routine.test_minutes())
  pc.terminal_button(P.t("Elegir diagnóstico"),hypotheses,"go")
 pc.terminal_button(P.t("Volver al escritorio"),dashboard,"back")

func report() -> Array:
 return pc.tested.map(func(key):
  var row:Array=P.row(DATA[key])
  return ["cmd",row[1],row[5 if key==pc.cause else 6]])

func notes() -> void:
 var blocks:=[["title",pc.tx("Notas de Alex","Alex's notes")],["text",pc.symptom]]+clues()
 if pc.conclusion!="":blocks.append(["good",P.t("Diagnóstico confirmado · ")+pc.conclusion])
 panel(blocks,"guide")
 pc.terminal_button(P.t("Cerrar notas"),pc.close_terminal,"back")

func manual() -> void:
 var blocks:=[["title",pc.tx("Comandos para este caso","Commands for this case")]]
 for key in CASES[pc.ticket_id]:blocks.append(["cmd",P.row(DATA[key])[1],P.row(DATA[key])[2]])
 if not pc.desktop.visible:blocks.append(["soft",pc.tx("Regresa al PC y ejecuta la consulta que mejor encaje con el chat y los registros.","Return to the PC and run the query that best fits the chat and logs.")])
 panel(blocks,"guide")
 pc.terminal_button(P.t("Cerrar manual"),pc.close_terminal,"back")

func console(message:String="",wrong:=false) -> void:
 if not logs_seen or pc.phase!=pc.Step.TEST:return
 var tip:String=pc.tx("Ejecuta la consulta que mejor encaje con lo que sabes.","Run the query that best fits what you know.")
 if pc.company==2:
  tip=P.t("Completa los comandos. Pistas disponibles abajo.")
  for key in CASES[pc.ticket_id]:tip+="   "+P.row(DATA[key])[1].get_slice(" ",0)+"…"
 elif pc.company==3:tip=pc.tx("Escribe el comando de memoria o abre el Manual.","Type the command from memory or open the Manual.")
 var blocks:=[["soft",tip+"  "+pc.tx("Cada consulta gasta %d min.","Each query takes %d min.")%pc.routine.test_minutes()]]+report()
 if message!="":blocks.append(["bad" if wrong else "good",message])
 panel(blocks)
 if pc.company<2:
  for key in CASES[pc.ticket_id]:
   if key not in pc.tested:
    pc.terminal_button(P.row(DATA[key])[1]+("   ·   "+P.row(DATA[key])[2] if pc.company==0 else ""),execute.bind(P.row(DATA[key])[1]),"test","%d min"%pc.routine.test_minutes())
 else:
  typing=true
  if pc.desktop.visible:pc.desktop.command_input()
  else:
   pc.prompt.show()
   pc.prompt.clear()
   pc.prompt.placeholder_text=P.t("Comando de diagnóstico")
   pc.prompt.grab_focus()
   pc.terminal_button(P.t("Ejecutar"),pc.submit_input)
 pc.terminal_button(P.t("Elegir diagnóstico"),hypotheses,"go")
 pc.patch_button()
 pc.terminal_button(P.t("Volver al escritorio"),dashboard,"back")

func execute(value:String) -> void:
 if not pc.terminal_open or not logs_seen or pc.phase!=pc.Step.TEST:return
 var clean:=" ".join(value.strip_edges().to_lower().split(" ",false))
 for key in CASES[pc.ticket_id]:
  if clean==P.row(DATA[key])[1]:
   if key in pc.tested:
    console(P.t("Ya registraste esa prueba. Elige otra."),true)
    return
   pc.tested.append(key)
   pc.advance_shift(pc.routine.test_minutes())
   pc.music.cue("medidor")
   pc.save()
   console(P.t("Resultado guardado en las notas de Alex."))
   return
 if pc.desktop.visible:console(pc.desktop.t("Comando desconocido. Consulta el Manual.","Unknown command. Check the Manual."),true)
 else:console(P.t("Comando desconocido para esta sesión. Revisa el manual con {6} fuera del PC."),true)

func hypotheses(message:String="") -> void:
 if pc.phase==pc.Step.FIX:
  solutions()
  return
 if not logs_seen:return
 var blocks:=[["title",P.t("¿Qué explica el incidente?\n").strip_edges()]]+clues()
 if message!="":blocks.append(["bad",message])
 panel(blocks)
 for key in CASES[pc.ticket_id]:pc.terminal_button(P.row(DATA[key])[0],confirm.bind(key),"pick")
 pc.terminal_button(P.t("Revisar pruebas"),dashboard,"back")

func confirm(key:int) -> void:
 if not logs_seen or pc.phase!=pc.Step.TEST:return
 if key!=pc.cause:
  pc.failed_attempt()
  pc.music.cue("error",-6)
  pc.save()
  hypotheses(P.t("La evidencia no respalda esa hipótesis. Revisa los registros y las pruebas.")+pc.PENALTY)
  return
 pc.phase=pc.Step.FIX
 pc.conclusion=P.row(DATA[key])[0]
 pc.save()
 solutions()

func solutions(message:String="") -> void:
 if pc.phase!=pc.Step.FIX:return
 var blocks:=[["good",P.t("Diagnóstico confirmado · ")+pc.conclusion]]
 if (pc.questions & 4) and pc.guess!=pc.cause:blocks.append(["say",person(),P.t("   Entonces mi sospecha era equivocada. Gracias por comprobarlo.").strip_edges(),false])
 if message!="":blocks.append(["bad",message])
 blocks.append(["soft",pc.tx("Aplica la solución que corresponde a la causa.","Apply the fix that matches the cause.")])
 panel(blocks)
 var options:Array=CASES[pc.ticket_id].duplicate()
 options.shuffle()
 for key in options:pc.terminal_button(P.row(DATA[key])[7],apply_fix.bind(key),"fix")
 pc.terminal_button(P.t("Dejar pendiente"),pc.close_terminal,"back")

func apply_fix(key:int) -> void:
 if pc.phase!=pc.Step.FIX or not pc.terminal_open or not logs_seen:return
 if key!=pc.cause:
  pc.failed_attempt()
  pc.music.cue("error")
  pc.save()
  solutions(P.t("El problema persiste. −5 puntos."))
  return
 var reopen:bool=pc.desktop.visible and pc.closed<pc.total()-1
 var reply:String=person()+" · "+P.row(DATA[key])[8]
 pc.close_terminal()
 pc.finish_case(reply)
 if reopen:
  pc.desktop.enter(pc)
  pc.desktop.announce(reply)
