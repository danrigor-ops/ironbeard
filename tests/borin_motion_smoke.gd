extends SceneTree
const Motion = preload("res://art/borin_motion.gd")
const Fighter = preload("res://combat/fighter.gd")
const Route = preload("res://world/fallen_route.gd")
const Axe = preload("res://combat/vanguard.tres")
const Gatewright = preload("res://combat/gatewright.tres")
const Strip = preload("res://art/fallen/borin_motion.png")

var good := 0
var bad := 0

func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	var f := Fighter.new(Axe)
	var atlas: Image = Strip.get_image()
	check(atlas.get_size() == Vector2i(288,504),"atlas matches exact source cell dimensions")
	for column in range(4):
		var signatures: Dictionary = {}
		var all_key_free := true
		for row in range(7):
			var crop := atlas.get_region(Rect2i(column*72,row*72,72,72))
			var box := crop.get_used_rect()
			check(box.size.x >= 24 and box.size.y >= 24 and box.end.y == 65,"cell has a visible, foot-aligned silhouette")
			signatures[hash(crop.get_data())] = true
			for y in range(box.position.y,box.end.y):
				for x in range(box.position.x,box.end.x):
					var color := crop.get_pixel(x,y)
					if color.a > 0.0 and color.g > 0.13 and color.g-maxf(color.r,color.b) > 0.046:
						all_key_free = false
		check(signatures.size() == 7,"every animation row uses distinct pixels for that facing")
		check(all_key_free,"no green key pixels leak into opaque art")
	for d in [Vector2.DOWN,Vector2.LEFT,Vector2.UP,Vector2.RIGHT]:
		f.aim(d)
		check(Motion.frame(f,false,0).position.x == 72 * Motion.column(d),"physical facing selects the correct atlas column")
	check(Motion.row(f,true,0) == Motion.Pose.STRIDE_A and Motion.row(f,true,10) == Motion.Pose.STRIDE_B,"travel alternates stride silhouettes")
	check(Motion.row(f,false,10) == Motion.Pose.IDLE,"standstill never displays a retained stride")
	var r := Route.new()
	r.player = Vector2(40,272)
	r.step(Vector2.LEFT)
	check(not r.moving and r.walk_ticks == 0,"pushing a wall cannot advance gait")
	r.step(Vector2.RIGHT)
	check(r.moving and r.walk_ticks == 1,"physical movement advances gait")
	f.guard(true)
	check(Motion.row(f,true,1) == Motion.Pose.GUARD,"shield pose wins over incidental movement")
	f.guard(false)
	f.attack(1)
	check(Motion.row(f,true,1) == Motion.Pose.WINDUP and f.strike(Vector2.RIGHT*36,0) == 0,"anticipation pose cannot deal damage")
	for i in range(Axe.heavy.x): f.step()
	check(Motion.row(f,false,1) == Motion.Pose.SWING and f.strike(Vector2.RIGHT*36,0) == Axe.heavy.w,"swing pose begins at the actual active frame")
	for i in range(Axe.heavy.y): f.step()
	check(Motion.row(f,false,1) == Motion.Pose.RECOVER and f.strike(Vector2.RIGHT*36,2) == 0,"recovery pose is separate from contact")
	for i in range(Axe.heavy.z): f.step()
	check(Motion.row(f,false,1) == Motion.Pose.IDLE,"settles to idle after recovery")
	var other := Fighter.new(Gatewright)
	other.aim(Vector2.RIGHT)
	f.power = 0
	check(Motion.arc_endpoints(f).length() > Motion.arc_endpoints(other).length(),"sidegrade renders a narrower arc")
	other.attack(0)
	for i in range(Gatewright.light.x): other.step()
	check(Motion.row(other,false,0) == Motion.Pose.SWING,"quicker axe uses its own contact timing")
	print("Borin motion: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
