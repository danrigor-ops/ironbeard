extends RefCounted
const Route = preload("res://world/fallen_route.gd")
const Freight = preload("res://world/ironhold_counterweight.gd")
const Shift = preload("res://world/ironhold_second_shift.gd")
const Home = preload("res://world/ironhold_homecoming.gd")
const Throne = preload("res://world/throne_hollow_king.gd")
const Vault = preload("res://world/throne_binding_vault.gd")
const Warden = preload("res://world/forgotten_warden_sanctum.gd")
const Workshop = preload("res://world/forgotten_echo_workshop.gd")
const Aqueduct = preload("res://world/forgotten_return_aqueduct.gd")
const NamesArchive = preload("res://world/forgotten_names_archive.gd")
const Works = preload("res://world/forgotten_first_works.gd")
const Command = preload("res://world/citadel_command_hall.gd")
const Clinic = preload("res://progression/clinic_kit.gd")
const Triage = preload("res://world/citadel_triage_post.gd")
const Wings = preload("res://world/citadel_salvage_wings.gd")
const Terrace = preload("res://world/citadel_ash_terrace.gd")
const Slag = preload("res://world/emberforge_slag_watch.gd")
const Pouring = preload("res://world/emberforge_pouring.gd")
const Casting = preload("res://world/emberforge_casting.gd")
const Quench = preload("res://world/emberforge_quench.gd")
const Patterns = preload("res://world/emberforge_patternworks.gd")
const Furnace = preload("res://world/emberforge_furnace.gd")
const Memorial = preload("res://world/sunken_memorial.gd")
const Bellway = preload("res://world/sunken_bellway.gd")
const Spillway = preload("res://world/sunken_spillway.gd")
const Boulevard = preload("res://world/sunken_boulevard.gd")
const Sluice = preload("res://world/sunken_sluice.gd")
const Hall = preload("res://world/blackstone_oath_hall.gd")
const Quarry = preload("res://world/blackstone_quarry_refuge.gd")
const Loft = preload("res://world/blackstone_watch_loft.gd")
const Granary = preload("res://world/blackstone_granary.gd")
const Cistern = preload("res://world/blackstone_cistern.gd")
const Bastion = preload("res://world/blackstone_bastion.gd")
const Den = preload("res://world/mine_devourer_den.gd")
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Survey = preload("res://world/mine_counterload.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Bell = preload("res://world/gate_bellfoundry.gd")
const Brake = preload("res://world/fallen_brakehouse.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Fittings = preload("res://combat/shield_fitting.gd")
const Fighter = preload("res://combat/fighter.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")

var ledger := Ledger.new()
var store: Store
var route: Route
var at_forge := false
var drill := false
var in_gallery := false
var in_landing := false
var gallery_return: Gallery
var bell_return: Gallery
var brake_return: Landing
var landing_return: Landing
var court_return: Court
var survey_return: Mine
var mine_return: Mine
var cable_return: Cable
var canal_return: Canal
var den_return: Den
var cistern_return: Bastion
var bastion_return: Bastion
var granary_return: Granary
var loft_return: Granary
var quarry_return: Loft
var hall_return: Hall
var sluice_return: Sluice
var spillway_return: Boulevard
var bellway_return: Spillway
var boulevard_return: Boulevard
var memorial_return: Memorial
var furnace_return: Furnace
var pouring_return: Patterns
var patterns_return: Patterns
var quench_return: Patterns
var casting_return: Casting
var slag_return: Casting
var terrace_return: Terrace
var wings_return: Wings
var triage_return: Wings
var command_return: Command
var works_return: Works
var archive_return: Works
var aqueduct_return: NamesArchive
var workshop_return: Workshop
var warden_return: Warden
var vault_return: Vault
var note := ""
var dirty := false

func _init(path := "user://ironbeard_checkpoint.json") -> void:
	store = Store.new(path)
	ledger.restore(store.load_checkpoint())
	note = store.issue
	at_forge = ledger.data.returned
	_enter_barracks(false)
	if at_forge:
		_offer_ironhold_rewards()

func _make_fighter() -> Fighter:
	return Fighter.new(ledger.equipped(),ledger.data.fitting,ledger.data.body_armour,ledger.data.discipline_mask,ledger.data.hero)

func _enter_barracks(practice: bool) -> void:
	drill = practice
	in_gallery = false
	in_landing = false
	gallery_return = null
	bell_return = null
	brake_return = null
	landing_return = null
	court_return = null
	survey_return = null
	mine_return = null
	cable_return = null
	canal_return = null
	den_return = null
	cistern_return = null
	bastion_return = null
	granary_return = null
	loft_return = null
	quarry_return = null
	hall_return = null
	sluice_return = null
	spillway_return = null
	bellway_return = null
	boulevard_return = null
	memorial_return = null
	furnace_return = null
	pouring_return = null
	patterns_return = null
	quench_return = null
	casting_return = null
	slag_return = null
	terrace_return = null
	wings_return = null
	triage_return = null
	command_return = null
	works_return = null
	archive_return = null
	aqueduct_return = null
	workshop_return = null
	warden_return = null
	vault_return = null
	route = Route.new()
	route.fighter = _make_fighter()
	route.shortcut_open = ledger.data.shortcut
	route.claimed = ledger.data.cache
	if ledger.data.sentinel and not drill:
		route.foe_state = Route.Sentry.DEAD
		route.foe_hp = 0
		route.status = "Continue from the barracks entrance."
	if drill:
		route.status = "%s drill. The cache does not respawn." % ledger.equipped().label

func enter_gallery() -> bool:
	if not at_forge or not ledger.data.returned:
		return false
	_offer_ironhold_rewards()
	var gallery := Gallery.new()
	gallery.fighter = _make_fighter()
	if ledger.data.signal:
		gallery.restore_signal()
	in_gallery = true
	in_landing = false
	gallery_return = null
	landing_return = null
	court_return = null
	mine_return = null
	cable_return = null
	canal_return = null
	den_return = null
	cistern_return = null
	bastion_return = null
	granary_return = null
	loft_return = null
	hall_return = null
	sluice_return = null
	spillway_return = null
	bellway_return = null
	boulevard_return = null
	memorial_return = null
	furnace_return = null
	pouring_return = null
	patterns_return = null
	quench_return = null
	casting_return = null
	slag_return = null
	terrace_return = null
	wings_return = null
	triage_return = null
	command_return = null
	works_return = null
	archive_return = null
	aqueduct_return = null
	workshop_return = null
	warden_return = null
	vault_return = null
	drill = false
	at_forge = false
	route = gallery
	if not dirty:
		note = ""
	return true

func _enter_landing(gallery: Gallery) -> void:
	gallery.landing_requested = false
	gallery_return = gallery
	var landing := Landing.new()
	landing.fighter = route.fighter
	if ledger.data.shift_log:
		landing.restore_log()
	in_gallery = false
	in_landing = true
	route = landing

func _leave_landing() -> void:
	in_landing = false
	in_gallery = true
	route = gallery_return
	gallery_return = null
	route.player = Gallery.LANDING_DOOR
	route.status = "Shift log recovered. Return by the lower shutter." if ledger.data.shift_log else "The lift landing is still open."

func _enter_brake(landing: Landing) -> void:
	landing.brake_requested = false
	brake_return = landing
	var brake := Brake.new()
	brake.fighter = route.fighter
	if ledger.data.brake_record:
		brake.restore_order()
	route = brake
	in_landing = false

func _leave_brake() -> void:
	var defeated := route.fighter.hp <= 0
	route = brake_return
	brake_return = null
	in_landing = true
	route.player = Landing.BRAKE_DOOR
	if defeated:
		route.fighter = _make_fighter()
		gallery_return.fighter = route.fighter
	if ledger.data.brake_record:
		route.status = "Take the brake crew's order to the smith."

func _enter_bell(gallery: Gallery) -> void:
	gallery.bell_requested = false
	bell_return = gallery
	var bell := Bell.new()
	bell.fighter = route.fighter
	if ledger.data.bell_clapper:
		bell.restore_contract()
	route = bell
	in_gallery = false

func _leave_bell() -> void:
	var defeated := route.fighter.hp <= 0
	route = bell_return
	bell_return = null
	in_gallery = true
	route.player = Gallery.BELL_DOOR
	if defeated:
		route.fighter = _make_fighter()
	if ledger.data.bell_clapper:
		route.status = "Bring the clapper to Ironhold's smith."

func _offer_ironhold_rewards() -> void:
	var already_has_mantle: bool = ledger.data.brake_mantle
	_offer_brake_reward()
	_offer_survey_reward()
	_offer_oven_reward()
	_offer_keeper_reward()
	if not at_forge or dirty:
		return
	var prior := ledger.snapshot()
	if not ledger.restore_ironhold_bell():
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	note = "The smith: The bell is up. I packed a dressing and the crew’s mantle." if not already_has_mantle and ledger.data.brake_mantle else "The smith: Ring it once for me. The infirmary packed you a dressing."

func _offer_oven_reward() -> void:
	if not at_forge or dirty:
		return
	var prior := ledger.snapshot()
	if not ledger.open_common_oven():
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	note = "The smith: The common oven is lit. The names go on its door. +40 XP."

func _offer_keeper_reward() -> void:
	if not at_forge or dirty:
		return
	var prior := ledger.snapshot()
	if not ledger.open_keeper_workbench():
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	note = "The keeper opened a repair bench. Sluicekeeper Coat added to Field Pack."

func _offer_survey_reward() -> void:
	if not at_forge or dirty:
		return
	var prior := ledger.snapshot()
	if not ledger.commission_survey_lift():
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	note = "The survey gave us a relief shaft. T / D-pad Right: take the lift to Pumpworks."

func pack_clinic_kit(id: String) -> bool:
	if not at_forge or dirty:
		return false
	var prior := ledger.snapshot()
	if not ledger.pack_clinic_kit(id):
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	note = ""
	return true

func use_field_treatment() -> bool:
	# The clinic kit takes priority only if it can help. Neither treatment
	# is consumed on a failed checkpoint write.
	if at_forge or drill or route is Home or route is Shift or route is Freight or route.fighter.hp <= 0 or dirty:
		return false
	var patient := route.fighter
	var id: String = ledger.data.clinic_kit
	if not Clinic.ready(ledger.data) or (id == Clinic.WRAP and patient.hp >= 100) or (id == Clinic.SALT and patient.stamina >= Fighter.MAX_STAMINA):
		return use_bell_dressing()
	var prior := ledger.snapshot()
	if not ledger.spend_clinic_kit():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	note = ""
	var amount: int = Clinic.AMOUNT[id]
	if id == Clinic.WRAP:
		var gained := mini(100-patient.hp,amount)
		patient.hp += gained
		route.status = "Red Wrap: +%d health." % gained
	else:
		var gained := mini(Fighter.MAX_STAMINA-patient.stamina,amount)
		patient.stamina += gained
		route.status = "Ember Salts: +%d stamina." % gained
	return true

func use_bell_dressing() -> bool:
	if at_forge or drill or route is Home or route is Shift or route is Freight or route.fighter.hp <= 0 or route.fighter.hp >= 100 or dirty:
		return false
	var prior := ledger.snapshot()
	if not ledger.spend_bell_dressing():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	note = ""
	route.fighter.hp = mini(100,route.fighter.hp+30)
	route.status = "Infirmary dressing used. Recovered up to 30 health."
	return true

func _offer_brake_reward() -> void:
	if not at_forge or dirty:
		return
	var prior := ledger.snapshot()
	if not ledger.redeem_brake_order():
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	note = "The smith: They tore their coats into splints. Take the last one. I / R3 opens your pack."

func _enter_court(landing: Landing) -> void:
	var court := Court.new()
	if landing.crew_requested:
		court.start_via_crew()
	landing.court_requested = false
	landing.crew_requested = false
	landing_return = landing
	court.fighter = landing.fighter
	if ledger.data.gatekeeper:
		court.restore_victory()
	court.rack_empty = ledger.data.gatewatch_loot
	in_landing = false
	route = court

func _leave_court(retry := false) -> void:
	var court := route as Court
	route = landing_return
	landing_return = null
	in_landing = true
	route.player = Landing.CREW_DOOR if court.crew else Landing.COURT_DOOR
	if retry and court.fighter.hp <= 0:
		route.fighter = _make_fighter()
		gallery_return.fighter = route.fighter
	if ledger.data.gatekeeper:
		route.status = "The Gatekeeper is down. The lower stairs are open."

func _enter_survey(mine: Mine) -> void:
	mine.survey_requested = false
	survey_return = mine
	var survey := Survey.new()
	survey.fighter = mine.fighter
	if ledger.data.survey_mode != Survey.NONE:
		survey.restore_survey(ledger.data.survey_mode)
	route = survey

func _leave_survey() -> void:
	var defeated := route.fighter.hp <= 0
	route = survey_return
	survey_return = null
	route.player = Mine.SURVEY_DOOR
	if defeated:
		var fresh := _make_fighter()
		for room: Route in [route,court_return,landing_return,gallery_return]:
			room.fighter = fresh
	if ledger.data.survey_mode != Survey.NONE:
		route.status = "Take the relief-shaft survey plate to Ironhold."

func enter_survey_lift() -> bool:
	if not at_forge or not ledger.data.survey_lift or not ledger.data.pump_bled:
		return false
	# Build the real return chain; the lift skips traversal, not authored prerequisites.
	if not enter_gallery():
		return false
	_enter_landing(route as Gallery)
	var lift := route as Landing
	if not lift.shortcut_open:
		lift.align_deck()
	_enter_court(lift)
	_enter_mine(route as Court)
	route.status = "Survey lift arrived. Q / START exits by the original route."
	return true

func _enter_mine(court: Court) -> void:
	court.mine_requested = false
	court_return = court
	var mine := Mine.new()
	mine.fighter = court.fighter
	if ledger.data.pump_bled:
		mine.restore_pump(ledger.data.blacksteel)
	route = mine

func _leave_mine(retry := false) -> void:
	var mine := route as Mine
	route = court_return
	court_return = null
	route.player = Court.STAIRS
	if retry and mine.fighter.hp <= 0:
		var ready := _make_fighter()
		route.fighter = ready
		# All connected rooms use the same actor, including after an environmental KO.
		landing_return.fighter = ready
		gallery_return.fighter = ready
	if ledger.data.blacksteel:
		route.status = "Blacksteel recovered. Take it back to the Ironhold smith."
	elif ledger.data.pump_bled:
		route.status = "The first pump is depressurized."

func _enter_cable(mine: Mine) -> void:
	mine.cable_requested = false
	mine_return = mine
	var cable := Cable.new()
	cable.fighter = mine.fighter
	cable.surveyed_service = ledger.data.survey_mode != Survey.NONE
	if ledger.data.crew_rescued:
		cable.restore_crew(ledger.data.crew_isolated)
	route = cable

func _leave_cable(retry := false) -> void:
	var cable := route as Cable
	route = mine_return
	mine_return = null
	route.player = Mine.CABLE_DOOR
	if retry and cable.fighter.hp <= 0:
		var ready := _make_fighter()
		route.fighter = ready
		court_return.fighter = ready
		landing_return.fighter = ready
		gallery_return.fighter = ready
	if ledger.data.crew_rescued:
		route.status = "Mara and the lift crew are safe. Return to Ironhold."

func _enter_canal(cable: Cable) -> void:
	cable.canal_requested = false
	cable_return = cable
	var canal := Canal.new()
	canal.fighter = cable.fighter
	canal.configure_crew(ledger.data.crew_isolated)
	if ledger.data.canal_bridge:
		canal.restore_canal()
	canal.locker_empty = ledger.data.freehaul_loot
	route = canal

func _leave_canal() -> void:
	route = cable_return
	cable_return = null
	route.player = Cable.CANAL_DOOR
	if ledger.data.canal_bridge:
		route.status = "The lower return bridge is down."

func _enter_den(canal: Canal) -> void:
	canal.den_requested = false
	canal_return = canal
	var den := Den.new()
	den.clue = canal.seen_sounding
	den.reinforced_bait = canal.seen_sounding and not canal.preserved_hauler
	den.fighter = canal.fighter
	if ledger.data.devourer:
		den.restore_victory()
	route = den

func _leave_den(retry := false) -> void:
	var den := route as Den
	route = canal_return
	canal_return = null
	route.player = Canal.DEN_DOOR
	if retry and den.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
	if ledger.data.devourer:
		route.status = "The east road is open. Blackstone lies beyond the mine."

func _enter_bastion(den: Den) -> void:
	den.bastion_requested = false
	den_return = den
	var bastion := Bastion.new()
	bastion.fighter = den.fighter
	bastion.cistern_open = ledger.data.cistern_open
	if ledger.data.blackstone_record:
		bastion.restore_record()
	elif ledger.data.blackstone_watch:
		bastion.clear_watch()
	route = bastion

func _leave_bastion(retry := false) -> void:
	var bastion := route as Bastion
	route = den_return
	den_return = null
	route.player = Den.OUTLET
	if retry and bastion.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
	if ledger.data.blackstone_record:
		route.status = "The levy record contradicts the Crown. Take it back to Ironhold."

func _enter_cistern(bastion: Bastion) -> void:
	var side := bastion.cistern_requested
	bastion.cistern_requested = ""
	cistern_return = bastion
	var cistern := Cistern.new()
	cistern.fighter = bastion.fighter
	if ledger.data.cistern_open:
		cistern.restore_stair()
	if side == "east":
		cistern.player = Cistern.REAR
	route = cistern

func _leave_cistern(east: bool) -> void:
	var bastion := cistern_return
	route = bastion
	cistern_return = null
	bastion.cistern_open = ledger.data.cistern_open
	bastion.player = Bastion.CISTERN_EAST if east else Bastion.CISTERN_WEST
	# No old bolt can freeze in mid-air then hit the player after a room change.
	bastion.bolt_ticks = 0
	if bastion.foe_state == Route.Sentry.WINDUP:
		bastion.foe_state = Route.Sentry.WATCH
	bastion.status = "The rear stair puts you above the archer's old firing lane." if east else "The wet stair returns to the west courtyard."

func _enter_granary(bastion: Bastion) -> void:
	bastion.granary_requested = false
	bastion_return = bastion
	var granary := Granary.new()
	granary.fighter = bastion.fighter
	granary.inspected = ledger.data.granary_marks
	granary.cistern_tally = ledger.data.cistern_open
	granary.ration_book = ledger.data.ration_book
	if ledger.data.granary_scale:
		granary.restore_scale()
	route = granary

func _leave_granary() -> void:
	route = bastion_return
	bastion_return = null
	route.player = Bastion.EAST_GATE
	if ledger.data.granary_marks:
		route.status = "The levy ledger and the crates disagree. Keep the dispatch marks."

func _enter_watch_loft(granary: Granary) -> void:
	granary.loft_requested = false
	loft_return = granary
	var room := Loft.new()
	room.fighter = granary.fighter
	if ledger.data.blackstone_exit_order:
		room.restore_register()
	route = room

func _leave_watch_loft() -> void:
	var room := route as Loft
	route = loft_return
	loft_return = null
	route.player = Granary.WATCH_LOFT
	if room.fighter.hp <= 0:
		var ready := _make_fighter()
		for previous: Route in [route,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			previous.fighter = ready
	route.status = "The order is safe. One sentry tried to get them out." if ledger.data.blackstone_exit_order else "The east watch loft can be tried again."

func _enter_quarry(loft: Loft) -> void:
	loft.refuge_requested = false
	quarry_return = loft
	var quarry := Quarry.new()
	quarry.fighter = loft.fighter
	quarry.restore_refuge(ledger.data.quarry_anchor,ledger.data.quarry_register)
	route = quarry

func _leave_quarry() -> void:
	route = quarry_return
	quarry_return = null
	route.player = Loft.REFUGE

func _quarry_to_hall() -> void:
	var from := loft_return
	quarry_return = null
	loft_return = null
	_enter_hall(from)
	var hall := route as Hall
	hall.via_clerk = true
	hall.player = Hall.CLERK_ENTRY
	hall.status = "The clerk's passage leaves you at the north balcony."

func _enter_hall(granary: Granary) -> void:
	granary.hall_requested = false
	granary_return = granary
	var hall := Hall.new()
	hall.fighter = granary.fighter
	hall.evidence = ledger.data.granary_marks
	if ledger.data.hollow_knight:
		hall.restore_victory()
	route = hall

func _leave_hall(retry := false) -> void:
	var hall := route as Hall
	route = granary_return
	granary_return = null
	route.player = Granary.OUTLET
	if retry and hall.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
	if ledger.data.hollow_knight:
		route.status = "The inner watch has fallen. The old sluice leads below."

func _enter_sluice(hall: Hall) -> void:
	hall.sluice_requested = false
	hall_return = hall
	var sluice := Sluice.new()
	sluice.fighter = hall.fighter
	sluice.mode = ledger.data.sluice_mode
	sluice.register_read = ledger.data.evacuation_register
	if sluice.mode == Sluice.DRAINED:
		sluice.status = "The lower causeway remains drained. Both banks have regulators."
	route = sluice

func _leave_sluice() -> void:
	route = hall_return
	hall_return = null
	route.player = Hall.GATE
	if ledger.data.evacuation_register:
		route.status = "The watch kept its oath. The flood door kept people in."

func _enter_boulevard(sluice: Sluice) -> void:
	sluice.boulevard_requested = false
	sluice_return = sluice
	var boulevard := Boulevard.new()
	boulevard.fighter = sluice.fighter
	boulevard.configure(sluice.mode,ledger.data.boulevard_bridge,ledger.data.refuge_names)
	route = boulevard

func _leave_boulevard() -> void:
	route = sluice_return
	sluice_return = null
	route.player = Sluice.OUTLET
	if ledger.data.refuge_names:
		route.status = "The refuge remembers the names the Crown omitted."
	elif ledger.data.boulevard_bridge:
		route.status = "The boulevard return bridge is down."

func _enter_spillway(boulevard: Boulevard) -> void:
	boulevard.spillway_requested = false
	spillway_return = boulevard
	var room := Spillway.new()
	room.fighter = boulevard.fighter
	if ledger.data.spillway_keeper:
		room.restore_keeper()
	route = room

func _leave_spillway() -> void:
	var room := route as Spillway
	route = spillway_return
	spillway_return = null
	route.player = Boulevard.SPILLWAY
	if room.fighter.hp <= 0:
		var ready := _make_fighter()
		for previous: Route in [route,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			previous.fighter = ready
	if ledger.data.spillway_keeper:
		route.status = "The keeper is safe. The memorial has a south pilaster for the wedge."

func _enter_bellway(spillway: Spillway) -> void:
	spillway.bellway_requested = false
	bellway_return = spillway
	var room := Bellway.new()
	room.fighter = spillway.fighter
	room.configure(spillway_return.mode)
	route = room

func _leave_bellway() -> void:
	route = bellway_return
	bellway_return = null
	route.player = Spillway.BELLWAY

func _enter_memorial_from_bellway() -> void:
	var boulevard := spillway_return
	bellway_return = null
	spillway_return = null
	_enter_memorial(boulevard)
	route.status = "The bellway joins the memorial. The keeper's wedge fits the south pilaster."

func _enter_memorial(boulevard: Boulevard) -> void:
	boulevard.memorial_requested = false
	boulevard_return = boulevard
	var memorial := Memorial.new()
	memorial.fighter = boulevard.fighter
	memorial.has_names = ledger.data.refuge_names
	memorial.has_wedge = ledger.data.spillway_keeper
	if ledger.data.drowned_king:
		memorial.restore_victory()
	route = memorial

func _leave_memorial(retry := false) -> void:
	var memorial := route as Memorial
	route = boulevard_return
	boulevard_return = null
	route.player = Boulevard.OUTLET
	if retry and memorial.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready

func _enter_furnace(memorial: Memorial) -> void:
	memorial.furnace_requested = false
	memorial_return = memorial
	var furnace := Furnace.new()
	furnace.fighter = memorial.fighter
	if ledger.data.tempered_blank:
		furnace.restore_blank()
	route = furnace

func _leave_furnace(retry := false) -> void:
	var furnace := route as Furnace
	route = memorial_return
	memorial_return = null
	route.player = Memorial.GATE
	if retry and furnace.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready

func _enter_patterns(furnace: Furnace) -> void:
	furnace.patterns_requested = false
	furnace_return = furnace
	var patterns := Patterns.new()
	patterns.fighter = furnace.fighter
	patterns.mode = ledger.data.weapon_temper
	patterns.close_unlocked = ledger.data.quench_pattern
	route = patterns

func _leave_patterns() -> void:
	route = furnace_return
	furnace_return = null
	route.player = Furnace.OUTLET
	route.status = "The upper gate stays open. You can refit at either pattern station."

func _try_temper(patterns: Patterns, id: String) -> void:
	var prior := ledger.snapshot()
	if not ledger.fit_temper(id):
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	patterns.fighter.profile = ledger.equipped()
	patterns.confirm_temper(id)
	dirty = false
	note = ""

func _enter_quench(patterns: Patterns) -> void:
	patterns.annex_requested = false
	quench_return = patterns
	var annex := Quench.new()
	annex.fighter = patterns.fighter
	if ledger.data.quench_pattern:
		annex.restore_pattern()
	route = annex

func _leave_quench() -> void:
	route = quench_return
	quench_return = null
	route.player = Patterns.ANNEX
	(route as Patterns).close_unlocked = ledger.data.quench_pattern
	route.status = "Close Quench is ready at the west bench." if ledger.data.quench_pattern else "The annex is optional. The casting chamber is to the east."

func _enter_pouring(patterns: Patterns) -> void:
	patterns.casting_requested = false
	pouring_return = patterns
	var pouring := Pouring.new()
	pouring.fighter = patterns.fighter
	route = pouring

func _leave_pouring(retry := false) -> void:
	var pouring := route as Pouring
	route = pouring_return
	pouring_return = null
	route.player = Patterns.OUTLET
	if retry and pouring.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready

func _enter_casting(patterns: Patterns) -> void:
	patterns.casting_requested = false
	patterns_return = patterns
	var casting := Casting.new()
	casting.fighter = patterns.fighter
	if ledger.data.iron_colossus:
		casting.restore_victory()
	route = casting

func _leave_casting(retry := false) -> void:
	var casting := route as Casting
	route = patterns_return
	patterns_return = null
	route.player = Patterns.OUTLET
	if retry and casting.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready

func _enter_slag(casting: Casting) -> void:
	casting.yard_requested = false
	slag_return = casting
	var slab := Slag.new()
	slab.fighter = casting.fighter
	if ledger.data.slag_award:
		slab.restore_record()
	route = slab

func _leave_slag(retry := false) -> void:
	var yard := route as Slag
	route = slag_return
	slag_return = null
	route.player = Casting.YARD
	if retry and yard.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
	route.status = "Back at the casting floor. The Citadel stair is to the north-east."

func _enter_terrace(casting: Casting) -> void:
	casting.citadel_requested = false
	casting_return = casting
	var terrace := Terrace.new()
	terrace.fighter = casting.fighter
	if ledger.data.ash_eye_unbound:
		terrace.restore_unbound()
	route = terrace

func _leave_terrace(retry := false) -> void:
	var terrace := route as Terrace
	route = casting_return
	casting_return = null
	route.player = Casting.OUTLET
	if retry and terrace.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready

func _enter_wings(terrace: Terrace, service: bool) -> void:
	terrace.wings_door = ""
	terrace_return = terrace
	var wings := Wings.new()
	wings.fighter = terrace.fighter
	wings.service_open = terrace.shortcut_open
	wings.return_service = service
	if service:
		wings.player = Wings.SERVICE
		wings.status = "The unbound Eye left a service entry beside the infirmary."
	wings.restore_salvage(ledger.data.citadel_salvage)
	route = wings

func _leave_wings() -> void:
	var wings := route as Wings
	route = terrace_return
	terrace_return = null
	route.player = Terrace.SERVICE_DOOR if wings.return_service else Terrace.OUTLET

func _enter_triage(wings: Wings) -> void:
	wings.triage_requested = false
	triage_return = wings
	var post := Triage.new()
	post.fighter = wings.fighter
	if ledger.data.triage_rescued:
		post.restore_rescue()
	route = post

func _leave_triage(retry := false) -> void:
	var post := route as Triage
	route = triage_return
	triage_return = null
	route.player = Wings.TRIAGE
	if retry and post.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,terrace_return,casting_return,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
	route.status = "Nera is headed for Ironhold. The salvage lift is still yours to decide." if ledger.data.triage_rescued and ledger.data.citadel_salvage == Wings.NONE else "Back at the salvage wings."

func _capture_wing_choice(wings: Wings, id: String) -> void:
	var prior := ledger.snapshot()
	if not ledger.capture_citadel_salvage(id):
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	wings.restore_salvage(id)
	dirty = false
	note = ""

func _enter_command(wings: Wings) -> void:
	wings.hall_requested = false
	wings_return = wings
	var command := Command.new()
	command.fighter = wings.fighter
	command.load_id = ledger.data.citadel_salvage
	command.medicine_used = ledger.data.field_dressing_used
	if ledger.data.ash_general:
		command.restore_victory()
	elif command.load_id == Wings.SUPPLIES and not command.medicine_used:
		command.status = "Field dressing at the west coffer. It can be used once."
	route = command

func _leave_command() -> void:
	var command := route as Command
	route = wings_return
	wings_return = null
	route.player = Wings.OUTLET
	if command.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,terrace_return,casting_return,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
		route.status = "Back at the command hall door. The salvage choice still stands."

func _apply_dressing(command: Command) -> void:
	var prior := ledger.snapshot()
	if command.fighter.hp <= 0 or command.fighter.hp >= 100 or not ledger.spend_dressing():
		return
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return
	dirty = false
	note = ""
	command.medicine_used = true
	command.fighter.hp = mini(100,command.fighter.hp+40)
	command.status = "Field dressing restores up to 40 health. The coffer is now empty."

func _enter_first_works(command: Command) -> void:
	command.works_requested = false
	command_return = command
	var works := Works.new()
	works.fighter = command.fighter
	if ledger.data.first_works_seam:
		works.restore_seam()
	works.witness_read = ledger.data.first_works_rubbing
	route = works

func _leave_first_works() -> void:
	route = command_return
	command_return = null
	route.player = Command.OUTLET

func _enter_names_archive(works: Works) -> void:
	works.archive_requested = false
	archive_return = works
	var archive := NamesArchive.new()
	archive.fighter = works.fighter
	if ledger.data.unbound_names:
		archive.restore_archive()
	route = archive

func _leave_names_archive() -> void:
	route = archive_return
	archive_return = null
	route.player = Works.ARCHIVE_STAIR
	route.status = "Back at the First Works. The lower workshop is north-east."

func _enter_aqueduct(archive: NamesArchive) -> void:
	archive.aqueduct_requested = false
	aqueduct_return = archive
	var aqueduct := Aqueduct.new()
	aqueduct.fighter = archive.fighter
	aqueduct.mantle_taken = ledger.data.aqueduct_harness
	aqueduct.riveter_cleared = ledger.data.aqueduct_riveter
	route = aqueduct

func _leave_aqueduct() -> void:
	route = aqueduct_return
	aqueduct_return = null
	route.player = NamesArchive.AQUEDUCT_STAIR
	if route.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,archive_return,command_return,wings_return,terrace_return,casting_return,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			if room != null: room.fighter = ready
		route.status = "Back at the archive stair. The south route avoids the surge."

func _enter_workshop_from_aqueduct() -> void:
	var works := archive_return
	archive_return = null
	aqueduct_return = null
	_enter_workshop(works)
	route.status = "The aqueduct joins the lower workshop. First Works is behind you."

func _enter_workshop(works: Works) -> void:
	works.workshop_requested = false
	works_return = works
	var workshop := Workshop.new()
	workshop.fighter = works.fighter
	workshop.has_rubbing = ledger.data.first_works_rubbing
	if ledger.data.workshop_seal:
		workshop.restore_open()
	route = workshop

func _leave_workshop() -> void:
	route = works_return
	works_return = null
	route.player = Works.OUTLET

func _enter_warden(workshop: Workshop) -> void:
	workshop.warden_requested = false
	workshop_return = workshop
	var sanctum := Warden.new()
	sanctum.fighter = workshop.fighter
	if ledger.data.ancient_warden:
		sanctum.restore_victory()
	route = sanctum

func _leave_warden() -> void:
	var sanctum := route as Warden
	route = workshop_return
	workshop_return = null
	route.player = Workshop.OUTLET
	if sanctum.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,works_return,command_return,wings_return,terrace_return,casting_return,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
		route.status = "Back at the Warden door. Your recording can be made again."

func _enter_binding_vault(sanctum: Warden) -> void:
	sanctum.vault_requested = false
	warden_return = sanctum
	var vault := Vault.new()
	vault.fighter = sanctum.fighter
	vault.restore_cuts(ledger.data.north_binding_cut,ledger.data.south_binding_cut)
	vault.slate_saved = ledger.data.royal_confession
	vault.register_saved = ledger.data.vault_crew_register
	vault.service_open = vault.register_saved
	route = vault

func _leave_binding_vault() -> void:
	route = warden_return
	warden_return = null
	route.player = Warden.OUTLET

func _enter_throne(vault: Vault) -> void:
	vault.throne_requested = false
	vault_return = vault
	var throne := Throne.new()
	throne.fighter = vault.fighter
	throne.confession_known = ledger.data.royal_confession
	throne.names_known = ledger.data.unbound_names
	throne.crew_brake_known = ledger.data.vault_crew_register
	if ledger.data.hollow_king:
		throne.restore_victory()
	route = throne

func _leave_throne() -> void:
	var throne := route as Throne
	route = vault_return
	vault_return = null
	route.player = Vault.OUTLET
	if throne.fighter.hp <= 0:
		var ready := _make_fighter()
		for room: Route in [route,warden_return,workshop_return,works_return,command_return,wings_return,terrace_return,casting_return,patterns_return,furnace_return,memorial_return,boulevard_return,sluice_return,hall_return,granary_return,bastion_return,den_return,canal_return,cable_return,mine_return,court_return,landing_return,gallery_return]:
			room.fighter = ready
		route.status = "Back outside the throne hall. The vault bindings remain cut."

func _open_homecoming() -> void:
	var home := Home.new()
	home.fighter = _make_fighter()
	home.rescued_by_isolator = ledger.data.crew_isolated
	home.named_refuge = ledger.data.refuge_names
	home.recorded_refuge = ledger.data.evacuation_register
	home.royal_record = ledger.data.royal_confession
	home.vault_crew_register = ledger.data.vault_crew_register
	home.salvage = ledger.data.citadel_salvage
	home.common_oven = ledger.data.common_oven
	home.keeper_workbench = ledger.data.keeper_workbench
	home.triage_rescued = ledger.data.triage_rescued
	home.unbound_names = ledger.data.unbound_names
	home.quarry_register = ledger.data.quarry_register
	home.finished = ledger.data.homecoming_seen
	home.shift_mastered = ledger.data.second_shift
	home.freight_mastered = ledger.data.counterweight
	# Ending the expedition releases every travel back-reference.
	_enter_barracks(false)
	at_forge = false
	route = home

func enter_homecoming() -> bool:
	if not at_forge or not ledger.data.hollow_king:
		return false
	_open_homecoming()
	return true

func _leave_homecoming() -> void:
	save_pending()
	_enter_barracks(false)
	at_forge = true

func _open_second_shift(replay := false) -> void:
	var shift := Shift.new()
	shift.fighter = _make_fighter()
	shift.recorded = ledger.data.second_shift
	_sync_shift_board(shift)
	if replay:
		shift.player = Shift.START_PRESS
		shift.interact()
	route = shift

func _sync_shift_board(shift: Shift) -> void:
	shift.table.clear()
	var chosen := Ledger.ShiftRecords.key_for(ledger.data.equipped,ledger.data.weapon_temper)
	var id: String = ledger.data.hero
	for weapon: String in Ledger.allowed_weapons(id,ledger.data.forged):
		var profile: Ledger.Profile = Ledger.SIDES[id] if weapon == Ledger.SIDE_IDS[id] else Ledger.STOCKS[id]
		for temper: String in Ledger.Temper.IDS:
			if (temper != Ledger.Temper.NONE and not ledger.data.tempered_blank) or (temper == Ledger.Temper.CLOSE and not ledger.data.quench_pattern):
				continue
			var key := Ledger.ShiftRecords.key_for(weapon,temper)
			var entry: Dictionary = ledger.data.shift_records.get(key,{})
			shift.table.append({"weapon":profile.label,"temper":Ledger.Temper.label(temper),"best":int(entry.get("best",0)),"clean":int(entry.get("clean",0)),"current":key == chosen})

func _return_from_second_shift() -> void:
	save_pending()
	_open_homecoming()
	route.player = Home.SHIFT
	route.status = "Both rounds on the board. The bench is yours." if ledger.data.second_shift else "The practice press is ready when you are."

func _open_counterweight(replay := false) -> void:
	var room := Freight.new()
	room.fighter = _make_fighter()
	room.recorded = ledger.data.counterweight
	if replay:
		room.player = Freight.TAPPET
		room.interact()
	route = room

func _leave_counterweight() -> void:
	save_pending()
	_open_homecoming()
	route.player = Home.FREIGHT
	route.status = "The tram is back on the line." if ledger.data.counterweight else "The rail trial can be tried again."

func journey_segment() -> int:
	if ledger.data.homecoming_seen or drill or route is Shift or route is Freight or route.fighter.hp <= 0:
		return -1
	if at_forge:
		# The hub belongs to the next unfinished chapter while preparing.
		for i in range(8):
			if not ledger.data[["gatekeeper","devourer","hollow_knight","drowned_king","iron_colossus","ash_general","ancient_warden","hollow_king"][i]]:
				return i
		return 8
	if route is Home: return 8
	if route is Vault or route is Throne: return 7
	if route is Works or route is Workshop or route is NamesArchive or route is Aqueduct or route is Warden: return 6
	if route is Terrace or route is Wings or route is Triage or route is Command: return 5
	if route is Furnace or route is Patterns or route is Quench or route is Slag or route is Casting or route is Pouring: return 4
	if route is Sluice or route is Boulevard or route is Spillway or route is Bellway or route is Memorial: return 3
	if route is Bastion or route is Cistern or route is Granary or route is Hall or route is Loft or route is Quarry: return 2
	if route is Mine or route is Survey or route is Cable or route is Canal or route is Den: return 1
	return 0

func field_tick(heading: Vector2, action: String, guard: bool) -> void:
	if at_forge:
		return
	route.step(heading,action,guard)
	if route is Freight:
		var room := route as Freight
		if room.cleared:
			if ledger.capture_counterweight():
				dirty = true
			room.recorded = save_pending()
		if room.returned:
			_leave_counterweight()
		elif room.restart:
			_open_counterweight(true)
		return
	if route is Shift:
		var shift := route as Shift
		if shift.mastered:
			if not shift.attempt_logged:
				shift.attempt_logged = true
				if ledger.capture_second_shift():
					dirty = true
				shift.new_best = ledger.record_shift(shift.trial_ticks,shift.fighter.hp == 100)
				if shift.new_best:
					dirty = true
					shift.status = "Personal best: %s. The board shows clear and no-hit times." % Shift.Records.label(shift.trial_ticks)
				_sync_shift_board(shift)
			shift.recorded = save_pending()
		if shift.returned:
			_return_from_second_shift()
		elif shift.replay_requested:
			_open_second_shift(true)
		return
	if route is Home:
		var home := route as Home
		if home.finished and ledger.capture_homecoming():
			dirty = true
		if dirty:
			save_pending()
		if home.shift_requested and ledger.data.homecoming_seen and not dirty:
			_open_second_shift()
		elif home.freight_requested and ledger.data.second_shift and not dirty:
			_open_counterweight()
		elif route.returned:
			_leave_homecoming()
		return
	if route is Throne:
		var throne := route as Throne
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_hollow_king():
			dirty = true
			save_pending()
		if throne.home_requested and ledger.data.hollow_king:
			_open_homecoming()
			return
		if route.returned:
			_leave_throne()
		return
	if route is Vault:
		var vault := route as Vault
		if ledger.capture_binding_cuts(vault.north_severed,vault.south_severed):
			dirty = true
		if vault.register_saved and ledger.capture_vault_crew_register():
			dirty = true
		if vault.slate_saved and ledger.capture_royal_confession():
			dirty = true
		if dirty:
			save_pending()
		if vault.throne_requested and ledger.data.north_binding_cut and ledger.data.south_binding_cut:
			_enter_throne(vault)
			return
		if route.returned:
			_leave_binding_vault()
		return
	if route is Warden:
		var sanctum := route as Warden
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_ancient_warden():
			dirty = true
			save_pending()
		if sanctum.vault_requested and ledger.data.ancient_warden:
			_enter_binding_vault(sanctum)
			return
		if route.returned:
			_leave_warden()
		return
	if route is Workshop:
		var shop := route as Workshop
		if route.shortcut_open and ledger.capture_workshop_seal():
			dirty = true
		if dirty:
			save_pending()
		if shop.warden_requested and ledger.data.workshop_seal:
			_enter_warden(shop)
			return
		if route.returned:
			_leave_workshop()
		return
	if route is Aqueduct:
		if route.riveter_cleared and ledger.clear_aqueduct_riveter():
			dirty = true
		if dirty:
			save_pending()
		if route.mantle_requested:
			var aqueduct := route as Aqueduct
			aqueduct.mantle_requested = false
			var prior := ledger.snapshot()
			if ledger.recover_aqueduct_harness():
				if store.save_checkpoint(ledger.snapshot()):
					aqueduct.mantle_taken = true
					aqueduct.status = "Counterflow Harness recovered. Equip it here while the bridge is grounded."
					note = ""
					dirty = false
				else:
					ledger.restore(prior)
					note = store.issue
		if route.workshop_requested and ledger.data.unbound_names:
			_enter_workshop_from_aqueduct()
			return
		if route.returned:
			_leave_aqueduct()
		return
	if route is NamesArchive:
		if route.claimed and ledger.read_unbound_names():
			dirty = true
			save_pending()
		if route.aqueduct_requested and ledger.data.unbound_names:
			_enter_aqueduct(route as NamesArchive)
			return
		if route.returned:
			_leave_names_archive()
		return
	if route is Works:
		var works := route as Works
		if works.archive_requested and ledger.data.first_works_seam:
			_enter_names_archive(works)
			return
		if works.shortcut_open and ledger.capture_first_works_seam():
			dirty = true
		if works.witness_read and ledger.capture_first_works_rubbing():
			dirty = true
		if dirty:
			save_pending()
		if works.workshop_requested and ledger.data.first_works_seam:
			_enter_workshop(works)
			return
		if route.returned:
			_leave_first_works()
		return
	if route is Command:
		var command := route as Command
		if command.medicine_requested:
			command.medicine_requested = false
			_apply_dressing(command)
		if command.foe_state == Route.Sentry.DEAD and ledger.capture_ash_general():
			dirty = true
			save_pending()
		if command.works_requested and ledger.data.ash_general:
			_enter_first_works(command)
			return
		if command.returned:
			_leave_command()
		return
	if route is Triage:
		if route.claimed and ledger.rescue_triage_medic():
			dirty = true
			save_pending()
		if route.returned:
			_leave_triage()
		return
	if route is Wings:
		var wings := route as Wings
		if wings.triage_requested:
			_enter_triage(wings)
			return
		if wings.pending != Wings.NONE:
			var id := wings.pending
			wings.pending = Wings.NONE
			_capture_wing_choice(wings,id)
		if wings.hall_requested and ledger.data.citadel_salvage != Wings.NONE:
			_enter_command(wings)
			return
		if route.returned:
			_leave_wings()
		return
	if route is Terrace:
		if route.shortcut_open and ledger.capture_ash_eye():
			dirty = true
			save_pending()
		var terrace := route as Terrace
		if terrace.wings_door != "" and ledger.data.iron_colossus:
			_enter_wings(terrace,terrace.wings_door == "service")
			return
		if route.returned:
			_leave_terrace()
		return
	if route is Slag:
		if route.claimed and ledger.recover_slag_award():
			dirty = true
			save_pending()
		if route.returned:
			_leave_slag()
		return
	if route is Casting:
		if (route as Casting).yard_requested:
			_enter_slag(route as Casting)
			return
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_colossus():
			dirty = true
			save_pending()
		if (route as Casting).citadel_requested and ledger.data.iron_colossus:
			_enter_terrace(route as Casting)
			return
		if route.returned:
			_leave_casting()
		return
	if route is Quench:
		if route.claimed and ledger.capture_quench_pattern():
			dirty = true
			save_pending()
		if route.returned:
			_leave_quench()
		return
	if route is Pouring:
		var pouring := route as Pouring
		if pouring.brake_set and ledger.capture_pouring_brake():
			dirty = true
			save_pending()
		if pouring.casting_requested and ledger.data.pouring_brake:
			var from := pouring_return
			pouring_return = null
			_enter_casting(from)
			return
		if route.returned:
			_leave_pouring()
		return
	if route is Patterns:
		var patterns := route as Patterns
		if patterns.annex_requested:
			_enter_quench(patterns)
			return
		if patterns.pending_temper != "":
			var id := patterns.pending_temper
			patterns.pending_temper = ""
			_try_temper(patterns,id)
		if patterns.casting_requested and ledger.data.tempered_blank:
			if ledger.data.pouring_brake or ledger.data.iron_colossus:
				_enter_casting(patterns)
			else:
				_enter_pouring(patterns)
			return
		if route.returned:
			_leave_patterns()
		return
	if route is Furnace:
		if route.claimed and ledger.capture_tempered_blank():
			dirty = true
			save_pending()
		if (route as Furnace).patterns_requested and ledger.data.tempered_blank:
			_enter_patterns(route as Furnace)
			return
		if route.returned:
			_leave_furnace()
		return
	if route is Memorial:
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_drowned_king():
			dirty = true
			save_pending()
		if (route as Memorial).furnace_requested and ledger.data.drowned_king:
			_enter_furnace(route as Memorial)
			return
		if route.returned:
			_leave_memorial()
		return
	if route is Bellway:
		var bellway := route as Bellway
		if bellway.memorial_requested and ledger.data.spillway_keeper:
			_enter_memorial_from_bellway()
			return
		if bellway.returned:
			_leave_bellway()
		return
	if route is Spillway:
		if route.claimed and ledger.rescue_spillway_keeper():
			dirty = true
			save_pending()
		if route.bellway_requested and ledger.data.spillway_keeper:
			_enter_bellway(route as Spillway)
			return
		if route.returned:
			_leave_spillway()
		return
	if route is Boulevard:
		var boulevard := route as Boulevard
		if ledger.capture_boulevard(boulevard.shortcut_open,boulevard.refuge_read):
			dirty = true
			save_pending()
		if boulevard.spillway_requested:
			_enter_spillway(boulevard)
			return
		if boulevard.memorial_requested and ledger.data.hollow_knight:
			_enter_memorial(boulevard)
			return
		if route.returned:
			_leave_boulevard()
		return
	if route is Sluice:
		var sluice := route as Sluice
		if ledger.capture_sluice(sluice.mode,sluice.register_read):
			dirty = true
			save_pending()
		if sluice.boulevard_requested and ledger.data.hollow_knight:
			_enter_boulevard(sluice)
			return
		if route.returned:
			_leave_sluice()
		return
	if route is Hall:
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_hollow_knight():
			dirty = true
			save_pending()
		if (route as Hall).sluice_requested and ledger.data.hollow_knight:
			_enter_sluice(route as Hall)
			return
		if route.returned:
			_leave_hall()
		return
	if route is Quarry:
		var quarry := route as Quarry
		if quarry.pinned and ledger.pin_quarry_anchor():
			dirty = true
		if quarry.claimed and ledger.read_quarry_register():
			dirty = true
		if dirty:
			save_pending()
		if quarry.hall_requested and ledger.data.quarry_register:
			_quarry_to_hall()
		elif route.returned:
			_leave_quarry()
		return
	if route is Loft:
		if route.claimed and ledger.recover_exit_order():
			dirty = true
		if dirty:
			save_pending()
		if (route as Loft).refuge_requested and ledger.data.blackstone_exit_order:
			_enter_quarry(route as Loft)
		elif route.returned:
			_leave_watch_loft()
		return
	if route is Granary:
		var granary := route as Granary
		if ledger.capture_granary(route.shortcut_open,granary.inspected):
			dirty = true
		if granary.ration_book and ledger.recover_ration_book():
			dirty = true
		if dirty:
			save_pending()
		if granary.loft_requested and ledger.data.granary_scale:
			_enter_watch_loft(granary)
			return
		if granary.hall_requested and ledger.data.granary_scale:
			_enter_hall(granary)
			return
		if route.returned:
			_leave_granary()
		return
	if route is Cistern:
		var cistern := route as Cistern
		if cistern.shortcut_open and ledger.open_cistern():
			dirty = true
			save_pending()
		if cistern.rear_exit:
			_leave_cistern(true)
		elif cistern.returned:
			_leave_cistern(false)
		return
	if route is Bastion:
		if ledger.capture_blackstone(route.foe_state == Route.Sentry.DEAD,route.claimed):
			dirty = true
			save_pending()
		var bastion := route as Bastion
		if not bastion.cistern_requested.is_empty():
			_enter_cistern(bastion)
			return
		if bastion.granary_requested and ledger.data.blackstone_record:
			_enter_granary(bastion)
			return
		if route.returned:
			_leave_bastion()
		return
	if route is Den:
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_devourer():
			dirty = true
			save_pending()
		var den := route as Den
		if den.bastion_requested and ledger.data.devourer:
			_enter_bastion(den)
			return
		if route.returned:
			_leave_den()
		return
	if route is Canal:
		if route.shortcut_open and ledger.capture_canal_bridge():
			dirty = true
			save_pending()
		var canal := route as Canal
		if canal.locker_requested:
			canal.locker_requested = false
			_take_freehaul(canal)
		if canal.den_requested and ledger.data.crew_rescued:
			_enter_den(canal)
			return
		if route.returned:
			_leave_canal()
		return
	if route is Cable:
		var cable := route as Cable
		if route.claimed and ledger.capture_rescue(cable.isolated):
			dirty = true
			save_pending()
		if cable.canal_requested and ledger.data.crew_rescued:
			_enter_canal(cable)
			return
		if route.returned:
			_leave_cable()
		return
	if route is Survey:
		if route.claimed and ledger.claim_survey_plate(route.mode):
			dirty = true
		if dirty:
			save_pending()
		if route.returned:
			_leave_survey()
		return
	if route is Mine:
		if ledger.capture_pump(route.shortcut_open,route.claimed):
			dirty = true
			save_pending()
		var mine := route as Mine
		if mine.survey_requested and ledger.data.pump_bled:
			_enter_survey(mine)
			return
		if mine.cable_requested and ledger.data.pump_bled:
			_enter_cable(mine)
			return
		if route.returned:
			_leave_mine()
		return
	if route is Court:
		if route.foe_state == Route.Sentry.DEAD and ledger.capture_gatekeeper():
			dirty = true
			save_pending()
		var court := route as Court
		if court.rack_requested:
			court.rack_requested = false
			_take_court_armour(court)
		if court.mine_requested and ledger.data.gatekeeper:
			_enter_mine(court)
			return
		if route.returned:
			_leave_court()
		return
	if route is Bell:
		if route.claimed and ledger.claim_bell_clapper():
			dirty = true
		if dirty:
			save_pending()
		if route.returned:
			_leave_bell()
		return
	if route is Brake:
		if route.claimed and ledger.take_brake_order():
			dirty = true
		if dirty:
			save_pending()
		if route.returned:
			_leave_brake()
		return
	if in_landing:
		if route.claimed and ledger.capture_shift_log():
			dirty = true
			save_pending()
		var landing := route as Landing
		if landing.brake_requested and ledger.data.shift_log:
			_enter_brake(landing)
			return
		if landing.court_requested and ledger.data.signal:
			_enter_court(landing)
			return
		if route.returned:
			_leave_landing()
		return
	if in_gallery:
		var gallery := route as Gallery
		if gallery.rail_lit and ledger.capture_signal():
			dirty = true
			save_pending()
		if gallery.bell_requested and ledger.data.signal:
			_enter_bell(gallery)
			return
		if gallery.landing_requested and ledger.data.signal:
			_enter_landing(gallery)
			return
		if route.returned:
			save_pending()
			at_forge = true
			if not dirty:
				if ledger.data.tempered_blank:
					note = "The smith: That blank will take a new temper. Look for the old patterns."
				elif ledger.data.refuge_names:
					note = "The smith: Bring me the names. We can cut deeper than their decree."
				elif ledger.data.evacuation_register:
					note = "The smith: Forty-one at a closed door. We can put their names back on it."
				elif ledger.data.granary_marks:
					note = "The smith: Undelivered, but marked as paid. Bring those marks to the inner watch."
				elif ledger.data.blackstone_record:
					note = "The smith: All that bread. So the Crown left people hungry to feed the forge."
				elif ledger.data.crew_rescued:
					note = "The smith: Mara can use the saved hauler to lower the west bridge." if ledger.data.crew_isolated else "The smith: Mara salvaged a chain. Ask at the canal sounding rail."
				elif ledger.data.blacksteel:
					note = "The smith: Blacksteel. I can fit it for guard work or give your roll more room." if ledger.blacksteel_stock() == 1 else "The smith can refit your blacksteel without spending more."
				elif ledger.data.shift_log:
					note = "The smith: Sealed at third bell? Then this wasn't an accident."
				else:
					note = "Signal relay lit. The lower passage is open." if ledger.data.signal else "Back from the Signal Gallery."
			_offer_ironhold_rewards()
		return
	if not drill and ledger.capture_route(route.shortcut_open,route.foe_state == Route.Sentry.DEAD,route.claimed,route.returned):
		dirty = true
		save_pending()
	if route.returned:
		at_forge = true
		if not dirty:
			note = "Courier recovered. The smith can put the iron to work." if not drill else "Training ended. No additional loot."

func save_pending() -> bool:
	if not dirty:
		return true
	if not store.save_checkpoint(ledger.snapshot()):
		note = store.issue
		return false
	dirty = false
	note = ""
	return true

func reset_or_drill() -> void:
	if at_forge:
		at_forge = false
		if not dirty:
			note = ""
		_enter_barracks(true)
	elif route is Freight:
		_leave_counterweight()
	elif route is Shift:
		_return_from_second_shift()
	elif route is Home:
		_leave_homecoming()
	elif route is Throne:
		save_pending()
		_leave_throne()
	elif route is Vault:
		save_pending()
		_leave_binding_vault()
	elif route is Warden:
		save_pending()
		_leave_warden()
	elif route is Workshop:
		save_pending()
		_leave_workshop()
	elif route is Aqueduct:
		save_pending()
		_leave_aqueduct()
	elif route is NamesArchive:
		save_pending()
		_leave_names_archive()
	elif route is Works:
		save_pending()
		_leave_first_works()
	elif route is Command:
		save_pending()
		_leave_command()
	elif route is Triage:
		save_pending()
		_leave_triage(true)
	elif route is Wings:
		save_pending()
		_leave_wings()
	elif route is Terrace:
		save_pending()
		_leave_terrace(true)
	elif route is Slag:
		save_pending()
		_leave_slag(true)
	elif route is Casting:
		save_pending()
		_leave_casting(true)
	elif route is Quench:
		save_pending()
		_leave_quench()
	elif route is Pouring:
		save_pending()
		_leave_pouring(true)
	elif route is Patterns:
		save_pending()
		_leave_patterns()
	elif route is Furnace:
		save_pending()
		_leave_furnace(true)
	elif route is Memorial:
		save_pending()
		_leave_memorial(true)
	elif route is Bellway:
		save_pending()
		_leave_bellway()
	elif route is Spillway:
		save_pending()
		_leave_spillway()
	elif route is Boulevard:
		save_pending()
		_leave_boulevard()
	elif route is Sluice:
		save_pending()
		_leave_sluice()
	elif route is Hall:
		save_pending()
		_leave_hall(true)
	elif route is Quarry:
		save_pending()
		_leave_quarry()
	elif route is Loft:
		save_pending()
		_leave_watch_loft()
	elif route is Granary:
		save_pending()
		_leave_granary()
	elif route is Cistern:
		save_pending()
		_leave_cistern(false)
	elif route is Bastion:
		save_pending()
		_leave_bastion(true)
	elif route is Den:
		save_pending()
		_leave_den(true)
	elif route is Canal:
		save_pending()
		_leave_canal()
	elif route is Cable:
		save_pending()
		_leave_cable(true)
	elif route is Survey:
		save_pending()
		_leave_survey()
	elif route is Mine:
		save_pending()
		_leave_mine(true)
	elif route is Court:
		save_pending()
		_leave_court(true)
	elif route is Bell:
		save_pending()
		_leave_bell()
	elif route is Brake:
		save_pending()
		_leave_brake()
	elif in_landing:
		save_pending()
		_leave_landing()
	elif in_gallery:
		save_pending()
		at_forge = true
		if not dirty:
			note = "Back from the Signal Gallery."
		_offer_ironhold_rewards()
	elif drill:
		at_forge = true
		note = "Back from the drill."
	else:
		save_pending()
		_enter_barracks(false)

func use_forge() -> bool:
	if not at_forge or ledger.data.forged or ledger.iron() != 1:
		return false
	var prior := ledger.snapshot()
	if not ledger.forge_sidegrade():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = Ledger.SIDES[ledger.data.hero].label + " forged. Press E / B again to equip."
	return true

func equip(id: String) -> bool:
	if not at_forge:
		return false
	var prior := ledger.snapshot()
	if not ledger.equip(id):
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ledger.equipped().label + " equipped."
	return true


func fit_blacksteel(id: String) -> bool:
	if not at_forge:
		return false
	var prior := ledger.snapshot()
	if not ledger.fit_blacksteel(id):
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = Fittings.label(id) + " fitted. Refit at the forge any time."
	return true


func _take_court_armour(court: Court) -> bool:
	var prior := ledger.snapshot()
	if not ledger.take_gatewatch_armour():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ""
	court.rack_empty = true
	court.status = "Gatewatch Hauberk recovered. Open your field pack with I / R3."
	return true

func armour_changes_safe() -> bool:
	return at_forge or (route.fighter.hp > 0 and ((route is Court and route.foe_state == Route.Sentry.DEAD) or (route is Canal and (route as Canal).travel != Canal.Travel.RIDING) or (route is Aqueduct and (route as Aqueduct).discharged and route.foe_state == Route.Sentry.DEAD)))

func equip_body_armour(id: String) -> bool:
	if not armour_changes_safe():
		return false
	var prior := ledger.snapshot()
	if not ledger.equip_armour(id):
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ""
	route.fighter.body_armour = id
	return true


func _take_freehaul(canal: Canal) -> bool:
	var prior := ledger.snapshot()
	if not ledger.take_freehaul():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ""
	canal.locker_empty = true
	canal.status = "Mara left you a Freehaul Jack. Lighter on the roll, weaker behind a shield."
	return true


func learn_discipline(id: int) -> bool:
	if not at_forge:
		return false
	var prior := ledger.snapshot()
	if not ledger.learn(id):
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ""
	route.fighter.discipline_mask = ledger.data.discipline_mask
	return true

func reset_training() -> bool:
	if not at_forge:
		return false
	var prior := ledger.snapshot()
	if not ledger.reset_training():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ""
	route.fighter.discipline_mask = 0
	return true
