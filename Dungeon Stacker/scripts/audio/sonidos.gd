extends Node
## Autoload "Sonidos": sonidos de interfaz que deben oírse aunque el botón cambie de escena o el
## juego esté en pausa (por eso no están dentro de cada menú).
##
## Escena Sonidos.tscn (raíz Node con este script) con un AudioStreamPlayer hijo (bus SFX) asignado
## en "click_boton". Se registra en Project Settings → Globals → Autoload con el nombre "Sonidos".

## Sonido de click de los botones de los menús. Un AudioStreamPlayer con el bus SFX.
@export var click_boton: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # suena también con el árbol en pausa


func sonar_click() -> void:
	if click_boton != null:
		click_boton.play()
