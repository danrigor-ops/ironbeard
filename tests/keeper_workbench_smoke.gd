extends "res://tests/sunken_spillway_smoke.gd"
const Gear = preload("res://progression/field_gear.gd")
const Home = preload("res://world/ironhold_homecoming.gd")

func advance(f: Fighter, frames: int) -> void:
	for i in range(frames):
		f.step()

func _initialize() -> void:
	var prev := old_save(38)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","spillway_keeper"]:
		prev[key] = true
	var migrated := Ledger.normalize(prev)
	check(not migrated.is_empty() and migrated.spillway_keeper and not migrated.keeper_workbench,"v38 retains the keeper without assuming the reward")
	var invalid := migrated.duplicate()
	invalid.keeper_workbench = true
	invalid.spillway_keeper = false
	check(not Ledger.valid(invalid),"a workbench without a rescued keeper is invalid")
	invalid = migrated.duplicate()
	invalid.body_armour = Gear.COAT
	check(not Ledger.valid(invalid),"the coat cannot be equipped until the bench is open")
	check(Journal.ids(migrated).size() == 7 and Journal.ids(migrated)[5] == Journal.KEEPER and Journal.entry(Journal.KEEPER,migrated).state == "RETURN","journal keeps the keeper sixth with the correct handover task")
	var s := Store.new(path)
	check(s.save_checkpoint(migrated),"prepare a rescued keeper checkpoint")
	var staged := ProjectSettings.globalize_path(path+".new")
	DirAccess.make_dir_absolute(staged)
	var ex := Expedition.new(path)
	check(ex.at_forge and not ex.ledger.data.keeper_workbench and Gear.COAT not in ex.ledger.body_armour_ids(),"blocked write does not grant coat or modify forge")
	DirAccess.remove_absolute(staged)
	ex._offer_ironhold_rewards()
	check(not ex.ledger.data.drowned_king and s.load_checkpoint().keeper_workbench and ex.ledger.data.body_armour == Gear.NONE,"handover commits without defeating the boss or auto-equipping")
	check(Journal.entry(Journal.KEEPER,ex.ledger.data).state == "DONE" and not ex.ledger.open_keeper_workbench(),"journal closes and bench is awarded once")
	check(ex.equip_body_armour(Gear.COAT) and s.load_checkpoint().body_armour == Gear.COAT,"coat equips through the standard forge and saves")
	var cold := Expedition.new(path)
	var f := cold._make_fighter()
	var stock := Fighter.new(cold.ledger.equipped())
	check(f.body_armour == Gear.COAT and f.attack_cost(1) == stock.attack_cost(1)+4 and f.attack_cost(0) == stock.attack_cost(0),"heavy costs four more; light is unchanged after cold reload")
	check(f.dodge(Vector2.RIGHT) and f.stamina == 76,"empty roll begins at the stock cost")
	advance(f,2)
	check(f.take_damage(0,Vector2.LEFT) == "ignored" and f.stamina == 76,"zero damage cannot trigger the perk")
	check(f.take_damage(24,Vector2.LEFT) == "evaded" and f.stamina == 86 and f.hp == 100 and f.evade_feedback_ticks > 0,"a contact in the evade window refunds ten stamina and shows feedback")
	check(f.take_damage(24,Vector2.LEFT) == "evaded" and f.stamina == 86,"two contacts in the same roll refund only once")
	advance(f,Fighter.DODGE_TICKS-2)
	check(f.dodge(Vector2.RIGHT),"a second roll can earn its own refund")
	advance(f,2)
	check(f.take_damage(20,Vector2.RIGHT) == "evaded" and f.stamina == 72,"subsequent roll earns the refund exactly once")
	advance(f,Fighter.DODGE_TICKS-2)
	check(f.dodge(Vector2.RIGHT),"the next roll can be empty")
	advance(f,Fighter.DODGE_TICKS)
	check(f.stamina == 48,"empty roll earns nothing")
	check(f.dodge(Vector2.RIGHT) and f.take_damage(15,Vector2.LEFT) == "hit" and f.stamina == 24,"damage during startup doesn't refund a mistimed roll")
	stock.dodge(Vector2.RIGHT)
	advance(stock,2)
	check(stock.take_damage(24,Vector2.LEFT) == "evaded" and stock.stamina == 76,"stock invulnerability is unchanged")
	cold._open_homecoming()
	var home := cold.route as Home
	check(home.keeper_workbench and walk_to(home,Home.WORKBENCH),"reach the restored bench in epilogue on foot")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(home.status.begins_with("KEEPER:") and home.page < 0,"keeper has distinct dialogue that doesn't trigger credits")
	check(not Home.new().keeper_workbench,"epilogue without a rescue has no bench")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Sluicekeeper workbench: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
