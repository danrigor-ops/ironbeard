extends "res://tests/emberforge_patternworks_smoke.gd"
const Quench = preload("res://world/emberforge_quench.gd")

func _initialize() -> void:
	var previous := old_save(39)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank"]:
		previous[key] = true
	var old := Ledger.normalize(previous)
	var s := Store.new(path)
	check(s.save_checkpoint(old) and not old.quench_pattern,"v39 preserves earlier progress without granting the new temper")
	var invalid := old.duplicate()
	invalid.weapon_temper = Temper.CLOSE
	check(not Ledger.valid(invalid),"a checkpoint cannot equip a pattern that wasn't recovered")
	var ex := Expedition.new(path)
	check(not ex.ledger.fit_temper(Temper.CLOSE),"close temper rejects use before recovery")
	var p := enter_patterns(ex)
	if p == null:
		check(false,"expected Patternworks")
		return _finish()
	check(p.walkable(Patterns.OUTLET) and walk_to(p,Patterns.ANNEX),"annex door reached without blocking the original exit")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Quench
	if r == null:
		check(false,"annex transition")
		return _finish()
	check(r.fighter == p.fighter and not r.walkable(Quench.SHUTTER),"the hot rail starts solid and preserves the fighter")
	check(walk_to(r,Quench.CRADLE),"reach the cradle before opening the shutter")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.heat_ticks > 0,"heating the jig starts the visible timer")
	ex.field_tick(Vector2.RIGHT,"dodge",false)
	check(r.fighter.phase == Fighter.Phase.IDLE,"holding tongs prevents rolling")
	check(walk_to(r,Quench.TROUGH) and r.heat_ticks == 0,"taking the service loop cools the jig")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not r.claimed and not s.load_checkpoint().quench_pattern,"cold jig doesn't award the pattern")
	check(walk_to(r,Quench.COUNTERWEIGHT),"the far counterweight is accessible from the long path")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.shortcut_open and r.walkable(Quench.SHUTTER),"counterweight opens a traversable shortcut")
	check(walk_to(r,Quench.CRADLE),"return to heat the jig")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(r,Quench.TROUGH) and r.heat_ticks > 0,"the clean walk along the unlocked rail keeps the jig hot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.claimed and s.load_checkpoint().quench_pattern and not s.load_checkpoint().iron_colossus,"successful quench saves only the optional pattern")
	check(walk_to(r,Quench.ENTRY),"backtrack on foot after quench")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == p and p.close_unlocked and p.player == Patterns.ANNEX,"return grants the new bench without resetting the room")
	check(arrive(ex,p,Patterns.CLOSE_STATION) and p.mode == Temper.CLOSE and s.load_checkpoint().weapon_temper == Temper.CLOSE,"fit the new temper through the real bench and save")
	var tuned := p.fighter.profile
	check(tuned.light.x == Ledger.STOCK.light.x+2 and tuned.light.z == Ledger.STOCK.light.z-6 and tuned.reach_px.x == Ledger.STOCK.reach_px.x-8,"tradeoff changes actual light startup, recovery and range")
	check(tuned.heavy == Ledger.STOCK.heavy and tuned.reach_px.y == Ledger.STOCK.reach_px.y,"close quench leaves the heavy unchanged")
	var cold := Expedition.new(path)
	p = enter_patterns(cold)
	check(p != null and p.mode == Temper.CLOSE and p.close_unlocked,"cold reload restores recipe and temper")
	p.player = Patterns.ANNEX
	cold.field_tick(Vector2.ZERO,"interact",false)
	r = cold.route as Quench
	check(r != null and r.claimed and r.walkable(Quench.SHUTTER) and r.heat_ticks == 0,"reload restores solved state, never a hot carry")
	cold.reset_or_drill()
	check(cold.route == p and arrive(cold,p,Patterns.LONG_STATION) and p.mode == Temper.LONG,"can leave and change back to an ordinary temper")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Emberforge Quench Annex: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
