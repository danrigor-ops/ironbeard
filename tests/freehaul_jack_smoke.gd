extends "res://tests/lower_canal_smoke.gd"
const Gear = preload("res://progression/field_gear.gd")
const Store = preload("res://progression/checkpoint_store.gd")

func _initialize() -> void:
	var old := old_save(28)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","gatewatch_loot","pump_bled","crew_rescued"]:
		old[key] = true
	old.body_armour = Gear.HAUBERK
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and ex.ledger.data.body_armour == Gear.HAUBERK and not ex.ledger.data.freehaul_loot,"v28 migration keeps the hauberk and grants no jack")
	before_canal(ex)
	ex.field_tick(Vector2.ZERO,"interact",false)
	var canal := ex.route as Canal
	if canal == null:
		printerr("FAIL: usable canal checkpoint")
		quit(1)
		return
	check(walk_to(canal,Canal.LOCKER),"reach maintenance locker from the dry west bank")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not ex.ledger.data.freehaul_loot and canal.status.contains("lower the return bridge"),"before the bridge, the locker explains the optional goal")
	check(walk_to(canal,Canal.WEST),"walk out to the dock")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not ex.armour_changes_safe() and not ex.equip_body_armour(Gear.NONE),"cannot fit gear halfway across the canal")
	for i in range(70):
		ex.field_tick(Vector2.ZERO,"",false)
	check(canal.player == Canal.EAST and walk_to(canal,Canal.RETURN_CRANK),"ride to the real eastern crank")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(canal.walkable(Vector2(304,240)) and ex.ledger.data.canal_bridge and not ex.ledger.data.freehaul_loot,"bridge opens without granting a reward remotely")
	check(walk_to(canal,Vector2(304,240)) and walk_to(canal,Canal.LOCKER),"use real return path to revisit the locker")
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(path+".new"))
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not canal.locker_empty and not ex.ledger.data.freehaul_loot,"blocked save does not consume the new item")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".new"))
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(canal.locker_empty and ex.ledger.body_armour_ids() == [Gear.NONE,Gear.HAUBERK,Gear.JACK],"save the two armours independently")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.body_armour_ids().size() == 3 and ex.ledger.data.body_armour == Gear.HAUBERK,"repeated use doesn't duplicate or force equip")
	check(ex.equip_body_armour(Gear.JACK) and canal.fighter.dodge_cost() == 18,"light armour changes live roll cost")
	var kit := Fighter.new(Ledger.STOCK,Ledger.Fittings.FLEET,Gear.JACK)
	check(kit.dodge_cost() == 12,"Fleet Hinge stacks with the jacket's distinct slot")
	kit.stamina = 12
	check(kit.dodge(Vector2.RIGHT) and kit.stamina == 0,"fourth build combination pays its real cost")
	var f := canal.fighter
	f.aim(Vector2.RIGHT)
	f.guard(true)
	for i in range(10):
		f.step()
	check(f.take_damage(24,Vector2.RIGHT) == "blocked" and f.hp == 94,"light armour takes two more chip damage than stock protection")
	f.guard(false)
	f.guard(true)
	check(f.take_damage(24,Vector2.RIGHT) == "perfect" and f.hp == 94,"perfect guard makes the armour drawback irrelevant")
	var edits := ex.ledger.snapshot()
	edits.canal_bridge = false
	check(not Ledger.valid(edits),"save validation rejects loot before the bridge")
	var cold := Expedition.new(path)
	check(cold.ledger.data.body_armour == Gear.JACK and cold.route.fighter.body_armour == Gear.JACK,"cold load restores the newest body choice")
	before_canal(cold)
	cold.field_tick(Vector2.ZERO,"interact",false)
	check((cold.route as Canal).locker_empty,"locker stays empty on cold re-entry")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Freehaul Jack and ferry locker: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
