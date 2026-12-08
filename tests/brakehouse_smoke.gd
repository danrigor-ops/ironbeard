extends SceneTree
const Exp = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Gear = preload("res://progression/field_gear.gd")
const Brake = Exp.Brake
const Landing = Exp.Landing
const Gallery = Exp.Gallery
const Fighter = Brake.Fighter

var good := 0
var bad := 0

func check(ok: bool, label: String) -> bool:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)
	return ok

func walk(ex: Exp, points: Array) -> bool:
	for end: Vector2 in points:
		for i in range(400):
			var d := end-ex.route.player
			if d.length() < 2 or ex.route.fighter.hp <= 0:
				break
			ex.field_tick(d.normalized(),"",false)
		if not check(ex.route.player.distance_to(end) < 2,"walked to %s in %s" % [end,ex.route.get_script().resource_path]):
			return false
	return true

func use(ex: Exp) -> void:
	ex.field_tick(Vector2.ZERO,"interact",false)

func _initialize() -> void:
	var path := "user://brake-test-%s" % OS.get_process_id()
	var data := Ledger.new_run(Ledger.Kit.DURGAN)
	for key in ["shortcut","sentinel","cache","returned","signal","shift_log"]:
		data[key] = true
	var old := data.duplicate()
	old.version = 32
	for version in range(32+1,Ledger.VERSION+1):
		for key in Ledger.ADDITIONS[version]:
			old.erase(key)
	var store := Store.new(path)
	var expected_migration := data.duplicate()
	expected_migration.journey_partial = true
	check(Ledger.normalize(old) == expected_migration,"v32 imports with no imagined discoveries or reward")
	check(store.save_checkpoint(data),"save prior pre-optional progress")
	var invalid := data.duplicate()
	invalid.brake_mantle = true
	check(not Ledger.valid(invalid),"mantle requires the recovered order")
	var lift := Landing.new()
	lift.player = Landing.BRAKE_DOOR
	lift.interact()
	check(not lift.brake_requested,"the door does not open until the shift log is read")
	var hazard := Brake.new()
	hazard.player = Brake.LANE.get_center()
	hazard.tick = Brake.PULSE-1
	hazard.step(Vector2.ZERO,"",true)
	check(hazard.fighter.hp == 78 and hazard.status.contains("shield"),"unavoidable by ordinary guard, damage only at the kick")
	hazard.tick = Brake.PULSE-1
	hazard.fighter.guard(false)
	hazard.fighter.dodge(Vector2.RIGHT)
	hazard.fighter.step()
	hazard.fighter.step()
	hazard.step(Vector2.ZERO)
	check(hazard.fighter.hp == 78 and hazard.status.contains("missed"),"a correctly timed roll escapes the floor hazard")
	hazard.tick = Brake.PULSE
	hazard.step(Vector2.ZERO)
	check(hazard.fighter.hp == 78,"pulse does not multi-hit")
	var direct := Brake.new()
	direct.player = Vector2(280,176)
	for i in range(58):
		direct.step(Vector2.RIGHT)
	check(direct.player.x > Brake.LANE.end.x and direct.fighter.hp == 100,"patient crossing can clear the active lane before the warned kick")
	var ex := Exp.new(path)
	check(ex.enter_gallery(),"enter from Ironhold")
	if not walk(ex,[Vector2(368,272),Vector2(368,240),Vector2(432,240),Vector2(480,240),Gallery.LANDING_DOOR]):
		cleanup(path)
		return
	use(ex)
	check(ex.route is Landing,"enter real lift scene from gallery")
	if not walk(ex,[Vector2(80,144),Landing.DECK,Vector2(432,144),Vector2(432,272),Landing.BRAKE_DOOR]):
		cleanup(path)
		return
	use(ex)
	check(ex.route is Brake and not ex.in_landing,"learned door leads to the optional brakehouse")
	if ex.route is Brake and walk(ex,[Vector2(112,176),Vector2(112,80),Brake.WHEEL]):
		use(ex)
		check(ex.route.isolated,"sheltered interlock shuts the lane down")
		if walk(ex,[Vector2(302,80),Vector2(350,80),Vector2(350,144),Vector2(480,144),Brake.ORDER]):
			use(ex)
			check(store.load_checkpoint().brake_record and not ex.ledger.data.brake_mantle and ex.route.fighter.hp == 100,"record saves after actual crossing but mantle is still at Ironhold")
			use(ex)
			check(not ex.ledger.data.brake_mantle,"reopening the drawer doesn't grant a second reward")
			ex.reset_or_drill()
			check(ex.in_landing and ex.route.player == Landing.BRAKE_DOOR,"retreat lands at the service door")
			ex.reset_or_drill()
			var blocked_stage := ProjectSettings.globalize_path(path+".new")
			DirAccess.make_dir_absolute(blocked_stage)
			ex.reset_or_drill()
			check(ex.at_forge and not ex.ledger.data.brake_mantle and store.load_checkpoint().brake_record,"forge handover rolls back on failed write")
			DirAccess.remove_absolute(blocked_stage)
			ex = Exp.new(path)
			check(ex.at_forge and ex.ledger.data.brake_mantle and ex.ledger.iron() == 1 and Gear.MANTLE in ex.ledger.body_armour_ids(),"cold Ironhold dispenses exactly one new mantle without spending courier iron")
			check(ex.equip_body_armour(Gear.MANTLE) and not ex.ledger.redeem_brake_order(),"gear equips at safe forge; proof cannot be redeemed twice")
			var wearer := Exp.new(path).route.fighter
			var baseline := Fighter.new(wearer.profile)
			check(wearer.body_armour == Gear.MANTLE and wearer.attack_cost(1) == baseline.attack_cost(1)-3 and wearer.attack_cost(0) == baseline.attack_cost(0) and wearer.dodge_cost() == baseline.dodge_cost()+2,"actual cold-loaded combat costs match the item")
	cleanup(path)

func cleanup(path: String) -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Brakehouse detour: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
