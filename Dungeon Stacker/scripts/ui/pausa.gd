class_name MenuPausa
extends Control
## Menú de pausa. Escena propia que se instancia dentro de juego.tscn, encima del juego.
## En el inspector de la raíz: Process > Mode = Always (tiene que funcionar con el árbol en
## pausa) y Visible = apagado. Todo se conecta por señales desde el editor.

## Se pide reiniciar el nivel. Conéctala a Juego.reiniciar_nivel.
signal reinicio_pedido

## El panel con los botones de la pausa (Reanudar, Reiniciar, Opciones, Menú principal).
@export var panel_principal: Control
## La instancia de opciones.tscn dentro de esta escena.
@export var opciones: Control
## Los controles táctiles (la CanvasLayer ControlesTactiles de Juego). Se ocultan mientras el
## menú está abierto y vuelven como estaban al cerrarlo. Opcional.
@export var controles_tactiles: CanvasLayer
## Botón que recibe el foco del mando al abrir la pausa (Reanudar).
@export var foco_inicial: Button

# Si el árbol ya estaba en pausa al abrir (pantalla de muerte), al cerrar se queda como estaba.
var _arbol_estaba_pausado := false
var _controles_estaban_visibles := false
# Botón que abrió Opciones, para devolverle el foco al volver.
var _foco_previo: Control

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		if visible:
			cerrar()
		else:
			abrir()

func abrir() -> void:
	_arbol_estaba_pausado = get_tree().paused
	get_tree().paused = true
	Musica.atenuar_pausa(true)
	_mostrar_principal()
	visible = true
	_dar_foco()
	if controles_tactiles != null:
		_controles_estaban_visibles = controles_tactiles.visible
		controles_tactiles.visible = false

func cerrar() -> void:
	visible = false
	if controles_tactiles != null:
		controles_tactiles.visible = _controles_estaban_visibles
	get_tree().paused = _arbol_estaba_pausado
	Musica.atenuar_pausa(false)

func _mostrar_principal() -> void:
	opciones.visible = false
	panel_principal.visible = true


## Foco del mando: el botón que abrió Opciones, o el inicial. Solo con el menú ya visible.
func _dar_foco() -> void:
	if _foco_previo != null and _foco_previo.is_visible_in_tree():
		_foco_previo.grab_focus()
	elif foco_inicial != null:
		foco_inicial.grab_focus()
	_foco_previo = null

func _on_reanudar_pressed() -> void:
	cerrar()

func _on_reiniciar_pressed() -> void:
	if controles_tactiles != null:
		controles_tactiles.visible = _controles_estaban_visibles
	Musica.atenuar_pausa(false)
	reinicio_pedido.emit()

func _on_opciones_pressed() -> void:
	_foco_previo = get_viewport().gui_get_focus_owner()
	panel_principal.visible = false
	opciones.visible = true

## Señal "cerrado" de la instancia de Opciones.
func _on_opciones_cerrado() -> void:
	_mostrar_principal()
	_dar_foco()

func _on_menu_principal_pressed() -> void:
	if controles_tactiles != null:
		controles_tactiles.visible = _controles_estaban_visibles
	Musica.atenuar_pausa(false)
	Partida.volver_al_menu()

## Click de botón. Conecta aquí la señal pressed de cada botón (además de su método de siempre).
func _on_boton_pressed() -> void:
	Sonidos.sonar_click()
