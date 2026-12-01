class_name Juego
extends Node

enum Modo { TETRIS, MAZMORRA }
var modo := Modo.MAZMORRA

@onready var _tetris: Tetris = $Tetris
@onready var _mazmorra: Mazmorra = $Mazmorra

## La pantalla de "has muerto" (instancia de su escena dentro de juego.tscn). Su señal
## reinicio_pedido se conecta a reiniciar_nivel desde el editor.
@export var pantalla_muerte: PantallaMuerte
## Texto de controles en pantalla (opcional). Se le avisa del modo al cambiar.
@export var controles: ControlesPantalla
## El texto de controles del tetris (el Label dentro del panel izquierdo del tetris). En la
## mazmorra, "controles" se coloca en la misma posición que este. Opcional: sin él, el texto de
## la mazmorra se queda donde lo pusiste en el editor.
@export var controles_tetris: Control
## La leyenda de iconos del tetris (el nodo Control "Leyenda"). Solo se ve en modo tetris; en la
## mazmorra se oculta. Opcional.
@export var leyenda: Control
## Textos "SHIFT" (AvisoShift) que destacan cuando conviene cambiar de modo: en el tetris con 0
## piezas (ir a buscar más a la mazmorra) y en la mazmorra, en el vestíbulo inferior o con todas las
## salas resueltas (ir al tetris).
## Pueden ser varios (el texto suelto y el del botón táctil). Opcional.
@export var avisos_shift: Array[AvisoShift] = []
## Suena al pasar de tetris a mazmorra y al revés (solo cuando el cambio se hace, no al empezar el
## nivel). Un AudioStreamPlayer con el bus SFX. Opcional.
@export var sonido_cambio_modo: AudioStreamPlayer
## Suena al resolver por primera vez una sala objetivo (casilla fija del nivel). Un AudioStreamPlayer
## con el bus SFX (objetivo alcanzado.wav). Opcional.
@export var sonido_objetivo: AudioStreamPlayer

## Antes de que nada del tablero lea su configuración (el padre entra en el árbol antes que sus
## hijos), se pone la del nivel elegido en el menú. Sin nivel elegido (F6 sobre esta escena)
## se queda la que lleve el nodo Tetris.
func _enter_tree() -> void:
	var configuracion: Configuracion_Tablero = Partida.configuracion_actual()
	if configuracion != null:
		(get_node("Tetris") as Tetris).Configuracion = configuracion

func _ready() -> void:
	# Los pools de salas son del nivel: viven en su configuración y los comparten tetris y mazmorra.
	_mazmorra.contenido = _tetris.Configuracion.CONTENIDO
	# Las piezas que se consiguen en la mazmorra (cofres...) se suman al tetris.
	_mazmorra.piezas_obtenidas.connect(_tetris.agregar_piezas)
	# Las salas objetivo resueltas apagan barreras del tetris.
	_mazmorra.barreras_a_apagar_pedidas.connect(_apagar_barreras)
	_mazmorra.objetivo_resuelto.connect(_on_objetivo_resuelto)
	# El contador de piezas se ve también en la interfaz de la mazmorra.
	_tetris.piezas_cambiadas.connect(_mazmorra.mostrar_piezas)
	_mazmorra.mostrar_piezas(_tetris.total_piezas())
	# Se empieza en la mazmorra, en la zona de spawn del vestíbulo inferior.
	_mazmorra.sincronizar(_tetris.tablero)
	# La música empieza en el bioma medieval; la mazmorra cambia de bioma al entrar en cada sala.
	Musica.iniciar_juego(Catalogo.Bioma.MEDIEVAL, Musica.Modo.MAZMORRA)
	_aplicar_modo()
	# El tetris recoloca su panel al cambiar el tamaño de la ventana; se vuelve a copiar la posición.
	get_viewport().size_changed.connect(_igualar_posicion_controles)

	_mazmorra.jugador.murio.connect(_on_jugador_murio)
	# Si viene de un nivel anterior (o reinicia este), empieza con la vida que le toca.
	if Partida.vida_al_empezar >= 0:
		_mazmorra.jugador.vida.establecer(Partida.vida_al_empezar)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cambiar_modo"):
		cambiar_modo()

func cambiar_modo() -> void:
	# Con la sala sin resolver no se puede salir de la mazmorra.
	if modo == Modo.MAZMORRA and not _mazmorra.puede_cambiar_modo():
		return
	if modo == Modo.TETRIS:
		_mazmorra.sincronizar(_tetris.tablero)
		modo = Modo.MAZMORRA
	else:
		modo = Modo.TETRIS
	if sonido_cambio_modo != null:
		sonido_cambio_modo.play()
	_aplicar_modo()

## Solo el modo activo se ve y recibe entrada y procesamiento; el otro queda congelado.
func _aplicar_modo() -> void:
	_activar(_tetris, modo == Modo.TETRIS)
	_activar(_mazmorra, modo == Modo.MAZMORRA)
	_mazmorra.set_activa(modo == Modo.MAZMORRA)
	if leyenda != null:
		leyenda.visible = modo == Modo.TETRIS
	if controles != null:
		controles.mostrar_modo(modo == Modo.TETRIS)
	_igualar_posicion_controles()
	Musica.cambiar_modo(Musica.Modo.TETRIS if modo == Modo.TETRIS else Musica.Modo.MAZMORRA)

## Pone el texto de controles de la mazmorra donde está el del tetris. La cámara de la mazmorra
## está apagada mientras se ve el tetris, así que la posición del tetris coincide con la de pantalla.
func _igualar_posicion_controles() -> void:
	if controles != null and controles_tetris != null:
		controles.global_position = controles_tetris.global_position

func _activar(nodo: CanvasItem, activo: bool) -> void:
	nodo.visible = activo
	nodo.process_mode = Node.PROCESS_MODE_INHERIT if activo else Node.PROCESS_MODE_DISABLED

## El jugador ha llegado a 0 de vida: se congela todo y se ofrece reiniciar el nivel.
func _on_jugador_murio() -> void:
	get_tree().paused = true
	pantalla_muerte.mostrar()

## Señal nivel_completado de Mazmorra (se conecta desde el editor): el jugador cruzó la puerta de
## salida. Se cura lo que diga la configuración del nivel y pasa al siguiente con esa vida.
func _on_mazmorra_nivel_completado() -> void:
	Sonidos.sonar_fin_nivel()
	var vida: Vida = _mazmorra.jugador.vida
	vida.curar(_tetris.Configuracion.CURACION_FIN_NIVEL)
	Partida.terminar_nivel(vida.vida)

## Reinicia solo este nivel (tablero, mazmorra y vida desde cero).
func reiniciar_nivel() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _process(_delta: float) -> void:
	if avisos_shift.is_empty():
		return
	var en_tetris := modo == Modo.TETRIS
	var destacar: bool
	if en_tetris:
		destacar = _tetris.total_piezas() == 0
	else:
		destacar = _mazmorra.lugar == Mazmorra.Lugar.VESTIBULO_INFERIOR or _todas_salas_resueltas()
	for aviso in avisos_shift:
		if aviso != null:
			aviso.actualizar(en_tetris, destacar)

## Todas las salas del mapa están resueltas (las mismas que el minimapa pinta como resueltas).
func _todas_salas_resueltas() -> bool:
	if _mazmorra.celdas.is_empty():
		return false
	for celda: CeldaTablero in _mazmorra.celdas.values():
		if not celda.resuelta:
			return false
	return true

func _on_objetivo_resuelto() -> void:
	if sonido_objetivo != null:
		sonido_objetivo.play()

func _apagar_barreras(grupos: Array[StringName]) -> void:
	for grupo in grupos:
		_tetris.desactivar_barrera(grupo)
	# Se apagan estando en la mazmorra: se reconstruye ya para que las salas que había colocadas en
	# esas casillas aparezcan sin tener que ir al tetris y volver. Diferido: la señal llega desde la
	# propia sala, que sigue en mitad de resolverse.
	if modo == Modo.MAZMORRA:
		_mazmorra.sincronizar.call_deferred(_tetris.tablero)
