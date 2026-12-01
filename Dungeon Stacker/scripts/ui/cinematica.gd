class_name Cinematica
extends Control
## Cinemática a pantalla completa: reproduce un vídeo y, al acabar o al saltarla, pasa a la escena
## siguiente (si tiene) o vuelve al menú.
## Raíz de CinematicaInicio.tscn y CinematicaFin.tscn (cada una con su vídeo en el VideoStreamPlayer).
##
## Saltar: una pulsación (tecla, botón del ratón, botón del mando o toque) enseña el aviso; una
## segunda mientras el aviso sigue visible la salta.
##
## Escena: Control (clip_contents activado, anclas a pantalla completa) con
##   ColorRect negro a pantalla completa (fondo),
##   VideoStreamPlayer (sin anclas: este script le da tamaño y posición; Autoplay desactivado),
##   y un Control de aviso (por ejemplo un Label con "Pulsa otra vez para saltar").

enum Ajuste {
	MANTENER_PROPORCION, ## El vídeo se ve entero, con bandas negras donde sobre.
	RELLENAR, ## El vídeo cubre toda la pantalla y se recorta lo que sobre.
}

## El reproductor del vídeo (el vídeo se elige en su propiedad Stream).
@export var video: VideoStreamPlayer
## Lo que se enseña tras la primera pulsación. Opcional.
@export var aviso: Control
@export var ajuste := Ajuste.MANTENER_PROPORCION
## Segundos que el aviso sigue visible esperando la segunda pulsación.
@export_range(0.5, 10.0, 0.1, "suffix:s") var tiempo_aviso := 3.0
## true en la cinemática de inicio: al terminarla (o saltarla) queda guardado que ya se vio.
@export var es_inicio := false
## Escena que se ve al terminar (o saltar) esta cinemática, por ejemplo los créditos tras la de fin.
## Vacío: vuelve al menú principal.
@export var escena_siguiente: PackedScene
## Si true, silencia la música del juego al entrar.
@export var silenciar_musica := true
## Si true, reproduce la canción del menú al entrar.
@export var reproducir_menu_al_entrar := false

## Proporción que se usa mientras el vídeo no ha dado su primer fotograma.
const RELACION_POR_DEFECTO := 16.0 / 9.0
## Un mismo gesto puede producir varios eventos (por ejemplo toque y ratón emulado): se ignoran
## las pulsaciones que llegan tan seguidas.
const MS_ENTRE_PULSACIONES := 200

var _aviso_restante := 0.0
var _terminada := false
var _ultima_pulsacion_ms := -100000


func _ready() -> void:
	if silenciar_musica:
		Musica.silenciar()
	if reproducir_menu_al_entrar:
		Musica.reproducir_menu()
	if aviso != null:
		aviso.visible = false
	video.expand = true
	video.finished.connect(_terminar)
	video.play()


func _process(delta: float) -> void:
	_ajustar()
	if _aviso_restante > 0.0:
		_aviso_restante -= delta
		if _aviso_restante <= 0.0 and aviso != null:
			aviso.visible = false


func _input(evento: InputEvent) -> void:
	if _terminada or not _es_pulsacion(evento):
		return
	get_viewport().set_input_as_handled()
	var ahora := Time.get_ticks_msec()
	if ahora - _ultima_pulsacion_ms < MS_ENTRE_PULSACIONES:
		return
	_ultima_pulsacion_ms = ahora
	if _aviso_restante > 0.0:
		_terminar()
	else:
		_aviso_restante = tiempo_aviso
		if aviso != null:
			aviso.visible = true


func _es_pulsacion(evento: InputEvent) -> bool:
	if evento is InputEventKey:
		return evento.pressed and not evento.echo
	if evento is InputEventJoypadButton or evento is InputEventScreenTouch:
		return evento.pressed
	if evento is InputEventMouseButton:
		# El ratón que Godot emula a partir de un toque se ignora: ya llega como toque.
		return evento.pressed and evento.device != InputEvent.DEVICE_ID_EMULATION
	return false


## Da al vídeo el tamaño que le toca según "ajuste", centrado en la pantalla.
func _ajustar() -> void:
	var textura := video.get_video_texture()
	var relacion := RELACION_POR_DEFECTO
	if textura != null and textura.get_height() > 0:
		relacion = float(textura.get_width()) / float(textura.get_height())
	var ancho := size.x
	var alto := ancho / relacion
	var cabe_a_lo_alto := alto <= size.y
	if (ajuste == Ajuste.MANTENER_PROPORCION) != cabe_a_lo_alto:
		alto = size.y
		ancho = alto * relacion
	video.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	video.size = Vector2(ancho, alto)
	video.position = (size - video.size) / 2.0


func _terminar() -> void:
	if _terminada:
		return
	_terminada = true
	video.stop()
	if es_inicio:
		Partida.marcar_inicio_visto()
	if escena_siguiente != null:
		get_tree().change_scene_to_packed(escena_siguiente)
	else:
		Partida.volver_al_menu()
