extends Resource
## Frame counts are simulation ticks at 60 Hz, not the rendered frame count.
@export var label: String
@export var light: Vector4i
@export var heavy: Vector4i
@export var stamina_cost: Vector2i
@export var reach_px: Vector2i
@export var arc_cosine: Vector2

func timings(power: int) -> Vector4i:
	return heavy if power == 1 else light
