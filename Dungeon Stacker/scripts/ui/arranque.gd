extends Node
## Escena de arranque (la principal del proyecto). Solo decide cuál es la primera pantalla:
## la cinemática de inicio la primera vez, y el menú las siguientes (ver Partida.empezar).

func _ready() -> void:
	Partida.empezar.call_deferred()
