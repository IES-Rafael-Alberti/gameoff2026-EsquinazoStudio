extends Control
## Menú principal. Raíz de menu_principal.tscn. Todo se conecta por señales desde el editor.

@export var panel_principal: Control
@export var opciones: Control
@export var niveles: Control
@export var boton_continuar: Button
@export var boton_salir: Button
## Botón que recibe el foco del mando al abrir el menú (Jugar).
@export var foco_inicial: Button

# Botón que abrió el submenú, para devolverle el foco al volver.
var _foco_previo: Control

func _ready() -> void:
	Musica.reproducir_menu()
	# En la versión web quit() no cierra la pestaña: el botón no tiene sentido.
	if OS.has_feature("web"):
		boton_salir.visible = false
	_mostrar_principal()

func _mostrar_principal() -> void:
	opciones.visible = false
	niveles.visible = false
	panel_principal.visible = true
	boton_continuar.visible = Partida.puede_continuar()
	_dar_foco.call_deferred()

## Foco del mando: el botón que abrió el submenú, o el inicial.
func _dar_foco() -> void:
	if _foco_previo != null and _foco_previo.is_visible_in_tree():
		_foco_previo.grab_focus()
	elif foco_inicial != null:
		foco_inicial.grab_focus()
	_foco_previo = null

## Señal "cerrado" de Opciones y de Niveles.
func _on_submenu_cerrado() -> void:
	_mostrar_principal()

func _on_play_button_pressed() -> void:
	Partida.jugar_nivel(0) # START: siempre el tutorial

func _on_continue_button_pressed() -> void:
	Partida.continuar()

func _on_level_button_pressed() -> void:
	_foco_previo = get_viewport().gui_get_focus_owner()
	panel_principal.visible = false
	niveles.mostrar()

func _on_options_button_pressed() -> void:
	_foco_previo = get_viewport().gui_get_focus_owner()
	panel_principal.visible = false
	opciones.visible = true

## Botón que vuelve a ver la cinemática de inicio.
func _on_intro_button_pressed() -> void:
	Partida.ver_inicio()

func _on_exit_button_pressed() -> void:
	get_tree().quit()

## Click de botón. Conecta aquí la señal pressed de cada botón (además de su método de siempre).
func _on_boton_pressed() -> void:
	Sonidos.sonar_click()
