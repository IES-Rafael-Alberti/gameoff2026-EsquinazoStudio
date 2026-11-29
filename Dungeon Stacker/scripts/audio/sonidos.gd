extends Node
## Autoload "Sonidos": sonidos de interfaz que deben oírse aunque el botón cambie de escena o el
## juego esté en pausa (por eso no están dentro de cada menú).
##
## Escena Sonidos.tscn (raíz Node con este script) con un AudioStreamPlayer hijo (bus SFX) asignado
## en "click_boton". Se registra en Project Settings → Globals → Autoload con el nombre "Sonidos".

## Sonido de click de los botones de los menús. Un AudioStreamPlayer con el bus SFX.
@export var click_boton: AudioStreamPlayer
## Fanfarria de fin de nivel, al cruzar la puerta de salida del vestíbulo superior. Está aquí
## porque al terminar el nivel se cambia de escena y un sonido de la escena se cortaría. Un
## AudioStreamPlayer con el bus SFX. Opcional.
@export var fin_nivel: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # suena también con el árbol en pausa

func sonar_click() -> void:
	if click_boton != null:
		click_boton.play()

func sonar_fin_nivel() -> void:
	if fin_nivel != null:
		fin_nivel.play()
