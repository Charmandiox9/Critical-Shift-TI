shader_type spatial;
// Persona sobre fondo transparente. Godot no mezcla ese fondo con la luz que atraviesa la piel:
// aquí esa parte se apaga y queda solo el tono rojizo a contraluz.
#define PERSONA
#define RETRATO
#include "res://assets/oficina/superficie.gdshaderinc"
