class_name EstadoExplosion
extends EstadoMuerte
## Muerte por explosión (la usa el EnemigoCohete al chocar). Al entrar hace daño a todo lo que
## esté dentro del radio: al jugador y a los demás enemigos. Después se comporta como Muerte: se
## para, deja de colisionar, reproduce su animación (por defecto "explosion") y, al acabar, se
## borra. El nodo de este estado debe llamarse "Explosion".
##
## El daño no empuja al jugador. Los enemigos que mueran por la explosión mueren con su Muerte
## normal (no explotan en cadena).
 
const EXPLOSION := &"Explosion"

## Radio (píxeles) de la explosión.
@export var radio := 64.0
## Daño al jugador y a los enemigos dentro del radio.
@export var dano := 1

@export_group("Sonido")
## Sonido de la explosión. Opcional.
@export var sonido: AudioStream
## Bus por el que suena.
@export var bus_sonido := &"SFX"
## Ajuste de volumen (dB) del sonido de la explosión.
@export_range(-40.0, 6.0, 0.1, "suffix:dB") var volumen_db := 0.0
## Segundos que se oye (el wav dura 3,09 s pero el último segundo sobra).
@export var duracion_sonido := 2.1
## Segundos finales en los que el volumen baja hasta silencio.
@export var fundido_final := 0.3

func _init() -> void:
	animacion = &"explosion"

func entrar(anterior: StringName, datos: Dictionary) -> void:
	_danar_en_area()
	_sonar()
	super.entrar(anterior, datos)

## El enemigo se borra al acabar su animación (y con él, sus nodos), así que el sonido se
## reproduce en un reproductor propio colgado de la sala, que se borra solo al terminar.
func _sonar() -> void:
	var sala := enemigo.get_parent()
	if sonido == null or sala == null:
		return
	var reproductor := AudioStreamPlayer2D.new()
	reproductor.stream = sonido
	reproductor.bus = bus_sonido
	reproductor.volume_db = volumen_db
	sala.add_child(reproductor)
	reproductor.global_position = enemigo.global_position
	reproductor.play()
	var fundido := minf(fundido_final, duracion_sonido)
	var fin := reproductor.create_tween()
	fin.tween_interval(duracion_sonido - fundido)
	fin.tween_property(reproductor, "volume_db", -40.0, fundido)
	fin.tween_callback(reproductor.queue_free)

func _danar_en_area() -> void:
	var forma := CircleShape2D.new()
	forma.radius = radio
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, enemigo.global_position)
	consulta.collision_mask = Capas.JUGADOR | Capas.ENEMIGOS
	consulta.collide_with_areas = false
	consulta.exclude = [enemigo.get_rid()]
	var impactos := enemigo.get_world_2d().direct_space_state.intersect_shape(consulta, 32)
	for impacto in impactos:
		var cuerpo: Object = impacto.collider
		if cuerpo != null and cuerpo.has_method("recibir_dano"):
			cuerpo.recibir_dano(dano)
