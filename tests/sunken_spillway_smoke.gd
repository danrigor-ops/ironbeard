extends "res://tests/sunken_boulevard_smoke.gd"
const Bellway = preload("res://world/sunken_bellway.gd")
const Spillway = preload("res://world/sunken_spillway.gd")
const Memorial = preload("res://world/sunken_memorial.gd")
const Journal = preload("res://progression/contract_journal.gd")
const Store = preload("res://progression/checkpoint_store.gd")

func time_after_crest(room: Spillway, lane: int) -> void:
	for i in range(Spillway.PERIOD):
		if room.rhythm(lane) == Spillway.END+2:
			return
		room.step(Vector2.ZERO)

func check_bellway(ex: Expedition, b: Boulevard) -> void:
	if not walk_to(b,Boulevard.SPILLWAY):
		check(false,"reach the keeper's west stair")
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	var refuge := ex.route as Spillway
	if refuge == null or not walk_to(refuge,Spillway.BELLWAY):
		check(false,"reach the bellway sign after rescue")
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	var room := ex.route as Bellway
	if room == null:
		check(false,"keeper's stair links to the bellway")
		return
	check(room.fighter == b.fighter and room.fighter == refuge.fighter,"the expedition carries the same fighter through the forward route")
	for row: String in Bellway.MAP:
		check(row.length() == 20,"bellway fits the native viewport")
	check(not room.drained and not room.walkable(Bellway.WEST_SILL) and not room.walkable(Bellway.EAST_SILL),"pressurized chambers really block the two stone sills")
	check(room.walkable(Bellway.NORTH_BRIDGE) and not room.walkable(Bellway.SOUTH_BRIDGE) and not walk_to(room,Bellway.OUTLET),"only the north gangway is down; the exit cannot be reached directly")
	check(walk_to(room,Bellway.WEST_WHEEL),"west wheel is reachable from entrance")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not room.walkable(Bellway.NORTH_BRIDGE) and not walk_to(room,Bellway.MID_WHEEL),"raising the north gangway closes actual collision")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(room,Bellway.MID_WHEEL),"west wheel can restore access to the island")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(room.walkable(Bellway.SOUTH_BRIDGE) and walk_to(room,Bellway.EAST_WHEEL),"center wheel gives the east route")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not walk_to(room,Bellway.MID_WHEEL),"east can close the south gangway without an invisible crossing")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(room,Bellway.MID_WHEEL),"east wheel provides a safe return to the island")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(room,Bellway.ENTRY),"middle wheel opens the original shore again")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == refuge and refuge.player == Spillway.BELLWAY,"backtracking exits at the sign, not the first surge")
	ex.field_tick(Vector2.ZERO,"interact",false)
	room = ex.route as Bellway
	if room == null: return
	check(walk_to(room,Bellway.MID_WHEEL),"repeat crossing starts north-down")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(room,Bellway.OUTLET),"north entry to south exit is continuous without combat")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var memorial := ex.route as Memorial
	check(memorial != null and memorial.has_wedge and memorial.fighter == b.fighter and not ex.ledger.data.drowned_king,"real memorial fight is intact with no invented victory")
	ex.reset_or_drill()
	check(ex.route == b and b.player == Boulevard.OUTLET,"memorial retreat lands at the usual boulevard door")

func check_drained_bellway(ex: Expedition, b: Boulevard) -> void:
	check(walk_to(b,Boulevard.ENTRY),"return to the upstream regulator")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var sluice := ex.route as Sluice
	if sluice == null:
		check(false,"expect upstream sluice")
		return
	check(walk_to(sluice,Sluice.EAST),"east regulator accessible")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(Store.new(path).load_checkpoint().sluice_mode == Sluice.DRAINED,"normal regulator interaction saves drained water")
	var reloaded := Expedition.new(path)
	b = enter_boulevard(reloaded)
	if b == null or not walk_to(b,Boulevard.SPILLWAY):
		check(false,"cold-loaded drained boulevard retains west stair")
		return
	reloaded.field_tick(Vector2.ZERO,"interact",false)
	var refuge := reloaded.route as Spillway
	if refuge == null or not walk_to(refuge,Spillway.BELLWAY):
		check(false,"cold-loaded rescue opens bellway")
		return
	reloaded.field_tick(Vector2.ZERO,"interact",false)
	var room := reloaded.route as Bellway
	if room == null:
		check(false,"cold-loaded route enters bellway")
		return
	check(room.drained and room.walkable(Bellway.WEST_SILL) and room.walkable(Bellway.EAST_SILL),"drain lowers both channels to real stone crossings")
	check(walk_to(room,Bellway.WEST_SILL) and walk_to(room,Bellway.INSCRIPTION),"reach old walking route without using the wheels")
	reloaded.field_tick(Vector2.ZERO,"interact",false)
	check(room.status.contains("bring a neighbour") and room.north_down,"drained route exposes a lore interaction without moving the gangway")
	check(walk_to(room,Bellway.EAST_SILL) and walk_to(room,Bellway.OUTLET) and room.fighter.hp == 100,"walk the lower route to the east stair on stock gear")
	reloaded.field_tick(Vector2.ZERO,"interact",false)
	check(reloaded.route is Memorial and not reloaded.ledger.data.drowned_king,"same live boss awaits after taking the stone walk")

func _initialize() -> void:
	var r := Spillway.new()
	for row: String in Spillway.MAP:
		check(row.length() == 20,"every spillway row fits native width")
	r.flow_clock = Spillway.WARN
	check(r.warning(0) and not r.crest(0).has_area(),"first warning is readable without hurting the player")
	r.flow_clock = Spillway.CREST
	var west_front := r.crest(0)
	r.flow_clock += 10
	check(r.crest(0).position.x < west_front.position.x and r.crest(0).position.y == west_front.position.y,"first crest travels west")
	r.flow_clock = Spillway.PERIOD+Spillway.CREST-Spillway.OFFSET[1]
	var north_front := r.crest(1)
	r.flow_clock += 10
	check(r.crest(1).position.y > north_front.position.y and r.crest(1).position.x == north_front.position.x,"second crest falls south after a different warning")

	var sweep := Spillway.new()
	sweep.flow_clock = Spillway.CREST+16
	sweep.player = sweep.crest(0).get_center()
	check(sweep.walkable(sweep.player),"test contact on reachable water gate")
	var origin := sweep.player
	sweep.step(Vector2.ZERO)
	check(sweep.fighter.hp == 82 and sweep.player.x < origin.x,"exposed crest deals one distinct blow and obeys terrain")
	var hit_hp := sweep.fighter.hp
	for i in range(7):
		sweep.step(Vector2.ZERO)
	check(sweep.fighter.hp == hit_hp,"same crest never drains health every frame")

	var brace := Spillway.new()
	brace.flow_clock = Spillway.CREST+16
	brace.player = brace.crest(0).get_center()
	brace.fighter.aim(Vector2.RIGHT)
	brace.step(Vector2.ZERO,"",true)
	check(brace.fighter.hp == 100 and brace.fighter.last_defense == "perfect","facing into a fresh crest rewards a timed guard")
	var roll := Spillway.new()
	roll.flow_clock = Spillway.CREST+16
	roll.player = roll.crest(0).get_center()
	roll.fighter.dodge(Vector2.RIGHT)
	roll.fighter.step()
	roll.fighter.step()
	roll.step(Vector2.ZERO)
	check(roll.fighter.hp == 100 and roll.was_contact[0],"a timed roll can slip through the leading edge")

	var old := old_save(37)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight"]: old[key] = true
	var s := Store.new(path)
	check(s.save_checkpoint(Ledger.normalize(old)),"legitimate v37 migrated checkpoint")
	var ex := Expedition.new(path)
	check(not ex.ledger.data.spillway_keeper and Journal.entry(Journal.MAIN,ex.ledger.data).second.contains("west stair"),"old saves do not grant the wedge; journal points to it")
	var b := enter_boulevard(ex)
	if b == null:
		check(false,"expected Flooded Boulevard")
		_finish()
		return
	check(walk_to(b,Boulevard.SPILLWAY),"west stair accessible in normal pressure")
	ex.field_tick(Vector2.ZERO,"interact",false)
	r = ex.route as Spillway
	if r == null:
		check(false,"sill enters optional spillway")
		_finish()
		return
	check(r.fighter == b.fighter and not r.walkable(Vector2(208,240)),"same fighter; dry return route begins closed")
	check(walk_to(r,Vector2(144,176)),"approach the west crest from shelter")
	time_after_crest(r,0)
	check(walk_to(r,Vector2(272,176)) and r.fighter.hp == 100,"walk first channel at slack without damage")
	check(walk_to(r,Vector2(336,112)),"cross the sheltered platform to second staging point")
	time_after_crest(r,1)
	check(walk_to(r,Vector2(464,112)) and r.fighter.hp == 100,"walk second channel at slack without damage")
	check(walk_to(r,Spillway.BELLWAY),"unrescued route can see the way forward")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == r,"keeper's bellway stays locked until rescue")
	check(walk_to(r,Spillway.KEEPER),"the keeper is reachable by real movement on stock gear")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.claimed and r.walkable(Vector2(208,240)) and not r.warning(0) and not r.crest(1).has_area(),"keeper drains both fronts and pins solid return grates")
	check(s.load_checkpoint().spillway_keeper and not ex.ledger.data.drowned_king and not ex.ledger.data.refuge_names,"save records keeper separately without skipping boss or naming the refuge")
	check(walk_to(r,Vector2(400,240)) and walk_to(r,Spillway.ENTRY),"physically use the short return grates through both walls")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == b and b.player == Boulevard.SPILLWAY,"normal exit returns precisely at the optional stair")
	var cold := Expedition.new(path)
	b = enter_boulevard(cold)
	b.player = Boulevard.SPILLWAY
	cold.field_tick(Vector2.ZERO,"interact",false)
	check((cold.route as Spillway).claimed and cold.route.walkable(Vector2(208,240)),"re-entry restores dry grates and keeper")
	cold.reset_or_drill()
	b = cold.route as Boulevard
	b.player = Boulevard.OUTLET
	cold.field_tick(Vector2.ZERO,"interact",false)
	var hall := cold.route as Memorial
	if hall == null:
		check(false,"memorial stair should still work")
		_finish()
		return
	check(hall.has_wedge and not hall.has_names and hall.foe_hp == Memorial.MAX_HP,"carry optional wedge without replacing old clue or boss")
	check(walk_to(hall,Memorial.WEDGE_POST),"reachable wedge post before the throne encounter")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(hall.relief_shelf and hall.sheltered(Memorial.SOUTH_REFUGE.get_center()) and not hall.side_stone,"deployed wedge creates independent south refuge")
	hall.tide = Memorial.SOUTH_TIDE
	check(not hall.tide_threatens(Memorial.SOUTH_REFUGE.get_center()) and hall.tide_threatens(Memorial.SOUTH_REFUGE.get_center()+Vector2(40,0)),"shelf changes actual damaging tide boundaries, not just visuals")
	cold.reset_or_drill()
	check_bellway(cold,b)
	check_drained_bellway(cold,b)
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Sunken Spillway Refuge: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
