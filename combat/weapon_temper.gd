extends RefCounted
const Profile = preload("res://combat/weapon_profile.gd")
const NONE := "none"
const QUICK := "quick_edge"
const LONG := "long_arc"
const CLOSE := "close_quench"
const IDS := [NONE,QUICK,LONG,CLOSE]

static func label(mode: String) -> String:
	match mode:
		QUICK: return "Quick Edge"
		LONG: return "Long Arc"
		CLOSE: return "Close Quench"
	return "Untempered"

static func apply(base: Profile, mode: String) -> Profile:
	if mode not in [QUICK,LONG,CLOSE]:
		return base
	var tuned := base.duplicate() as Profile
	if mode == QUICK:
		tuned.heavy += Vector4i(-7,0,-4,0)
		tuned.stamina_cost.y -= 3
		tuned.reach_px.y -= 6
		tuned.arc_cosine.y += 0.28
	elif mode == LONG:
		tuned.heavy += Vector4i(5,0,9,0)
		tuned.stamina_cost.y += 4
		tuned.reach_px.y += 15
		tuned.arc_cosine.y -= 0.26
	else:
		tuned.light.x += 2
		tuned.light.z = maxi(4,tuned.light.z-6)
		tuned.reach_px.x -= 8
	return tuned
