class_name EstadoPerseguirCohete
extends EstadoPerseguir
## Perseguir del cohete: igual que EstadoPerseguir, pero si toca al jugador explota (y, si se
## activa explotar_en_muros, también al chocar con una pared). No hace daño por contacto: el daño
## lo hace la explosión.
## Solo vale en un EnemigoCohete.

## Si además explota al chocar con una pared. Desmarcado (por defecto): las paredes solo lo frenan
## o lo desvían y solo explota al tocar al jugador.
@export var explotar_en_muros := false


func fisica(delta: float) -> void:
	super.fisica(delta)
	var cohete := enemigo as EnemigoCohete
	if cohete == null:
		return
	if cohete.toca_al_jugador() or (explotar_en_muros and cohete.get_slide_collision_count() > 0):
		cohete.explotar()


func hace_dano_contacto() -> bool:
	return false
