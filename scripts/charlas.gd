extends RefCounted
# Conversaciones de oficina, [español, inglés] por frase. Habla uno y contesta el otro, por turnos.
const TALKS=[
	[["¿Viste el correo de la mañana?","Did you see this morning's email?"],["Todavía no abro la bandeja.","I haven't opened my inbox yet."],["Mejor. Llegó con doce adjuntos.","Good. It came with twelve attachments."]],
	[["Mi PC volvió a hacer ese ruido.","My PC is making that noise again."],["¿El de la tetera o el del avión?","The kettle one or the airplane one?"],["El del avión.","The airplane one."],["Avísale a Alex antes de que despegue.","Tell Alex before it takes off."]],
	[["¿Almorzamos a la una?","Lunch at one?"],["A la una tengo reunión.","I have a meeting at one."],["¿Y a la una y media?","One thirty, then?"],["Hecho. Tú eliges dónde.","Deal. You pick the place."]],
	[["Cambié mi clave y ya la olvidé.","I changed my password and already forgot it."],["¿Cuándo la cambiaste?","When did you change it?"],["Hace diez minutos.","Ten minutes ago."]],
	[["¿Quién se llevó mi taza?","Who took my mug?"],["¿La verde? Está junto al agua.","The green one? It's by the water cooler."],["Gracias, pensé que era un robo.","Thanks, I thought it was a theft."]],
	[["Alex me arregló el equipo en cinco minutos.","Alex fixed my machine in five minutes."],["A mí me pidió reiniciar.","I was told to restart mine."],["¿Y funcionó?","Did it work?"],["Sí. No se lo cuentes a nadie.","Yes. Don't tell anyone."]],
	[["Necesito el informe antes de las cinco.","I need the report before five."],["Va quedando. Me falta la última tabla.","Almost there. One table left."],["Perfecto, así lo reviso hoy.","Perfect, I'll review it today."]],
	[["Hoy la red anda más rápida, ¿no?","The network feels faster today, right?"],["Cambiaron un cable anoche.","They replaced a cable last night."],["Y yo culpando a mi computador.","And I was blaming my computer."]],
	[["¿Regaste la planta?","Did you water the plant?"],["Ayer. ¿Tú también?","Yesterday. You too?"],["Hoy. Dos veces.","Today. Twice."],["Pobre planta.","Poor plant."]],
	[["¿Te sumas a la reunión de las tres?","Joining the three o'clock meeting?"],["¿No podía ser un correo?","Couldn't it be an email?"],["El correo decía que habría reunión.","The email said there'd be a meeting."]],
	[["Guardé el archivo como «final final 3».","I saved the file as \"final final 3\"."],["¿Y cuál mandaste?","Which one did you send?"],["Buena pregunta.","Good question."]],
	[["Tengo cuarenta pestañas abiertas.","I have forty tabs open."],["¿Las usas todas?","Do you use them all?"],["Una. Las otras me dan seguridad.","One. The others make me feel safe."]],
	[["¿Cómo te fue con el cliente?","How did it go with the client?"],["Bien, firmamos el lunes.","Well, we sign on Monday."],["¡Qué bueno! Eso se celebra.","Great! That calls for a party."]],
	[["Me salió un aviso de respaldo.","I got a backup warning."],["Mándale un ticket a Alex.","Send Alex a ticket."],["Ya lo hice. Con captura y todo.","Already did. Screenshot included."]]]
const HELLOS=[["¡Hola, Alex!","Hi, Alex!"],["Buenas. ¿Todo en orden?","Hey. Everything okay?"],["Si pasas por mi PC, avísame.","Let me know if you check my PC."],["¡Gracias por lo de ayer!","Thanks for yesterday!"],["¿Mucho trabajo hoy?","Busy day?"],["Hoy no rompí nada, lo juro.","I broke nothing today, I swear."]]
