extends SceneTree
const SaveLedger = preload("res://progression/run_ledger.gd")
const Route = preload("res://world/fallen_route.gd")
const Fighter = preload("res://combat/fighter.gd")
var good := 0
var bad := 0
const DIRS := [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]

func old_save(version: int) -> Dictionary:
	var state := SaveLedger.DEFAULTS.duplicate()
	state.version = version
	for v in range(version+1,SaveLedger.VERSION+1):
		for key in SaveLedger.ADDITIONS[v]:
			state.erase(key)
	return state

func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: " + label)

func walk_to(r: Route, end: Vector2) -> bool:
	var start := Vector2i((r.player/32.0).floor())
	var goal := Vector2i((end/32.0).floor())
	var parent := {start:start}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty() and not parent.has(goal):
		var cell: Vector2i = queue.pop_front()
		for d: Vector2i in DIRS:
			var next := cell+d
			if not parent.has(next) and r.walkable(Vector2(next*32)+Vector2(16,16)):
				parent[next] = cell
				queue.push_back(next)
	if not parent.has(goal): return false
	var cells: Array[Vector2i] = [goal]
	while cells[0] != start:
		cells.push_front(parent[cells[0]])
	for cell in cells:
		var point := Vector2(cell*32)+Vector2(16,16)
		for n in range(28):
			if r.player.distance_to(point) <= 2.0:
				break
			r.step((point-r.player).normalized())
		if r.player.distance_to(point) > 2.0:
			return false
	return true

func _initialize() -> void:
	var r := Route.new()
	check(not r.walkable(Route.DOOR) and not r.walkable(Vector2(16,272)),"closed freight door and bounding masonry collide")
	check(not r.clear_line(Vector2(336,111),Vector2(336,174)), "closed door blocks attack line as well as movement")
	r.interact()
	check(not r.shortcut_open,"distant interaction cannot reach the winch")
	check(walk_to(r,Route.WINCH),"route navigates authored west-side bends with real movement")
	r.step(Vector2.ZERO,"interact")
	check(r.shortcut_open and r.walkable(Route.DOOR),"winch changes actual traversability")
	check(walk_to(r,Vector2(304,144)),"approach freight door from west")
	check(walk_to(r,Route.DOOR),"player can walk through raised gate")
	check(walk_to(r,Vector2(400,176)),"access the fighting square")
	var plan := Route.new()
	plan.player = Route.CHEST
	plan.interact()
	check(not plan.claimed,"cache remains guarded until victory")
	plan.player = Route.SENTINEL-Vector2(38,0)
	plan.fighter.aim(Vector2.RIGHT)
	plan.step(Vector2.ZERO,"light")
	for i in range(15): plan.step(Vector2.ZERO)
	check(plan.foe_hp == 65 and plan.block_flash > 0,"shield deflects frontal light on an active hit")
	plan.foe_state = Route.Sentry.WINDUP
	plan.foe_ticks = 1
	plan.fighter.phase = Fighter.Phase.IDLE
	plan.step(Vector2.ZERO,"",true)
	check(plan.foe_state == Route.Sentry.STAGGER and plan.fighter.hp == 100,"perfect block opens the sentinel")
	plan.fighter.guard(false)
	plan.step(Vector2.ZERO,"light")
	for i in range(14): plan.step(Vector2.ZERO)
	check(plan.foe_hp == 49,"actual active strike hits during stagger")
	for i in range(26): plan.step(Vector2.ZERO)
	plan.foe_state = Route.Sentry.WATCH
	plan.foe_ticks = 0
	plan.fighter.phase = Fighter.Phase.IDLE
	plan.step(Vector2.ZERO,"heavy")
	for i in range(24): plan.step(Vector2.ZERO)
	check(plan.foe_hp == 33 and plan.foe_state == Route.Sentry.STAGGER,"heavy cracks frontal guard with reduced damage")
	for i in range(20):
		if r.enemy.distance_to(r.player) <= 45.0:
			break
		r.step((r.enemy-r.player).normalized())
	check(r.enemy.distance_to(r.player) <= 45.0,"walked from path into axe range without relocating either actor")
	var attempts := 0
	while r.foe_state != Route.Sentry.DEAD and r.fighter.hp > 0 and attempts < 600:
		attempts += 1
		var f := r.fighter
		f.aim(r.enemy-r.player)
		var phase := r.foe_state
		var guarding := phase == Route.Sentry.WINDUP and r.foe_ticks <= 3
		var attack := phase in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks > 12
		r.step(Vector2.ZERO,"light" if attack and f.phase == Fighter.Phase.IDLE else "",guarding)
	check(r.foe_state == Route.Sentry.DEAD and r.fighter.hp == 100,"deterministic guarded duel can finish without damage")
	check(walk_to(r,Route.CHEST),"north cache reached on foot after fight")
	r.step(Vector2.ZERO,"interact")
	check(r.claimed,"Royal Forge Iron obtained once")
	r.step(Vector2.ZERO,"interact")
	check(r.claimed and r.status.contains("Nothing else"),"no duplicated reward in opened cache")
	check(walk_to(r,Route.EXIT),"return to expedition door on foot")
	r.step(Vector2.ZERO,"interact")
	check(r.returned and r.shortcut_open,"expedition completes after loot and optional shortcut remains open")
	print("Fallen Gate route: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
