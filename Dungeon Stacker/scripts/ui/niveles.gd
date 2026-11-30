extends Control
## Selección de nivel. Raíz de niveles.tscn. Todo se conecta por señales desde el editor.

signal cerrado

## Los botones de nivel EN ORDEN (tutorial, 1, 2, 3): solo para desactivar los bloqueados.
@export var botones_nivel: Array[Button] = []


## Muestra la pantalla con los niveles al día (se llama cada vez que se abre).
func mostrar() -> void:
	for i in botones_nivel.size():
		botones_nivel[i].disabled = not Partida.nivel_disponible(i)
	visible = true
	# Foco del mando en el primer nivel disponible.
	for boton in botones_nivel:
		if not boton.disabled:
			boton.grab_focus()
			break


## El botón B del mando (o Escape) vuelve atrás.
func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_volver_pressed()


func _on_tutorial_pressed() -> void:
	Partida.jugar_nivel(0)


func _on_nivel_1_pressed() -> void:
	Partida.jugar_nivel(1)


func _on_nivel_2_pressed() -> void:
	Partida.jugar_nivel(2)


func _on_nivel_3_pressed() -> void:
	Partida.jugar_nivel(3)


func _on_volver_pressed() -> void:
	visible = false
	cerrado.emit()

## Click de botón. Conecta aquí la señal pressed de cada botón (además de su método de siempre).
func _on_boton_pressed() -> void:
	Sonidos.sonar_click()
