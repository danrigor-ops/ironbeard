extends RefCounted
const Profile = preload("res://combat/weapon_profile.gd")
const NONE := "none"
const QUICK := "quick_edge"
const LONG := "long_arc"
const IDS := [NONE,QUICK,LONG]

static func label(mode: String) -> String:
	match mode:
		QUICK: return "Quick Edge"
		LONG: return "Long Arc"
	return "Untempered"

static func apply(base: Profile, mode: String) -> Profile:
	if mode not in [QUICK,LONG]:
		return base
	var tuned := base.duplicate() as Profile
	if mode == QUICK:
		tuned.heavy += Vector4i(-7,0,-4,0)
		tuned.stamina_cost.y -= 3
		tuned.reach_px.y -= 6
		tuned.arc_cosine.y += 0.28
	else:
		tuned.heavy += Vector4i(5,0,9,0)
		tuned.stamina_cost.y += 4
		tuned.reach_px.y += 15
		tuned.arc_cosine.y -= 0.26
	return tuned
