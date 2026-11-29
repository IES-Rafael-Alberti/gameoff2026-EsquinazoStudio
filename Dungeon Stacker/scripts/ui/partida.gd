extends Node
## Autoload "Partida" (se registra como ESCENA: Partida.tscn con este script en el nodo raíz).
##
## Recuerda qué nivel se ha elegido, qué niveles están completados (y lo guarda en disco) y
## cambia entre el menú y el juego. El nivel 0 es el tutorial.

const RUTA_GUARDADO := "user://progreso.cfg"

@export_group("Escenas")
## La escena del juego (scenes/juego.tscn). Es la misma para todos los niveles.
@export var escena_juego: PackedScene
@export var escena_menu: PackedScene
## Cinemática de inicio (la primera vez que se abre el juego, y desde el botón del menú).
@export var escena_inicio: PackedScene
## Cinemática de fin: se ve al terminar el último nivel y luego se vuelve al menú.
@export var escena_fin: PackedScene

@export_group("Niveles")
## Una configuración por nivel, en orden: 0 = tutorial, 1..3 = niveles.
@export var configuraciones: Array[Configuracion_Tablero] = []

## Nivel que se está jugando. -1 = ninguno elegido (por ejemplo, al abrir juego.tscn con F6):
## en ese caso el juego usa la configuración que lleve su propio nodo Tetris.
var nivel_actual := -1
## Vida con la que se empezó el nivel actual. Reiniciar el nivel la vuelve a poner.
## -1 = vida completa (al empezar desde el menú).
var vida_al_empezar := -1
var _completados: Array[bool] = []
## true cuando ya se ha visto la cinemática de inicio (queda guardado en disco).
var inicio_visto := false

func _ready() -> void:
	_cargar()

## Primera escena del juego (la llama Arranque): la cinemática de inicio si aún no se ha visto;
## si no, el menú.
func empezar() -> void:
	if inicio_visto or escena_inicio == null:
		volver_al_menu()
	else:
		ver_inicio()

## Muestra la cinemática de inicio (también desde el botón del menú principal).
func ver_inicio() -> void:
	if escena_inicio == null:
		return
	get_tree().paused = false
	get_tree().change_scene_to_packed(escena_inicio)

func marcar_inicio_visto() -> void:
	if inicio_visto:
		return
	inicio_visto = true
	_guardar()

## La configuración del nivel elegido, o null si no hay ninguno elegido.
func configuracion_actual() -> Configuracion_Tablero:
	if nivel_actual < 0 or nivel_actual >= configuraciones.size():
		return null
	return configuraciones[nivel_actual]

func nivel_completado(nivel: int) -> bool:
	return nivel >= 0 and nivel < _completados.size() and _completados[nivel]

## Un nivel se puede jugar si es el tutorial o si el anterior está completado.
func nivel_disponible(nivel: int) -> bool:
	if nivel < 0 or nivel >= configuraciones.size():
		return false
	return nivel == 0 or nivel_completado(nivel - 1)

## Primer nivel sin completar, o -1 si están todos completados.
func siguiente_nivel() -> int:
	for i in configuraciones.size():
		if not nivel_completado(i):
			return i
	return -1

## CONTINUE: solo con el tutorial terminado y algún nivel por jugar.
func puede_continuar() -> bool:
	return nivel_completado(0) and siguiente_nivel() != -1

## Marca el nivel como completado y lo guarda en disco. Lo llamará el fin de nivel.
func completar_nivel(nivel: int) -> void:
	if nivel < 0 or nivel >= configuraciones.size():
		return
	_completados.resize(configuraciones.size())
	_completados[nivel] = true
	_guardar()

## Empieza el nivel indicado desde cero. Con `conservar_vida`, entra con la vida de
## vida_al_empezar (al pasar de un nivel al siguiente); si no, con la vida completa.
func jugar_nivel(nivel: int, conservar_vida := false) -> void:
	if not nivel_disponible(nivel):
		return
	if not conservar_vida:
		vida_al_empezar = -1
	nivel_actual = nivel
	get_tree().paused = false
	get_tree().change_scene_to_packed(escena_juego)

func continuar() -> void:
	if puede_continuar():
		jugar_nivel(siguiente_nivel())

## El jugador cruza la puerta de salida: el nivel queda completado y pasa al siguiente con la
## vida que lleva. Tras el último nivel, se ve la cinemática de fin (que vuelve al menú).
func terminar_nivel(vida_final: int) -> void:
	if nivel_actual < 0:
		push_warning("Partida: terminar_nivel sin nivel elegido (¿juego.tscn lanzado con F6?).")
		return
	var terminado := nivel_actual
	completar_nivel(terminado)
	var siguiente := terminado + 1
	if siguiente >= configuraciones.size():
		ver_final()
		return
	vida_al_empezar = vida_final
	jugar_nivel(siguiente, true)

## Cinemática de fin; sin ella, directamente al menú.
func ver_final() -> void:
	if escena_fin == null:
		volver_al_menu()
		return
	nivel_actual = -1
	vida_al_empezar = -1
	get_tree().paused = false
	get_tree().change_scene_to_packed(escena_fin)

func volver_al_menu() -> void:
	nivel_actual = -1
	vida_al_empezar = -1
	get_tree().paused = false
	get_tree().change_scene_to_packed(escena_menu)

func _cargar() -> void:
	_completados.clear()
	_completados.resize(configuraciones.size())
	var archivo := ConfigFile.new()
	if archivo.load(RUTA_GUARDADO) != OK:
		return
	for i in configuraciones.size():
		_completados[i] = archivo.get_value("niveles", str(i), false)
	inicio_visto = archivo.get_value("cinematicas", "inicio_visto", false)

func _guardar() -> void:
	var archivo := ConfigFile.new()
	for i in _completados.size():
		archivo.set_value("niveles", str(i), _completados[i])
	archivo.set_value("cinematicas", "inicio_visto", inicio_visto)
	archivo.save(RUTA_GUARDADO)
