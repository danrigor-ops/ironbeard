extends RefCounted
## Shared atlas contract; art never drives collision, damage or facing.
const Motion = preload("res://art/borin_motion.gd")
const Kit = preload("res://combat/hero_kit.gd")
const Atlas := {
	Kit.BORIN: preload("res://art/fallen/borin_motion.png"),
	Kit.DURGAN: preload("res://art/fallen/durgan_motion.png"),
	Kit.THRAIN: preload("res://art/fallen/thrain_motion.png")
}

static func texture(hero: String) -> Texture2D:
	return Atlas.get(hero,Atlas[Kit.BORIN])
