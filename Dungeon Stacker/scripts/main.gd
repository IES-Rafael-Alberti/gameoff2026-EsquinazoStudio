class_name Tetris
extends Node2D

## Devuelve el Tetris al que pertenece este nodo, subiendo por el árbol hasta encontrarlo.
## Así los componentes no dependen de qué escena sea la "escena actual".
static func de(nodo: Node) -> Tetris:
	var actual := nodo
	while actual != null and not actual is Tetris:
		actual = actual.get_parent()
	return actual as Tetris

@export var Configuracion: Configuracion_Tablero
@export var MAX_PREVIEWS := 5

@export_group("Sonidos")
## Suena al fijar una pieza que no completa ninguna línea (con línea quedará libre para el sonido
## de línea) y que sí cabe en el tablero. Un AudioStreamPlayer con el bus SFX. Opcional.
@export var sonido_pieza_colocada: AudioStreamPlayer
## Suena al completar una o varias líneas a la vez (un solo sonido, sea cual sea el número).
## Un AudioStreamPlayer con el bus SFX. Opcional.
@export var sonido_linea: AudioStreamPlayer
## Suena cada vez que el contador de piezas aumenta (cofres, botín de enemigos...), una sola
## vez por tanda aunque se sumen varias piezas. Un AudioStreamPlayer con el bus SFX. Opcional.
@export var sonido_pieza_conseguida: AudioStreamPlayer
## Suena al guardar la pieza en la reserva o cambiarla por la guardada (solo si se hace de verdad,
## no cuando la acción no se puede). Un AudioStreamPlayer con el bus SFX. Opcional.
@export var sonido_pieza_guardada: AudioStreamPlayer
@export_group("")

@export_group("Aviso de salida")
## Aviso que se muestra cuando dejan de salir piezas por tener una puerta arriba (por ejemplo, un
## Label en el panel lateral: "SHIFT: mazmorra / ESPACIO: seguir"). Opcional.
@export var aviso_salida: Control
## Cambió el número de piezas (en cola, en juego y guardada). Para pintarlo donde haga falta.
signal piezas_cambiadas(total: int)

@export_group("Colocación en pantalla")
## Dónde queda el centro del tablero en vertical, medido desde abajo (0 = abajo del todo,
## 1 = arriba del todo, 0,33 = a un tercio). Si el tablero no cabe, se ajusta para no salirse.
@export_range(0.0, 1.0, 0.01) var altura_centro_desde_abajo := 1.0 / 3.0
## Separación (px) entre el borde derecho del tablero y el panel lateral.
@export var separacion_panel := 40.0
## Separación (px) entre el panel de la izquierda (contador y controles) y el borde izquierdo del
## tablero. Súbela para alejarlo más hacia la izquierda.
@export var separacion_panel_izquierdo := 40.0
## Marcado: el panel izquierdo (contador de piezas, controles, aviso) se queda donde lo pongas en el
## editor y no se mueve con el tamaño del tablero ni de la pantalla. Desmarcado: se pega al tablero.
@export var panel_izquierdo_fijo := true

@onready var fixed_blocks = $Board/FixedBlocks
@onready var barreras = $Board/Barreras
@onready var ghost_piece = $Board/GhostPiece
@onready var current_piece = $Board/CurrentPiece
@onready var tablero_nodo = $Board/Tablero
@onready var previews = [
	$SidePanel/Contenido/NextSlot1/NextPiece1,
	$SidePanel/Contenido/NextSlot2/NextPiece2,
	$SidePanel/Contenido/NextSlot3/NextPiece3,
	$SidePanel/Contenido/NextSlot4/NextPiece4,
	$SidePanel/Contenido/NextSlot5/NextPiece5,
]
@onready var piezas_label = $PanelIzquierdo/Contador/PiezasLabel
## Panel de la pieza guardada (opcional: si el nodo no existe, simplemente no se dibuja).
@onready var hold_panel = get_node_or_null("SidePanel/Contenido2/HoldSlot/HoldPiece")
@onready var piezas = $Piezas
@onready var _board: Node2D = $Board
@onready var _panel_lateral: Control = $SidePanel
@onready var _panel_izquierdo: Control = $PanelIzquierdo
@onready var _fondo_negro: TextureRect = $FondoTetris
@onready var _controles := get_node_or_null("PanelIzquierdo/Controles") as ControlesPantalla
@onready var controlador_pieza = $ControladorPieza

var piezas_disponibles: int = 0
var cola_piezas: Array[PiezaGenerada] = []
## Pieza en la reserva (null = vacía). Cuenta como pieza pendiente del nivel.
var pieza_guardada: PiezaGenerada = null
var bloqueado: bool = false
var juego_activo := true
## Las piezas están en pausa porque hay una puerta al vestíbulo en la fila de arriba. ESPACIO saca
## la siguiente pieza aunque la puerta siga ahí.
var parado_por_salida := false

var tablero: Array:
	get:
		return tablero_nodo.matriz

func _ready() -> void:
	controlador_pieza.configurar(
		tablero_nodo,
		piezas,
		current_piece,
		ghost_piece
	)
	controlador_pieza.solicitar_fijar_pieza.connect(fijar_pieza)
	crear_tablero()
	colocar_tablero()
	colocar_panel()
	colocar_panel_izquierdo()
	_preparar_previews()
	if _controles != null:
		_controles.mostrar_modo(true)
	get_viewport().size_changed.connect(colocar_tablero)
	get_viewport().size_changed.connect(colocar_panel)
	get_viewport().size_changed.connect(colocar_panel_izquierdo)
	piezas_disponibles = maxi(Configuracion.CANTIDAD_PIEZAS, 0)
	refrescar_cola()
	generar_pieza()
	actualizar_contador()

## Centra el tablero en horizontal, lo sube a la altura elegida y pega el panel lateral a su
## derecha. Depende del tamaño del tablero del nivel y del de la pantalla.
func colocar_tablero() -> void:
	var pantalla := get_viewport_rect().size
	_fondo_negro.size = pantalla
	var tam := Vector2(Configuracion.ANCHO_TABLERO, Configuracion.ALTO_TABLERO)
	var centro_y := pantalla.y * (1.0 - altura_centro_desde_abajo)
	var y := clampf(centro_y - tam.y / 2.0, 0.0, maxf(pantalla.y - tam.y, 0.0))
	_board.position = Vector2((pantalla.x - tam.x) / 2.0, y)
	_panel_lateral.position.x = _board.position.x + tam.x + separacion_panel

func colocar_panel() -> void:
	var pantalla := get_viewport_rect().size
	var ancho_tablero := float(Configuracion.ANCHO_TABLERO)
	var alto_tablero := float(Configuracion.ALTO_TABLERO)
	var x := _board.position.x + ancho_tablero + separacion_panel
	var centro_y := _board.position.y + alto_tablero / 2.0
	var y := clampf(centro_y - _panel_lateral.size.y / 2.0, 0.0, maxf(pantalla.y - _panel_lateral.size.y, 0.0))
	_panel_lateral.position = Vector2(x, y)

func colocar_panel_izquierdo() -> void:
	if panel_izquierdo_fijo:
		return
	var x := maxf(0.0, _board.position.x - separacion_panel_izquierdo - _panel_izquierdo.size.x)
	var y := clampf(_board.position.y - 20.0, 40.0, 160.0)
	_panel_izquierdo.position = Vector2(x, y)

func _preparar_previews() -> void:
	var nodos := previews.duplicate()
	if hold_panel != null:
		nodos.append(hold_panel)
	for nodo in nodos:
		var slot := nodo.get_parent() as Control
		if slot != null:
			slot.resized.connect(_centrar_previews)
	call_deferred("_centrar_previews")

func _centrar_previews() -> void:
	var nodos := previews.duplicate()
	if hold_panel != null:
		nodos.append(hold_panel)
	for nodo in nodos:
		var slot := nodo.get_parent() as Control
		if slot != null:
			nodo.position = slot.size / 2.0
			nodo.scale = Vector2.ONE * 0.6

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("reiniciar"):
		reiniciar_tetris()
		return

	if not juego_activo:
		return

	if Input.is_action_just_pressed("mover_izquierda"):
		controlador_pieza.mover_pieza(Vector2i(-1, 0))
	elif Input.is_action_just_pressed("mover_derecha"):
		controlador_pieza.mover_pieza(Vector2i(1, 0))
	elif Input.is_action_just_pressed("mover_arriba"):
		controlador_pieza.rotar_pieza(1)
	elif Input.is_action_just_pressed("rotar_izquierda"):
		controlador_pieza.rotar_pieza(-1)
	elif Input.is_action_just_pressed("rotar_derecha"):
		controlador_pieza.rotar_pieza(1)
	elif Input.is_action_just_pressed("accion"):
		if parado_por_salida:
			generar_pieza(true)
		else:
			controlador_pieza.hard_drop()
	elif InputMap.has_action("guardar_pieza") and Input.is_action_just_pressed("guardar_pieza"):
		guardar_pieza()

	controlador_pieza.soft_drop_activo = Input.is_action_pressed("mover_abajo")
	controlador_pieza.procesar_caida(delta)

func crear_tablero() -> void:
	tablero_nodo.crear_tablero()
	fixed_blocks.actualizar_tablero(tablero)
	barreras.actualizar(tablero_nodo.posiciones_barrera())

func refrescar_cola() -> void:
	var objetivo = mini(piezas_disponibles, mini(MAX_PREVIEWS, previews.size()))
	while cola_piezas.size() < objetivo:
		cola_piezas.append(piezas.generar_pieza())
	while cola_piezas.size() > objetivo:
		cola_piezas.pop_back()
	actualizar_previews()

func actualizar_previews() -> void:
	for i in previews.size():
		var preview = previews[i]
		if i < cola_piezas.size():
			var pieza = cola_piezas[i]
			preview.actualizar_pieza(
				pieza.forma,
				pieza.textura_fondo,
				pieza.textura_marco,
				pieza.categorias,
				pieza.solo_horizontal
			)
		else:
			preview.actualizar_pieza([], null, null, [])

## Con `forzada`, la pieza sale aunque haya puerta arriba (el jugador quiere seguir).
func generar_pieza(forzada := false) -> void:
	if not juego_activo or bloqueado:
		return
	# Si ya hay una puerta al vestíbulo en la fila de arriba, las piezas que quedan esperan.
	var quedan := piezas_disponibles > 0 or pieza_guardada != null
	parado_por_salida = quedan and not forzada and hay_puerta_arriba()
	if aviso_salida != null:
		aviso_salida.visible = parado_por_salida
	if parado_por_salida:
		controlador_pieza.limpiar_pieza()
		actualizar_contador()
		return
	if piezas_disponibles <= 0:
		# Sin piezas en la cola: si hay una guardada, sale ella (no se puede dejar atascada).
		if pieza_guardada != null:
			var sacada := pieza_guardada
			pieza_guardada = null
			controlador_pieza.establecer_pieza(sacada)
			actualizar_hold()
		else:
			controlador_pieza.limpiar_pieza()
		actualizar_contador()
		return

	if cola_piezas.is_empty():
		cola_piezas.append(piezas.generar_pieza())

	var pieza = cola_piezas.pop_front()
	if not controlador_pieza.establecer_pieza(pieza):
		return

	piezas_disponibles -= 1
	refrescar_cola()
	actualizar_contador()

## Si alguna casilla de la fila de arriba tiene sala con puerta al vestíbulo (no sin habitación ni
## solo horizontal): por ahí se puede salir de la mazmorra.
func hay_puerta_arriba() -> bool:
	if tablero.is_empty():
		return false
	for celda in tablero[0]:
		if celda != null and not celda.sin_habitacion and not celda.solo_horizontal:
			return true
	return false

func fijar_pieza() -> void:
	if bloqueado:
		return

	var colocadas = tablero_nodo.fijar_pieza(
		controlador_pieza.posicion_pieza,
		controlador_pieza.forma_actual,
		controlador_pieza.textura_actual,
		controlador_pieza.categorias_actuales,
		controlador_pieza.bioma_actual,
		controlador_pieza.sin_habitacion_actual,
		controlador_pieza.solo_horizontal_actual,
		controlador_pieza.escenas_actuales
	)
	var antes: Array = fixed_blocks.instantanea(tablero)
	var lineas: int = tablero_nodo.comprobar_lineas()
	_regalar_tesoro(lineas)
	if lineas > 0:
		fixed_blocks.animar_lineas(antes, tablero)
		if sonido_linea != null:
			sonido_linea.play()
	else:
		fixed_blocks.actualizar_tablero(tablero)
		if colocadas > 0 and sonido_pieza_colocada != null:
			sonido_pieza_colocada.play()

	if colocadas == 0:
		bloqueado = true
		controlador_pieza.limpiar_pieza()
		actualizar_contador()
		return

	generar_pieza()

## Guarda la pieza que cae en la reserva y saca la que había. Sin límite de usos. Con la reserva
## vacía, la pieza actual se guarda y entra la primera de la cola (gasta una pieza del contador).
## La pieza que sale aparece arriba, sin rotar.
func guardar_pieza() -> void:
	if not Configuracion.PERMITIR_GUARDAR_PIEZA:
		return
	if not juego_activo or bloqueado or controlador_pieza.pieza_actual == null:
		return
	var actual: PiezaGenerada = controlador_pieza.pieza_actual

	if pieza_guardada == null:
		if piezas_disponibles <= 0:
			return
		if cola_piezas.is_empty():
			cola_piezas.append(piezas.generar_pieza())
		var siguiente: PiezaGenerada = cola_piezas.pop_front()
		pieza_guardada = actual
		controlador_pieza.establecer_pieza(siguiente)
		piezas_disponibles -= 1
		refrescar_cola()
	else:
		var sacada := pieza_guardada
		pieza_guardada = actual
		controlador_pieza.establecer_pieza(sacada)

	if sonido_pieza_guardada != null:
		sonido_pieza_guardada.play()
	actualizar_hold()
	actualizar_contador()

func actualizar_hold() -> void:
	if hold_panel == null:
		return
	if pieza_guardada == null:
		hold_panel.actualizar_pieza([], null, null, [])
	else:
		hold_panel.actualizar_pieza(
			pieza_guardada.forma,
			pieza_guardada.textura_fondo,
			pieza_guardada.textura_marco,
			pieza_guardada.categorias,
			pieza_guardada.solo_horizontal
		)

## Por cada línea completada, una casilla de las piezas de la cola pasa a ser Tesoro. Se empieza
## por la primera pieza; las casillas que ya son de tesoro, las piezas sin habitación y las
## piezas escogidas se ignoran, y lo que no cabe en una pieza pasa a la siguiente de la cola.
func _regalar_tesoro(lineas: int) -> void:
	var tesoro: CategoriaSala = Configuracion.CATEGORIA_TESORO
	if lineas <= 0 or tesoro == null:
		return

	var pendientes := lineas
	for pieza in cola_piezas:
		if pendientes <= 0:
			break
		if pieza.sin_habitacion or pieza.escogida:
			continue
		var candidatas: Array[int] = []
		for i in pieza.categorias.size():
			if not Configuracion.es_tesoro(pieza.categorias[i]):
				candidatas.append(i)
		candidatas.shuffle()
		var cambiadas := mini(pendientes, candidatas.size())
		for i in cambiadas:
			pieza.categorias[candidatas[i]] = tesoro
		pendientes -= cambiadas
	actualizar_previews()

## Apaga un grupo de barreras por su nombre (lo llamará el objetivo del nivel). Las casillas
## colocadas sobre ellas recuperan su sala.
func desactivar_barrera(grupo: StringName) -> void:
	if not tablero_nodo.desactivar_barrera(grupo):
		push_warning("desactivar_barrera: no hay barrera activa con el nombre '%s'." % grupo)
	barreras.actualizar(tablero_nodo.posiciones_barrera())

func agregar_piezas(cantidad: int) -> void:
	if cantidad <= 0:
		return
	piezas_disponibles += cantidad
	if sonido_pieza_conseguida != null:
		sonido_pieza_conseguida.play()
	refrescar_cola()
	actualizar_contador()
	if not bloqueado and controlador_pieza.pieza_actual == null:
		generar_pieza()

func reiniciar_tetris() -> void:
	bloqueado = false
	juego_activo = true
	controlador_pieza.reiniciar_estado()
	crear_tablero()
	piezas_disponibles = maxi(Configuracion.CANTIDAD_PIEZAS, 0)
	cola_piezas.clear()
	pieza_guardada = null
	actualizar_hold()
	piezas.reiniciar_secuencia()
	refrescar_cola()
	generar_pieza()
	actualizar_contador()

## Piezas que quedan: las pendientes, la que está cayendo y la guardada.
func total_piezas() -> int:
	var actual := 1 if controlador_pieza.pieza_actual != null else 0
	var guardada := 1 if pieza_guardada != null else 0
	return piezas_disponibles + actual + guardada


func actualizar_contador() -> void:
	var total := total_piezas()
	if piezas_label != null:
		piezas_label.text = "PIECES: %d" % total
	piezas_cambiadas.emit(total)
