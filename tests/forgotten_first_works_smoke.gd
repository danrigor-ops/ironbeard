extends "res://tests/citadel_command_smoke.gd"
const Works = preload("res://world/forgotten_first_works.gd")

func enter_works(ex: Expedition, chamber: Command) -> Works:
	if chamber == null or not walk_to(chamber,Command.OUTLET):
		return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Works

func _initialize() -> void:
	var seed := old_save(21)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.first_works_seam and not ex.ledger.data.first_works_rubbing,"v21 migrates without inventing a crossing or a witness")
	var command := enter_command(ex,enter_wings(ex))
	var works := enter_works(ex,command)
	if works == null:
		printerr("FAIL: the open command hall tunnel must enter the First Works")
		quit(1)
		return
	check(works.fighter == command.fighter and works.player == Works.ENTRY,"entry preserves the fighter and lands at safe footing")
	check(not works.walkable(Works.BRIDGE) and not works.clear_line(Works.RECEIVER,Works.BRIDGE),"the unpaired seam blocks travel and strikes")
	check(not walk_to(works,Works.WITNESS),"there is no route around the unopened divide")
	check(works.terminal(true) == Works.BURIED_NORTH and works.terminal(false) == Works.SERVICE,"initial settings point along two different world rails")
	check(walk_to(works,Works.SOUTH),"reach the lower relay")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(works.south == Works.Dial.SHARE and works.terminal(false) == Works.RECEIVER and not works.shortcut_open,"the first current points at the seam without lifting it")
	check(walk_to(works,Works.NORTH),"reach the upper relay while the seam is closed")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(works.north == Works.Dial.OPEN_CIRCUIT and not ex.ledger.data.first_works_seam,"a wrong setting vents to the pit and can be changed")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.data.first_works_seam and works.shortcut_open and works.terminal(true) == Works.RECEIVER and not ex.dirty,"the two relays open and save the physical crossing")
	check(works.walkable(Works.BRIDGE) and walk_to(works,Works.WITNESS),"walk across the seam to the optional rubbing")
	check(not ex.ledger.data.first_works_rubbing,"walking past the rubbing does not acquire it")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.data.first_works_rubbing and works.witness_read and works.status.contains("No voice"),"reading preserves the anti-binding rule")
	check(walk_to(works,Works.OUTLET-Vector2(0,-32)) and not works.walkable(Works.OUTLET),"find the lower workshop threshold without claiming another loaded room")
	check(walk_to(works,Works.ENTRY),"the crossing stays reversible")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == command and command.player == Command.OUTLET,"the exit returns to the correct end of the command hall")
	var cold := Expedition.new(path)
	works = enter_works(cold,enter_command(cold,enter_wings(cold)))
	check(works != null and works.witness_read and works.walkable(Works.BRIDGE),"a cold load restores solved geometry and evidence")
	var impossible := cold.ledger.snapshot()
	impossible.first_works_seam = false
	check(not Ledger.valid(impossible),"reject reading the rubbing through a sealed seam")
	impossible.first_works_seam = true
	impossible.ash_general = false
	check(not Ledger.valid(impossible),"reject opening the seam before defeating the General")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Forgotten First Works: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
