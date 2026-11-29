class_name Jugador
extends CharacterBody2D
## Jugador. Lo que hace en cada momento lo decide su máquina de estados (hijo MaquinaEstados
## con los estados Inactivo, Caminar, Atacar, Herido, Caer y Muerte); aquí está lo que comparten:
## vida, daño, invulnerabilidad, llaves y los ayudantes que usan los estados.

signal murio
signal llave_cambiada(tiene: bool)
## Terminó la caída al vacío (con el daño ya aplicado y el jugador reaparecido).
signal caida_terminada

@export var speed: float = 150.0

@export_group("Combate")
@export var vida_maxima := 5
@export var dano_ataque := 1
## Distancia desde el centro del jugador hasta el centro del golpe (píxeles).
@export var alcance_ataque := 40.0
## Segundos desde que empieza la animación de ataque hasta que el golpe hace daño.
@export var retardo_golpe := 0.1
@export var zona_golpe: Area2D
@export var onda_ataque: AnimatedSprite2D

@export_group("Sonidos")
## Suena cuando se cura vida de verdad (con la vida llena no suena). Un AudioStreamPlayer2D con el
## bus SFX. Opcional.
@export var sonido_cura: AudioStreamPlayer2D
## Suena al recoger una poción con la vida ya llena (la cura "falla"). Un AudioStreamPlayer2D con
## el bus SFX. Opcional.
@export var sonido_cura_fallida: AudioStreamPlayer2D
## Suena cada vez que recibe daño (también el que lo mata y la caída al vacío). Un
## AudioStreamPlayer2D con el bus SFX; para tener variedad, su Stream puede ser un
## AudioStreamRandomizer con varios gritos. Opcional.
@export var sonido_dano: AudioStreamPlayer2D

@export_group("Daño recibido")
## Segundos sin poder recibir daño tras un golpe (el sprite parpadea).
@export var invulnerabilidad := 1.0
## Velocidad (px/s) del retroceso cuando el daño tiene un origen.
@export var fuerza_retroceso := 260.0
## Segundos que dura el retroceso, durante los cuales no se controla al personaje.
@export var duracion_retroceso := 0.15

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _hitbox: CollisionShape2D = $HitboxPersonaje
@onready var animacion_caida: AnimationPlayer = $Animacion/AnimacionCaida
@onready var maquina: JugadorMaquina = $MaquinaEstados
@onready var _chirivitas_curacion: CPUParticles2D = $ChirivitasCuracion
@onready var _chirivitas_llena: CPUParticles2D = $ChirivitasVidaLlena

var vida: Vida
var tiene_llave := false
var last_direction: String = "South"

var _tiempo_invulnerable := 0.0
var _tiempo_retroceso := 0.0
var _velocidad_retroceso := Vector2.ZERO
var _tween_parpadeo: Tween
var _objetivos_golpeados := {}

func _ready() -> void:
	add_to_group("jugador")
	vida = Vida.new()
	vida.vida_maxima = vida_maxima
	add_child(vida)
	vida.murio.connect(_on_vida_murio)
	vida.curada.connect(_on_vida_curada)
	vida.danada.connect(_on_vida_danada)
	_chirivitas_curacion.texture = _crear_textura_chirivita()
	_chirivitas_llena.texture = _crear_textura_chirivita_con_halo()
	maquina.iniciar(self)
	
func _physics_process(delta: float) -> void:
	_tiempo_invulnerable = maxf(_tiempo_invulnerable - delta, 0.0)
	maquina.fisica(delta)


func _input(event: InputEvent) -> void:
	maquina.entrada(event)


## Dirección que marca el input de movimiento (vector de longitud 0 a 1).
func direccion_input() -> Vector2:
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


## Guarda hacia dónde mira según un vector de movimiento.
func actualizar_direccion(direccion: Vector2) -> void:
	if direccion == Vector2.ZERO:
		return
	if abs(direccion.x) > abs(direccion.y):
		last_direction = "East" if direccion.x > 0 else "West"
	else:
		last_direction = "South" if direccion.y > 0 else "North"


## Reproduce "<prefijo>_<dirección>" (por ejemplo Walk_North). Si esa animación no existe, se
## queda con la que estaba.
func animar(prefijo: String) -> void:
	var nombre := prefijo + "_" + last_direction
	if sprite.sprite_frames.has_animation(nombre):
		sprite.play(nombre)


## Parado: el primer fotograma de la caminata de la dirección actual, congelado.
func mostrar_pose_quieto() -> void:
	var nombre := "Walk_" + last_direction
	if sprite.sprite_frames.has_animation(nombre):
		sprite.play(nombre)
		sprite.set_frame_and_progress(0, 0.0)
		sprite.pause()


## Si el jugador avanza contra una caja, la empuja (la caja decide si se mueve).
func empujar_cajas(direccion: Vector2, delta: float) -> void:
	if direccion == Vector2.ZERO:
		return
	for i in get_slide_collision_count():
		var choque := get_slide_collision(i)
		var caja := choque.get_collider() as Caja
		# Solo cuenta si el jugador realmente avanza hacia la caja.
		if caja != null and direccion.dot(-choque.get_normal()) > 0.5:
			caja.empujar(choque.get_normal(), delta, self)


## Si queda retroceso por aplicar, mueve al jugador con él y devuelve true.
func avanzar_retroceso(delta: float) -> bool:
	if _tiempo_retroceso <= 0.0:
		return false
	_tiempo_retroceso -= delta
	velocity = _velocidad_retroceso
	move_and_slide()
	return true


func cancelar_retroceso() -> void:
	_tiempo_retroceso = 0.0


## La sala cargada ahora mismo (null si no hay ninguna).
func habitacion() -> Habitacion:
	return get_tree().get_first_node_in_group("habitacion") as Habitacion


## true si el centro del cuerpo está sobre una baldosa de hielo.
func en_hielo() -> bool:
	var sala := habitacion()
	return sala != null and sala.es_hielo(centro())


## Centro del cuerpo (el origen del personaje está en los pies).
func centro() -> Vector2:
	return _hitbox.global_position


func esta_invulnerable() -> bool:
	return _tiempo_invulnerable > 0.0 or (maquina.actual != null and maquina.actual.es_invulnerable())


## Empieza el periodo sin poder recibir daño, con el parpadeo.
func iniciar_invulnerabilidad() -> void:
	_tiempo_invulnerable = invulnerabilidad
	_parpadear()


## Para el parpadeo y deja el sprite opaco.
func detener_parpadeo() -> void:
	if _tween_parpadeo != null:
		_tween_parpadeo.kill()
	sprite.modulate.a = 1.0


## origen: punto global de donde viene el daño. Si se indica, el jugador retrocede alejándose de él.
func recibir_dano(cantidad: int, origen := Vector2.INF) -> void:
	if esta_invulnerable() or not vida.esta_viva():
		return
	vida.recibir_dano(cantidad)
	if not vida.esta_viva():
		return
	iniciar_invulnerabilidad()
	if origen != Vector2.INF:
		var direccion := (centro() - origen).normalized()
		if direccion == Vector2.ZERO:
			direccion = -_vector_de(last_direction)
		_velocidad_retroceso = direccion * fuerza_retroceso
		_tiempo_retroceso = duracion_retroceso
		# Atacando o resbalando, el estado sigue: el retroceso lo aplica el propio estado.
		if not maquina.esta_en(JugadorEstado.ATACAR) and not maquina.esta_en(JugadorEstado.RESBALAR):
			maquina.cambiar_a(JugadorEstado.HERIDO)


## Caída al vacío: el jugador recibe daño y reaparece en destino (coordenadas de la mazmorra) con
## invulnerabilidad. Es una corrutina: quien la llame puede esperar (await) a que termine.
func caer_al_vacio(dano: int, destino: Vector2) -> void:
	if maquina.esta_en(JugadorEstado.CAER) or not vida.esta_viva():
		return
	maquina.cambiar_a(JugadorEstado.CAER, {"dano": dano, "destino": destino})
	await caida_terminada


func curar(cantidad: int) -> bool:
	return vida.curar(cantidad)

## Cualquier daño real a la vida (tras la invulnerabilidad), también el que mata.
func _on_vida_danada(_cantidad: int) -> void:
	if sonido_dano != null:
		sonido_dano.play()

## Curación real: chirivitas rojas.
func _on_vida_curada(_cantidad: int) -> void:
	_mostrar_chirivitas(_chirivitas_curacion)
	if sonido_cura != null:
		sonido_cura.play()

## Poción recogida con la vida ya llena: chirivitas negras.
func chirivitas_vida_llena() -> void:
	if not vida.esta_viva() or not vida.esta_llena():
		return
	_mostrar_chirivitas(_chirivitas_llena)
	if sonido_cura_fallida != null:
		sonido_cura_fallida.play()

func _mostrar_chirivitas(particulas: CPUParticles2D) -> void:
	particulas.emitting = true
	particulas.restart()

## Cruz blanca de 7x7; el color de la curación la tiñe de rojo.
func _crear_textura_chirivita() -> ImageTexture:
	var imagen := Image.create(7, 7, false, Image.FORMAT_RGBA8)
	imagen.fill(Color(0, 0, 0, 0))
	for y in range(7):
		for x in range(7):
			if absi(x - 3) <= 1 or absi(y - 3) <= 1:
				imagen.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(imagen)

## Cruz negra con halo blanco para que se vea sobre baldosas oscuras.
func _crear_textura_chirivita_con_halo() -> ImageTexture:
	var imagen := Image.create(9, 9, false, Image.FORMAT_RGBA8)
	imagen.fill(Color(0, 0, 0, 0))
	for y in range(9):
		for x in range(9):
			var dx := absi(x - 4)
			var dy := absi(y - 4)
			if dx == 0 or dy == 0:
				imagen.set_pixel(x, y, Color(0, 0, 0, 1))
			elif dx <= 1 or dy <= 1:
				imagen.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(imagen)

func recoger_llave() -> bool:
	if tiene_llave:
		return false
	tiene_llave = true
	llave_cambiada.emit(true)
	return true


func usar_llave() -> bool:
	if not tiene_llave:
		return false
	tiene_llave = false
	llave_cambiada.emit(false)
	return true


func perder_llave() -> void:
	if not tiene_llave:
		return
	tiene_llave = false
	llave_cambiada.emit(false)

## El sprite parpadea mientras dura la invulnerabilidad.
func _parpadear() -> void:
	if _tween_parpadeo != null:
		_tween_parpadeo.kill()
	var ciclos := maxi(int(invulnerabilidad / 0.2), 1) # 0 ciclos serían infinitos
	_tween_parpadeo = create_tween()
	_tween_parpadeo.set_loops(ciclos)
	_tween_parpadeo.tween_property(sprite, "modulate:a", 0.3, 0.1)
	_tween_parpadeo.tween_property(sprite, "modulate:a", 1.0, 0.1)
	_tween_parpadeo.finished.connect(func(): sprite.modulate.a = 1.0)

## Coloca el Area2D de la onda delante del jugador, mirando en su dirección.
func colocar_zona_golpe() -> void:
	var direccion := _vector_de(last_direction)
	zona_golpe.global_position = centro() + direccion * alcance_ataque
	# La onda está dibujada apuntando arriba; +PI/2 la gira hacia "direccion".
	zona_golpe.global_rotation = direccion.angle() + PI / 2.0


func empezar_golpe() -> void:
	_objetivos_golpeados.clear()
	zona_golpe.monitoring = true


## Da daño una sola vez por golpe a cada cuerpo dentro del Area2D.
func golpear() -> void:
	for cuerpo in zona_golpe.get_overlapping_bodies():
		var id := cuerpo.get_instance_id()
		if _objetivos_golpeados.has(id):
			continue
		_objetivos_golpeados[id] = true
		if cuerpo is Enemigo:
			cuerpo.recibir_dano(dano_ataque)
		elif cuerpo.has_method("recibir_golpe"):
			cuerpo.recibir_golpe()


func terminar_golpe() -> void:
	zona_golpe.monitoring = false

func _vector_de(direccion: String) -> Vector2:
	match direccion:
		"North":
			return Vector2.UP
		"East":
			return Vector2.RIGHT
		"West":
			return Vector2.LEFT
		_:
			return Vector2.DOWN

## Cuánto hay desde el origen del personaje (los pies) hasta el centro de su cuerpo.
func desfase_centro() -> Vector2:
	return _hitbox.global_position - global_position

## La vida llegó a 0: pasa a Muerte, que emite murio cuando acaba el fundido.
func _on_vida_murio() -> void:
	maquina.cambiar_a(JugadorEstado.MUERTE)
