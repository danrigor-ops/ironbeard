extends "res://tests/fallen_route_smoke.gd"
const Cistern = preload("res://world/blackstone_cistern.gd")
const Bastion = preload("res://world/blackstone_bastion.gd")
const Den = preload("res://world/mine_devourer_den.gd")
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Journal = preload("res://progression/contract_journal.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
const Store = preload("res://progression/checkpoint_store.gd")
var path := "user://cistern-test-%s.json" % OS.get_process_id()

func visit(ex: Expedition) -> Bastion:
	ex.enter_gallery()
	for doorway in [Gallery.LANDING_DOOR,Landing.COURT_DOOR,Court.STAIRS,Mine.CABLE_DOOR,Cable.CANAL_DOOR,Canal.DEN_DOOR,Den.OUTLET]:
		ex.route.player = doorway
		ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Bastion

func _initialize() -> void:
	for row: String in Cistern.MAP:
		check(row.length() == 20,"native width stays 20 tiles")
	var demo := Cistern.new()
	check(not demo.walkable(Cistern.LOWER_SPAN) and demo.walkable(Cistern.UPPER_SPAN),"one dry span at a time")
	check(not walk_to(demo,Cistern.CRANK),"initial flooded span prevents skipping the puzzle")
	check(walk_to(demo,Cistern.LOWER),"lower winch is reachable without a timed sprint")
	demo.step(Vector2.ZERO,"interact")
	check(demo.walkable(Cistern.LOWER_SPAN) and not demo.walkable(Cistern.UPPER_SPAN),"first crank swaps real movement barriers")
	check(walk_to(demo,Cistern.BALANCE) and not walk_to(demo,Cistern.CRANK),"middle lever reachable, upper stair still blocked")
	demo.step(Vector2.ZERO,"interact")
	check(demo.walkable(Cistern.UPPER_SPAN) and not demo.walkable(Cistern.LOWER_SPAN),"middle lever drains upper but floods lower")
	check(not walk_to(demo,Cistern.ENTRY) and walk_to(demo,Cistern.BALANCE),"no backing across submerged span; lever remains within reach")
	demo.step(Vector2.ZERO,"interact")
	check(walk_to(demo,Cistern.ENTRY),"reversal guarantees exit from the middle")
	var old := old_save(35)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer"]: old[key] = true
	var normalized := Ledger.normalize(old)
	check(not normalized.is_empty() and not normalized.cistern_open and normalized.devourer,"v35 migration retains old progress without opening cistern")
	var invalid := Ledger.DEFAULTS.duplicate()
	invalid.cistern_open = true
	check(not Ledger.valid(invalid),"can't save an opened cistern before reaching Blackstone")
	if not Store.new(path).save_checkpoint(normalized):
		check(false,"save clean old-progress checkpoint")
		_finish()
		return
	var ex := Expedition.new(path)
	var b := visit(ex)
	if b == null:
		check(false,"arrived at Bastion")
		_finish()
		return
	check(not b.cistern_open and not Journal.entry(Journal.MAIN,ex.ledger.data).second.is_empty(),"ordinary opening remains")
	b.player = Bastion.CISTERN_EAST
	b.interact()
	check(b.cistern_requested.is_empty(),"rear stair cannot be entered before the work below")
	b.player = Bastion.ENTRY
	check(walk_to(b,Bastion.CISTERN_WEST),"west staircase reachable from real courtyard movement")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Cistern
	if r == null:
		check(false,"cistern opened from west threshold")
		_finish()
		return
	check(r.fighter == b.fighter and r.fighter.hp > 0,"shared class, weapon and health on entry")
	check(walk_to(r,Cistern.LOWER),"move to lower crank")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not ex.ledger.data.cistern_open and walk_to(r,Cistern.BALANCE),"temporary sluice state never grants shortcut")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(r,Cistern.REAR),"reachable rear stair after both lever interactions")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == r and not ex.ledger.data.cistern_open,"rear stair waits for crank")
	check(walk_to(r,Cistern.CRANK),"can reach the final crank with no collision bypass")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.data.cistern_open and r.walkable(Cistern.LOWER_SPAN) and r.walkable(Cistern.UPPER_SPAN),"crank makes both spans permanent")
	check(Journal.entry(Journal.MAIN,ex.ledger.data).second.contains("rear stair"),"journal explains the earned shortcut")
	check(walk_to(r,Cistern.REAR),"physically reach open east stair")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == b and b.player == Bastion.CISTERN_EAST,"arrive on the archer's east side")
	check(b.foe_hp == Bastion.MAX_HP and not ex.ledger.data.blackstone_record,"shortcut skips the exposure, not encounter or evidence")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Cistern and ex.route.player == Cistern.REAR,"opened stair works in reverse")
	ex.reset_or_drill()
	check(ex.route == b and b.player == Bastion.CISTERN_WEST,"retry from shortcut returns to safe west side")
	var cold := Expedition.new(path)
	b = visit(cold)
	check(b != null and b.cistern_open and b.foe_hp == Bastion.MAX_HP,"cold checkpoint restores shortcut but leaves archer intact")
	if b != null:
		b.player = Bastion.CISTERN_WEST
		cold.field_tick(Vector2.ZERO,"interact",false)
		check(cold.route is Cistern and walk_to(cold.route,Cistern.REAR),"saved shortcut remains fully walkable without repeating the puzzle")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blackstone Rain Cistern: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
