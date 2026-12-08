extends SceneTree

const Sound = preload("res://audio/field_audio.gd")
const Route = preload("res://world/fallen_route.gd")
const Fighter = preload("res://combat/fighter.gd")
var n := 0
var fail := 0

func check(ok: bool, name: String) -> void:
	if ok:
		n += 1
	else:
		fail += 1
		push_error("FAIL: "+name)

func _initialize() -> void:
	var fingerprints := {}
	for name: String in Sound.RECIPES:
		var clip := Sound.make_clip(name)
		var count := clip.data.size()/2
		check(clip.mix_rate == 22050 and count > 1000 and count < 10000,name+" compact mono sample")
		check(clip.data.decode_s16(0) == 0 and clip.data.decode_s16((count-1)*2) == 0,name+" zero at both endpoints")
		var peak := 0
		for i in count:
			peak = maxi(peak,absi(clip.data.decode_s16(i*2)))
		check(peak > 1200 and peak < 16384,name+" audible signal with mixing headroom")
		var bytes := clip.data
		check(bytes == Sound.make_clip(name).data,name+" repeat synthesis produces identical PCM")
		fingerprints[hash(bytes)] = true
	check(fingerprints.size() == Sound.RECIPES.size(),"all cues distinct")

	var route := Route.new()
	var f := route.fighter
	var before := Sound.snapshot(route)
	check(Sound.cues(before,route,false).is_empty(),"unchanged tick silent")
	f.aim(Vector2.RIGHT)
	f.guard(true)
	check(f.take_damage(24,Vector2.RIGHT) == "perfect" and Sound.cues(before,route,false) == ["parry"],"perfect block rings instead of a hit")
	before = Sound.snapshot(route)
	for i in 9:
		f.step()
	check(f.take_damage(24,Vector2.RIGHT) == "blocked" and Sound.cues(before,route,false) == ["guard"],"chip health loss remains a guard sound only")
	before = Sound.snapshot(route)
	check(f.take_damage(24,Vector2.LEFT) == "hit" and Sound.cues(before,route,false) == ["hurt"],"unblocked flank gives hurt sound")
	f.guard(false)
	before = Sound.snapshot(route)
	check(f.dodge(Vector2.RIGHT) and Sound.cues(before,route,false) == ["roll"],"accepted dodge gives dust cue")
	f.step()
	f.step()
	before = Sound.snapshot(route)
	check(f.take_damage(24,Vector2.RIGHT) == "evaded" and Sound.cues(before,route,false).is_empty(),"evade contact does not fake a hit")
	for i in 20:
		f.step()
	for power in [0,1]:
		before = Sound.snapshot(route)
		check(f.attack(power) and Sound.cues(before,route,false).is_empty(),"windup is not premature swing")
		for i in f.current.x:
			before = Sound.snapshot(route)
			f.step()
		check(Sound.cues(before,route,false) == (["light"] if power == 0 else ["heavy"]),"swing heard on active transition")
		check(Sound.cues(Sound.snapshot(route),route,false).is_empty(),"active sustain is silent")
		for i in 80:
			f.step()
	before = Sound.snapshot(route)
	route.block_flash = 11
	check(Sound.cues(before,route,false) == ["plate"],"enemy plate is distinct from player guard")
	before = Sound.snapshot(route)
	route.foe_hp -= 8
	check(Sound.cues(before,route,false) == ["impact"],"actual enemy health loss carries the hit")
	before = Sound.snapshot(route)
	route.shortcut_open = true
	check(Sound.cues(before,route,false) == ["latch"],"gate opening rings once")
	check(Sound.cues(Sound.snapshot(route),route,false).is_empty(),"already opened gate remains silent")
	check(Sound.cues(before,Route.new(),true) == ["latch"],"room transition avoids fake hit from changed foe health")
	print("Field audio: %d passed, %d failed." % [n,fail])
	quit(int(fail > 0))
