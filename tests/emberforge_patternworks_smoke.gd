extends "res://tests/emberforge_furnace_smoke.gd"
const Patterns = preload("res://world/emberforge_patternworks.gd")
const Temper = preload("res://combat/weapon_temper.gd")
const Store = preload("res://progression/checkpoint_store.gd")

func enter_patterns(ex: Expedition) -> Patterns:
	var room := enter_furnace(ex)
	if room == null: return null
	room.player = Furnace.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Patterns

func heavy(ex: Expedition, room: Patterns) -> int:
	room.fighter.aim(Vector2.RIGHT)
	ex.field_tick(Vector2.ZERO,"heavy",false)
	var first := -1
	for i in range(61):
		if room.hits[0] > 0 and first < 0:
			first = i+1
		if room.fighter.phase == Fighter.Phase.IDLE: break
		ex.field_tick(Vector2.ZERO,"",false)
	return first

func arrive(ex: Expedition, room: Patterns, p: Vector2) -> bool:
	if not walk_to(room,p): return false
	ex.field_tick(Vector2.ZERO,"interact",false)
	return true

func _initialize() -> void:
	var v16 := old_save(16)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","forged"]:
		v16[key] = true
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(v16))
	file.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and ex.ledger.data.weapon_temper == Temper.NONE,"v16 migration invents no applied temper")
	var r := enter_patterns(ex)
	if r == null:
		printerr("FAIL: press gate did not connect to Patternworks")
		quit(1)
		return
	check(r.player == Patterns.ENTRY and r.fighter == ex.furnace_return.fighter,"patternworks enters with the same fighter")
	check(r.walkable(Patterns.OUTLET),"casting door is usable from the Patternworks")
	check(arrive(ex,r,Patterns.QUICK_STATION),"approach the Quick Edge bench using real movement")
	check(r.mode == Temper.QUICK and ex.ledger.data.weapon_temper == r.mode and r.fighter.profile.heavy.x == 15,"Quick Edge saves and changes the live profile")
	check(r.fighter.profile.heavy.z == 18 and r.fighter.profile.reach_px.y == 58 and r.fighter.profile.stamina_cost.y == 24,"Quick Edge shortens recovery at the cost of reach")
	check(r.fighter.profile.light == Ledger.STOCK.light and Ledger.STOCK.heavy.x == 22,"updating a heavy leaves lights and the original resource untouched")
	check(walk_to(r,Patterns.MARK),"walk to the marked test position")
	var quick_tick := heavy(ex,r)
	check(quick_tick > 0 and r.hits[1] == 0 and r.hits[2] == 0,"Quick Edge reaches the near mark but not far or flank")
	check(arrive(ex,r,Patterns.LONG_STATION) and r.mode == Temper.LONG and r.fighter.profile.heavy.x == 27,"refit the same blank with the more committed Long Arc")
	check(r.fighter.profile.heavy.z == 31 and r.fighter.profile.reach_px.y == 79 and r.fighter.profile.stamina_cost.y == 31,"Long Arc actually increases reach, recovery and cost")
	check(walk_to(r,Patterns.MARK),"return to exactly the same floor mark")
	r.fighter.stamina = 100
	var long_tick := heavy(ex,r)
	check(long_tick > quick_tick,"Long Arc lands later than Quick Edge at the same position")
	# A fresh contact exposes each plate before its cooldown expires.
	r.fighter.stamina = 100
	r.fighter.aim(Vector2.RIGHT)
	ex.field_tick(Vector2.ZERO,"heavy",false)
	for i in range(30):
		if r.hits[1] > 0: break
		ex.field_tick(Vector2.ZERO,"",false)
	check(r.hits[0] > 0 and r.hits[1] > 0 and r.hits[2] > 0,"Long Arc's live heavy hits near, far and side from the same mark")
	var cold := Expedition.new(path)
	r = enter_patterns(cold)
	check(r.mode == Temper.LONG and r.fighter.profile.reach_px.y == 79,"cold re-entry restores the temper on the active fighter")
	var prior_store := cold.store
	cold.store = Store.new("user://missing-dir-%s/blocked.json" % OS.get_process_id())
	check(arrive(cold,r,Patterns.QUICK_STATION),"reach alternate bench for save failure test")
	check(r.mode == Temper.LONG and cold.ledger.data.weapon_temper == Temper.LONG and r.fighter.profile.reach_px.y == 79 and not cold.note.is_empty(),"write failure rolls back ledger and leaves fighter unchanged")
	cold.store = prior_store
	check(arrive(cold,r,Patterns.CLEAR_STATION) and r.mode == Temper.NONE and r.fighter.profile == Ledger.STOCK,"clear restores the original weapon and preserves the blank")
	check(arrive(cold,r,Patterns.LONG_STATION) and cold.ledger.data.tempered_blank,"same blank can be fitted again without farming")
	check(walk_to(r,Patterns.ENTRY),"walk back to the furnace stairs")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(cold.route is Furnace and cold.route.player == Furnace.OUTLET and cold.route.fighter.profile.reach_px.y == 79,"physical return carries the live temper into the furnace")
	var gate := Expedition.new(path)
	check(gate.equip("gatewright") and gate.ledger.equipped().reach_px.y == 70 and gate.ledger.equipped().light == Ledger.SIDEGRADE.light,"the single applied temper follows a different equipped axe")
	var corrupt := Ledger.DEFAULTS.duplicate()
	corrupt.weapon_temper = Temper.LONG
	check(not Ledger.valid(corrupt),"a temper cannot exist in a checkpoint without the blank")
	corrupt = gate.ledger.snapshot()
	corrupt.weapon_temper = "double"
	check(not Ledger.valid(corrupt),"unknown temper ids cannot load")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Emberforge Patternworks: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
