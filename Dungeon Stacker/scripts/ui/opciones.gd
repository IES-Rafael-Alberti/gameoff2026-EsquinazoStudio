extends Control
## Opciones de volumen. Raíz de opciones.tscn. Reutilizable en el menú de pausa.
## Las señales se conectan desde el editor; aquí solo está la lógica.
## Cada vez que se muestra, los deslizadores se ponen con el volumen que tienen ahora los buses,
## así el menú principal y el de pausa (dos instancias de esta escena) siempre coinciden.

signal cerrado

## Los tres deslizadores de la escena (de 0 a 1).
@export var deslizador_master: HSlider
@export var deslizador_musica: HSlider
@export var deslizador_sfx: HSlider


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_leer_volumenes()


func _on_visibility_changed() -> void:
	if visible:
		_leer_volumenes()
		# Foco del mando en el primer deslizador.
		if deslizador_master != null:
			deslizador_master.grab_focus.call_deferred()


## El botón B del mando (o Escape) vuelve atrás.
func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_volver_pressed()


func _on_master_value_changed(valor: float) -> void:
	_poner_volumen(&"Master", valor)


func _on_music_value_changed(valor: float) -> void:
	_poner_volumen(&"Music", valor)


func _on_sfx_value_changed(valor: float) -> void:
	_poner_volumen(&"SFX", valor)


func _on_volver_pressed() -> void:
	visible = false
	cerrado.emit()


func _poner_volumen(nombre_bus: StringName, valor: float) -> void:
	var bus := AudioServer.get_bus_index(nombre_bus)
	if bus == -1:
		push_warning("Opciones: no existe el bus %s." % nombre_bus)
		return
	AudioServer.set_bus_mute(bus, valor <= 0.001)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(valor, 0.001)))


## Pone cada deslizador en el volumen actual de su bus, sin disparar value_changed.
func _leer_volumenes() -> void:
	_leer_bus(&"Master", deslizador_master)
	_leer_bus(&"Music", deslizador_musica)
	_leer_bus(&"SFX", deslizador_sfx)


func _leer_bus(nombre_bus: StringName, deslizador: HSlider) -> void:
	if deslizador == null:
		return
	var bus := AudioServer.get_bus_index(nombre_bus)
	if bus == -1:
		return
	if AudioServer.is_bus_mute(bus):
		deslizador.set_value_no_signal(0.0)
	else:
		deslizador.set_value_no_signal(clampf(db_to_linear(AudioServer.get_bus_volume_db(bus)), 0.0, 1.0))

## Click de botón. Conecta aquí la señal pressed de cada botón (además de su método de siempre).
func _on_boton_pressed() -> void:
	Sonidos.sonar_click()
