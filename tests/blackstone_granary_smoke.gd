extends "res://tests/fallen_route_smoke.gd"
const Granary = preload("res://world/blackstone_granary.gd")
const Bastion = preload("res://world/blackstone_bastion.gd")
const Den = preload("res://world/mine_devourer_den.gd")
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
var path := "user://granary-test-%s.json" % OS.get_process_id()

func approach(ex: Expedition) -> Granary:
	ex.enter_gallery()
	for doorway in [Gallery.LANDING_DOOR,Landing.COURT_DOOR,Court.STAIRS,Mine.CABLE_DOOR,Cable.CANAL_DOOR,Canal.DEN_DOOR,Den.OUTLET,Bastion.EAST_GATE]:
		ex.route.player = doorway
		ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Granary

func push(ex: Expedition, g: Granary, by: Vector2i) -> bool:
	var before := g.crate
	if not walk_to(g,g.cell_center(before-by)):
		return false
	ex.field_tick(Vector2.ZERO,"interact",false)
	for i in range(9): ex.field_tick(Vector2.ZERO,"",false)
	return g.crate == before+by

func _initialize() -> void:
	var fixture := Granary.new()
	check(not fixture.walkable(fixture.cell_center(fixture.crate)) and not fixture.walkable(Granary.OUTLET),"crate and locked outlet are physically solid")
	var before := fixture.crate
	fixture.interact()
	check(fixture.crate == before,"distant action cannot move the crate")
	fixture.returned = false
	fixture.player = fixture.cell_center(before+Vector2i.RIGHT)
	fixture.step(Vector2.ZERO,"interact")
	check(fixture.crate == before+Vector2i.LEFT and fixture.crate_display() == fixture.cell_center(before),"push changes collision tile and starts rendered slide")
	fixture.player = fixture.cell_center(before)
	fixture.step(Vector2.ZERO,"interact")
	check(fixture.crate == before+Vector2i.LEFT,"repeated interact cannot chain a slide early")
	for i in range(8): fixture.step(Vector2.ZERO)
	check(fixture.crate_display() == fixture.cell_center(fixture.crate),"visual position reaches authoritative tile")
	fixture.player = fixture.cell_center(fixture.crate+Vector2i.DOWN)
	fixture.interact()
	check(fixture.crate == before+Vector2i.LEFT and fixture.status.contains("wall"),"push against wall leaves crate in place")
	fixture.player = Granary.CRANK
	fixture.interact()
	check(fixture.crate == before and fixture.crate_slid == 0,"reset winch restores wrong turn without restarting route")

	var prior := old_save(10)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge","devourer","blackstone_watch","blackstone_record"]: prior[key] = true
	var out := FileAccess.open(path,FileAccess.WRITE)
	out.store_string(JSON.stringify(prior))
	out.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and not ex.ledger.data.granary_scale and not ex.ledger.data.granary_marks,"v10 migrates preserving the record but no new granary facts")
	var g := approach(ex)
	check(g != null and g.player == Granary.ENTRY and not g.inspected,"granary opens from playable Bastion door")
	check(walk_to(g,Granary.DISPATCH),"dispatch marks are a real optional exploration path")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.data.granary_marks and g.status == Granary.RECEIPT and not ex.ledger.data.granary_scale,"story discovery is saved independently from mechanism")
	var right := true
	for i in range(3):
		right = right and push(ex,g,Vector2i.RIGHT)
	check(right and g.crate == Vector2i(13,6),"real movement can position the crate beneath the scale")
	check(push(ex,g,Vector2i.UP) and push(ex,g,Vector2i.UP) and g.crate == Granary.WEIGH_CELL,"player physically loads the dispatch scale")
	check(g.shortcut_open and g.walkable(Granary.OUTLET) and ex.ledger.data.granary_scale,"scale frees the real outlet and persists")
	check(walk_to(g,Granary.CRANK),"reset remains reachable even after solve")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(g.crate == Granary.WEIGH_CELL and g.shortcut_open,"solved scale cannot be reset or seal route again")
	check(walk_to(g,Granary.ENTRY),"entry is reachable on foot after puzzle")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Bastion and ex.route.player == Bastion.EAST_GATE and ex.route.status.contains("marks"),"return exit reaches precise Bastion door and story callback")
	var loaded := Expedition.new(path)
	g = approach(loaded)
	check(g.inspected and g.crate == Granary.WEIGH_CELL and g.walkable(Granary.OUTLET),"cold entry restores solved puzzle and evidence")
	var bad_state := Ledger.DEFAULTS.duplicate()
	bad_state.granary_scale = true
	check(not Ledger.valid(bad_state),"invented granary progress without levy record is rejected")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blackstone Granary: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
