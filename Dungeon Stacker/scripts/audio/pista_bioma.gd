class_name PistasBioma
extends Resource
## Las dos canciones de un bioma: la versión del modo Tetris y la de la Mazmorra. Deben durar lo
## mismo y ser la misma pieza musical, porque suenan sincronizadas.

@export var bioma: Catalogo.Bioma = Catalogo.Bioma.MEDIEVAL
@export var tetris: AudioStream
@export var mazmorra: AudioStream
## Ajuste de volumen (dB) para esta pareja de canciones; se aplica a las dos por igual.
@export_range(-40.0, 6.0, 0.1, "suffix:dB") var volumen_db := 0.0
