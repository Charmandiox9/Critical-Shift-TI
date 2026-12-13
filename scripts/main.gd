extends Control

const INCIDENTS := [
	{
		"title": "Mouse desaparecido",
		"location": "Puesto de Finanzas",
		"report": "Mi mouse no está en el escritorio. Tengo que entregar un informe.",
		"priority": "Normal",
		"clue": "Recepción vio un mouse inalámbrico en la sala de reuniones."
	},
	{
		"title": "Monitor sin señal",
		"location": "Área de escritorios",
		"report": "El computador enciende, pero la pantalla dice «Sin señal». ",
		"priority": "Alta",
		"clue": "El cable HDMI está conectado a la entrada equivocada del monitor."
	},
	{
		"title": "Wi-Fi intermitente",
		"location": "Sala de reuniones",
		"report": "La videollamada se corta cada pocos minutos.",
		"priority": "Alta",
		"clue": "El problema ocurre también en otro equipo de la misma zona."
	}
]

@onready var day_label: Label = %DayLabel
@onready var ticket_title: Label = %TicketTitle
@onready var ticket_details: Label = %TicketDetails
@onready var status_label: Label = %StatusLabel
@onready var solve_button: Button = %SolveButton
@onready var next_button: Button = %NextButton

var current_incident := 0
var resolved := false


func _ready() -> void:
	solve_button.pressed.connect(_on_solve_pressed)
	next_button.pressed.connect(_on_next_pressed)
	_show_incident()


func _show_incident() -> void:
	var incident: Dictionary = INCIDENTS[current_incident]
	day_label.text = "DÍA 1  ·  %d / %d tickets" % [current_incident + 1, INCIDENTS.size()]
	ticket_title.text = str(incident.title)
	ticket_details.text = "%s  ·  Prioridad %s\n\n«%s»\n\nPista: %s" % [
		incident.location, incident.priority, incident.report, incident.clue
	]
	status_label.text = "Revisa la pista y elige una acción."
	solve_button.disabled = false
	next_button.visible = false
	resolved = false


func _on_solve_pressed() -> void:
	if resolved:
		return
	resolved = true
	status_label.text = "Incidente resuelto. Verifica con la persona y registra el cierre."
	solve_button.disabled = true
	next_button.visible = true


func _on_next_pressed() -> void:
	current_incident += 1
	if current_incident >= INCIDENTS.size():
		current_incident = 0
		status_label.text = "Fin de la jornada de prueba. ¡Buen trabajo!"
		day_label.text = "FIN DEL DÍA 1"
		ticket_title.text = "Jornada completada"
		ticket_details.text = "Has atendido los incidentes del prototipo. Aquí crecerá la progresión por días."
		solve_button.visible = false
		next_button.text = "Reiniciar prueba"
		next_button.pressed.disconnect(_on_next_pressed)
		next_button.pressed.connect(_on_restart_pressed)
		return
	_show_incident()


func _on_restart_pressed() -> void:
	current_incident = 0
	solve_button.visible = true
	next_button.text = "Siguiente ticket"
	next_button.pressed.disconnect(_on_restart_pressed)
	next_button.pressed.connect(_on_next_pressed)
	_show_incident()
