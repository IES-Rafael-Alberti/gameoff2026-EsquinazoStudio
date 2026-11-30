class_name AvisoShift
extends Label
## Texto "SHIFT: ir a la mazmorra / ir al tetris". Normalmente se ve quieto; cuando Juego pide
## destacarlo, se anima en bucle (crece y decrece, contorno blanco que respira y brillo cálido)
## para incitar a pulsar el botón de cambiar de modo. Al dejar de destacar vuelve a como lo
## dejaste en el editor (fuente, color y contorno son del Label: ponlos tú).
## Se asigna a Juego en "avisos_shift".

@export_group("Texto")
## Si es false, el texto no se toca (por ejemplo, en el botón táctil, que ya dice "SHIFT").
@export var cambiar_texto := true
@export var tecla_teclado := "SHIFT"
@export var tecla_mando := "SELECT"
@export var texto_tetris := "Ir a la mazmorra"
@export var texto_mazmorra := "Ir al tetris"

@export_group("Animación")
## Segundos que tarda en ir de reposo a máximo (el vaivén completo dura el doble).
@export_range(0.1, 3.0, 0.05) var duracion := 0.45
## Escala máxima del texto (1 = no crece).
@export_range(1.0, 2.0, 0.01) var escala_maxima := 1.15
@export var color_contorno := Color.WHITE
## Grosor máximo del contorno.
@export_range(0, 30) var contorno_maximo := 10
## Color al que se tiñe el texto en el punto álgido (se mezcla con el que tenga).
@export var color_brillo := Color(1.0, 0.92, 0.45)

var _destacado := false
var _en_tetris := false
var _tween: Tween
var _contorno_original := 0
var _color_contorno_original := Color.BLACK
var _modulate_original := Color.WHITE


func _ready() -> void:
	_contorno_original = get_theme_constant("outline_size")
	_color_contorno_original = get_theme_color("font_outline_color")
	_modulate_original = modulate
	resized.connect(_centrar_pivote)
	_centrar_pivote()
	_poner_texto()


## Lo llama Juego: en qué modo estamos (para el texto) y si hay que destacarlo.
func actualizar(en_tetris: bool, destacar: bool) -> void:
	if en_tetris != _en_tetris:
		_en_tetris = en_tetris
		_poner_texto()
	if destacar == _destacado:
		return
	_destacado = destacar
	if _tween != null:
		_tween.kill()
		_tween = null
	if destacar:
		_tween = create_tween().set_loops()
		_tween.tween_method(_aplicar, 0.0, 1.0, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_method(_aplicar, 1.0, 0.0, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		_aplicar_reposo()


func _poner_texto() -> void:
	if not cambiar_texto:
		return
	var con_mando := not Input.get_connected_joypads().is_empty()
	var tecla := tecla_mando if con_mando else tecla_teclado
	text = "%s  %s" % [tecla, texto_tetris if _en_tetris else texto_mazmorra]


func _centrar_pivote() -> void:
	pivot_offset = size / 2.0


## t = 0 reposo, t = 1 punto álgido.
func _aplicar(t: float) -> void:
	scale = Vector2.ONE * lerpf(1.0, escala_maxima, t)
	add_theme_color_override("font_outline_color", color_contorno)
	add_theme_constant_override("outline_size", roundi(lerpf(_contorno_original, contorno_maximo, t)))
	modulate = _modulate_original.lerp(color_brillo, t)


func _aplicar_reposo() -> void:
	scale = Vector2.ONE
	add_theme_color_override("font_outline_color", _color_contorno_original)
	add_theme_constant_override("outline_size", _contorno_original)
	modulate = _modulate_original
