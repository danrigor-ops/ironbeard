extends RefCounted
## The material balance is derived from two permanent facts, never credited a second time.
const Journey = preload("res://progression/journey_clock.gd")
const ShiftRecords = preload("res://progression/shift_records.gd")
const Clinic = preload("res://progression/clinic_kit.gd")
const Temper = preload("res://combat/weapon_temper.gd")
const Fittings = preload("res://combat/shield_fitting.gd")
const Profile = preload("res://combat/weapon_profile.gd")
const STOCK = preload("res://combat/vanguard.tres")
const SIDEGRADE = preload("res://combat/gatewright.tres")
const Gear = preload("res://progression/field_gear.gd")
const Discipline = preload("res://progression/discipline.gd")
const Kit = preload("res://combat/hero_kit.gd")
const STOCKS := {Kit.BORIN:STOCK,Kit.DURGAN:preload("res://combat/berserker.tres"),Kit.THRAIN:preload("res://combat/guardian.tres")}
const STARTER_IDS := {Kit.BORIN:"vanguard",Kit.DURGAN:"berserker",Kit.THRAIN:"guardian"}
const SIDE_IDS := {Kit.BORIN:"gatewright",Kit.DURGAN:"crowfoot",Kit.THRAIN:"kilnward"}
const SIDES := {Kit.BORIN:SIDEGRADE,Kit.DURGAN:preload("res://combat/crowfoot.tres"),Kit.THRAIN:preload("res://combat/kilnward.tres")}
const VERSION := 60
const FLAGS := ["shortcut","sentinel","cache","returned","forged","signal","shift_log","gatekeeper","pump_bled","blacksteel","crew_rescued","crew_isolated","canal_bridge","devourer","blackstone_watch","blackstone_record","granary_scale","granary_marks","hollow_knight","evacuation_register","boulevard_bridge","refuge_names","drowned_king","tempered_blank","iron_colossus","ash_eye_unbound","ash_general","field_dressing_used","first_works_seam","first_works_rubbing","workshop_seal","ancient_warden","north_binding_cut","south_binding_cut","royal_confession","hollow_king","homecoming_seen","gatewatch_loot","freehaul_loot","brake_record","brake_mantle","bell_clapper","bell_restored","bell_dressing_used","survey_lift","cistern_open","ration_book","common_oven","spillway_keeper","keeper_workbench","quench_pattern","slag_award","triage_rescued","unbound_names","second_shift","counterweight","journey_partial","blackstone_exit_order","quarry_anchor","quarry_register","pouring_brake","vault_crew_register","aqueduct_harness","aqueduct_riveter"]
const DEFAULTS := {"version":VERSION,"shortcut":false,"sentinel":false,"cache":false,"returned":false,"forged":false,"signal":false,"shift_log":false,"gatekeeper":false,"pump_bled":false,"blacksteel":false,"equipped":"vanguard","fitting":Fittings.NONE,"crew_rescued":false,"crew_isolated":false,"canal_bridge":false,"devourer":false,"blackstone_watch":false,"blackstone_record":false,"granary_scale":false,"granary_marks":false,"hollow_knight":false,"sluice_mode":"pressure","evacuation_register":false,"boulevard_bridge":false,"refuge_names":false,"drowned_king":false,"tempered_blank":false,"weapon_temper":Temper.NONE,"iron_colossus":false,"ash_eye_unbound":false,"citadel_salvage":"none","ash_general":false,"field_dressing_used":false,"first_works_seam":false,"first_works_rubbing":false,"workshop_seal":false,"ancient_warden":false,"north_binding_cut":false,"south_binding_cut":false,"royal_confession":false,"hollow_king":false,"homecoming_seen":false,"gatewatch_loot":false,"body_armour":Gear.NONE,"freehaul_loot":false,"discipline_mask":0,"hero":Kit.BORIN,"brake_record":false,"brake_mantle":false,"bell_clapper":false,"bell_restored":false,"bell_dressing_used":false,"survey_mode":"none","survey_lift":false,"cistern_open":false,"ration_book":false,"common_oven":false,"spillway_keeper":false,"keeper_workbench":false,"quench_pattern":false,"slag_award":false,"triage_rescued":false,"clinic_kit":Clinic.NONE,"clinic_spent_at":-1,"unbound_names":false,"second_shift":false,"shift_records":{},"counterweight":false,"journey_partial":false,"journey_ms":[0,0,0,0,0,0,0,0,0],"blackstone_exit_order":false,"quarry_anchor":false,"quarry_register":false,"pouring_brake":false,"vault_crew_register":false,"aqueduct_harness":false,"aqueduct_riveter":false}

# Added fields in each transition from the original schema. Each old payload has
# exactly the keys available in its own version; later flags must never be accepted early.
const ADDITIONS := {2:["signal"],3:["shift_log"],4:["gatekeeper"],5:["pump_bled","blacksteel"],6:["fitting"],7:["crew_rescued","crew_isolated"],8:["canal_bridge"],9:["devourer"],10:["blackstone_watch","blackstone_record"],11:["granary_scale","granary_marks"],12:["hollow_knight"],13:["sluice_mode","evacuation_register"],14:["boulevard_bridge","refuge_names"],15:["drowned_king"],16:["tempered_blank"],17:["weapon_temper"],18:["iron_colossus"],19:["ash_eye_unbound"],20:["citadel_salvage"],21:["ash_general","field_dressing_used"],22:["first_works_seam","first_works_rubbing"],23:["workshop_seal"],24:["ancient_warden"],25:["north_binding_cut","south_binding_cut","royal_confession"],26:["hollow_king"],27:["homecoming_seen"],28:["gatewatch_loot","body_armour"],29:["freehaul_loot"],30:["discipline_mask"],31:["hero"],32:[],33:["brake_record","brake_mantle"],34:["bell_clapper","bell_restored","bell_dressing_used"],35:["survey_mode","survey_lift"],36:["cistern_open"],37:["ration_book","common_oven"],38:["spillway_keeper"],39:["keeper_workbench"],40:["quench_pattern"],41:["slag_award"],42:["triage_rescued"],43:["clinic_kit","clinic_spent_at"],44:["unbound_names"],45:["second_shift"],46:["shift_records"],47:["counterweight"],48:["journey_partial","journey_ms"],49:["blackstone_exit_order"],50:["quarry_anchor","quarry_register"],51:[],52:["pouring_brake"],53:[],54:[],55:[],56:[],57:["vault_crew_register"],58:["aqueduct_harness"],59:["aqueduct_riveter"],60:[]}

var data := DEFAULTS.duplicate(true)

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != DEFAULTS.size():
		return false
	var version: Variant = value.get("version")
	if typeof(version) not in [TYPE_INT, TYPE_FLOAT] or version != VERSION:
		return false
	for key in FLAGS:
		if typeof(value.get(key)) != TYPE_BOOL:
			return false
	if typeof(value.get("hero")) != TYPE_STRING or value.hero not in Kit.IDS:
		return false
	if typeof(value.get("equipped")) != TYPE_STRING or value.equipped not in allowed_weapons(value.hero,value.forged):
		return false
	if typeof(value.get("fitting")) != TYPE_STRING or (value.fitting != Fittings.NONE and (not value.blacksteel or value.fitting not in Fittings.IDS)):
		return false
	if typeof(value.get("sluice_mode")) != TYPE_STRING or value.sluice_mode not in ["pressure","drained"]:
		return false
	if (value.sluice_mode == "drained" or value.evacuation_register or value.boulevard_bridge or value.refuge_names or value.drowned_king) and not value.hollow_knight:
		return false
	if typeof(value.get("weapon_temper")) != TYPE_STRING or value.weapon_temper not in Temper.IDS:
		return false
	if value.weapon_temper != Temper.NONE and not value.tempered_blank:
		return false
	if ((value.quench_pattern or value.pouring_brake) and not value.tempered_blank) or (value.tempered_blank and not value.drowned_king) or (value.weapon_temper == Temper.CLOSE and not value.quench_pattern):
		return false
	if typeof(value.get("citadel_salvage")) != TYPE_STRING or value.citadel_salvage not in ["none","records","supplies"]:
		return false
	if (value.ash_eye_unbound or value.citadel_salvage != "none") and not value.iron_colossus:
		return false
	if (value.ash_general and value.citadel_salvage == "none") or (value.field_dressing_used and value.citadel_salvage != "supplies"):
		return false
	if (value.first_works_seam and not value.ash_general) or ((value.first_works_rubbing or value.workshop_seal) and not value.first_works_seam):
		return false
	if (value.ancient_warden and not value.workshop_seal) or (value.unbound_names and not value.first_works_seam):
		return false
	if (value.aqueduct_harness or value.aqueduct_riveter) and not value.unbound_names:
		return false
	if (value.north_binding_cut or value.south_binding_cut) and not value.ancient_warden:
		return false
	if (value.royal_confession or value.hollow_king or value.vault_crew_register) and not (value.north_binding_cut and value.south_binding_cut):
		return false
	if (value.blackstone_exit_order and not value.granary_scale) or (value.quarry_anchor and not value.blackstone_exit_order) or (value.quarry_register and not value.quarry_anchor):
		return false
	if (value.gatewatch_loot and not value.gatekeeper) or (value.freehaul_loot and not value.canal_bridge):
		return false
	var mask: Variant = value.get("discipline_mask")
	if typeof(mask) not in [TYPE_INT,TYPE_FLOAT] or mask < 0 or mask > Discipline.ALL or mask != floor(mask):
		return false
	for id: int in Discipline.IDS:
		if int(mask) & id and not Discipline.unlocked(id,str(value.get("hero","")),int(mask)):
			return false
	if Discipline.invested(int(mask)) > Discipline.level_for(Discipline.experience(value))-1:
		return false
	if typeof(value.get("body_armour")) != TYPE_STRING:
		return false
	if value.body_armour != Gear.NONE and (not Gear.BODY.has(value.body_armour) or not value[Gear.BODY[value.body_armour].owned_flag]):
		return false
	if (value.brake_record and not value.shift_log) or (value.brake_mantle and not value.brake_record):
		return false
	if (value.bell_clapper and not value.signal) or (value.bell_restored and not value.bell_clapper) or (value.bell_dressing_used and not value.bell_restored):
		return false
	if typeof(value.get("survey_mode")) != TYPE_STRING or value.survey_mode not in ["none","braced","direct"] or (value.survey_mode != "none" and not value.pump_bled) or (value.survey_lift and value.survey_mode == "none"):
		return false
	if (value.ration_book and not (value.cistern_open and value.granary_marks)) or (value.common_oven and not value.ration_book):
		return false
	if (value.spillway_keeper and not value.hollow_knight) or (value.keeper_workbench and not value.spillway_keeper):
		return false
	if value.cistern_open and not value.devourer:
		return false
	if (value.homecoming_seen and not value.hollow_king) or (value.second_shift and not value.homecoming_seen) or (value.counterweight and not value.second_shift):
		return false
	if not Journey.valid(value.get("journey_ms")):
		return false
	if not ShiftRecords.valid(value.get("shift_records"),allowed_weapons(value.hero,value.forged),value.tempered_blank,value.quench_pattern,value.second_shift):
		return false
	var used: Variant = value.get("clinic_spent_at")
	if typeof(used) not in [TYPE_INT,TYPE_FLOAT] or used < -1 or used > Clinic.resupply_mark(value) or used != floor(used):
		return false
	var mix: Variant = value.get("clinic_kit")
	if typeof(mix) != TYPE_STRING or (mix != Clinic.NONE and mix not in Clinic.CHOICES):
		return false
	if (mix != Clinic.NONE and not value.triage_rescued) or (used != -1 and mix == Clinic.NONE):
		return false
	if value.triage_rescued and not value.iron_colossus:
		return false
	if (value.iron_colossus or value.slag_award) and not value.tempered_blank:
		return false
	return (not value.cache or value.sentinel) and (not value.returned or value.cache) and (not value.forged or value.returned) and (not value.signal or value.returned) and (not value.shift_log or value.signal) and (not value.gatekeeper or value.signal) and (not value.pump_bled or value.gatekeeper) and (not value.blacksteel or value.pump_bled) and (not value.crew_rescued or value.pump_bled) and (not value.crew_isolated or value.crew_rescued) and (not value.canal_bridge or value.crew_rescued) and (not value.devourer or value.crew_rescued) and (not value.blackstone_watch or value.devourer) and (not value.blackstone_record or value.blackstone_watch) and (not value.granary_scale or value.blackstone_record) and (not value.granary_marks or value.blackstone_record) and (not value.hollow_knight or value.granary_scale)

static func normalize(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var next: Dictionary = value.duplicate(true)
	var source_version: Variant = next.get("version")
	if typeof(source_version) not in [TYPE_INT,TYPE_FLOAT]:
		return {}
	if source_version < 1 or source_version > VERSION or source_version != floor(source_version):
		return {}
	if source_version < 53 and next.get("body_armour") == Gear.PLATE:
		return {}
	# A v50-or-older checkpoint could not legitimately contain a signature.
	var legacy_mask: Variant = next.get("discipline_mask",0)
	if source_version < 60 and typeof(legacy_mask) in [TYPE_INT,TYPE_FLOAT] and legacy_mask >= Discipline.MASTERY:
		return {}
	if source_version < 56 and typeof(legacy_mask) in [TYPE_INT,TYPE_FLOAT] and legacy_mask >= Discipline.STONE_GUARD:
		return {}
	if source_version < 55 and typeof(legacy_mask) in [TYPE_INT,TYPE_FLOAT] and legacy_mask >= Discipline.RETURN_STEP:
		return {}
	if source_version < 54 and typeof(legacy_mask) in [TYPE_INT,TYPE_FLOAT] and legacy_mask >= Discipline.BREATH:
		return {}
	if source_version < 51 and typeof(legacy_mask) in [TYPE_INT,TYPE_FLOAT] and legacy_mask >= Discipline.SIGNATURE:
		return {}
	for version in range(int(source_version)+1,VERSION+1):
		for key in ADDITIONS[version]:
			if next.has(key):
				return {}
			match key:
				"shift_records": next[key] = {}
				"journey_ms": next[key] = Journey.empty()
				"journey_partial": next[key] = true
				_: next[key] = DEFAULTS[key]
	# v31 never had a legal alternate-hero recipe; don't legitimize impossible old states.
	if source_version < 32 and next.get("hero") != Kit.BORIN and (next.get("forged") != false or next.get("equipped") != STARTER_IDS.get(next.get("hero"))):
		return {}
	next.version = VERSION
	if not valid(next):
		return {}
	next.discipline_mask = int(next.discipline_mask)
	next.clinic_spent_at = int(next.clinic_spent_at)
	for i in range(next.journey_ms.size()):
		next.journey_ms[i] = int(next.journey_ms[i])
	for score: Dictionary in next.shift_records.values():
		score.best = int(score.best)
		score.clean = int(score.clean)
	return next

func restore(checkpoint: Dictionary) -> bool:
	var next := normalize(checkpoint)
	if next.is_empty():
		return false
	data = next
	return true

func snapshot() -> Dictionary:
	return data.duplicate(true)

func iron() -> int:
	return int(data.cache and not data.forged)

func equipped() -> Profile:
	return Temper.apply(SIDES[data.hero] if data.equipped == SIDE_IDS[data.hero] else STOCKS[data.hero],data.weapon_temper)

static func allowed_weapons(hero: String, forged: bool) -> Array:
	return [STARTER_IDS[hero],SIDE_IDS[hero]] if forged else [STARTER_IDS[hero]]

static func new_run(hero: String) -> Dictionary:
	if hero not in Kit.IDS:
		return {}
	var state := DEFAULTS.duplicate(true)
	state.hero = hero
	state.equipped = STARTER_IDS[hero]
	return state

func weapon_ids() -> Array:
	return allowed_weapons(data.hero,data.forged)

func forge_sidegrade() -> bool:
	if not data.returned or iron() != 1:
		return false
	data.forged = true
	return true

func equip(id: String) -> bool:
	if id not in weapon_ids() or data.equipped == id:
		return false
	data.equipped = id
	return true

func capture_route(shortcut: bool, defeated: bool, claimed: bool, returned: bool) -> bool:
	var next := snapshot()
	next.shortcut = next.shortcut or shortcut
	next.sentinel = next.sentinel or defeated
	next.cache = next.cache or claimed
	next.returned = next.returned or returned
	if not valid(next) or next == data:
		return false
	data = next
	return true


func capture_signal() -> bool:
	if not data.returned or data.signal:
		return false
	data.signal = true
	return true


func capture_shift_log() -> bool:
	if not data.signal or data.shift_log:
		return false
	data.shift_log = true
	return true


func capture_gatekeeper() -> bool:
	if not data.signal or data.gatekeeper:
		return false
	data.gatekeeper = true
	return true


func capture_pump(pressure_safe: bool, recovered: bool) -> bool:
	var next := snapshot()
	next.pump_bled = next.pump_bled or pressure_safe
	next.blacksteel = next.blacksteel or recovered
	if next == data or not valid(next):
		return false
	data = next
	return true


func blacksteel_stock() -> int:
	return int(data.blacksteel and data.fitting == Fittings.NONE)

func fit_blacksteel(id: String) -> bool:
	if not data.blacksteel or id not in Fittings.IDS or data.fitting == id:
		return false
	data.fitting = id
	return true


func capture_rescue(nonviolent: bool) -> bool:
	if not data.pump_bled or data.crew_rescued:
		return false
	data.crew_rescued = true
	data.crew_isolated = nonviolent
	return true


func capture_canal_bridge() -> bool:
	if not data.crew_rescued or data.canal_bridge:
		return false
	data.canal_bridge = true
	return true


func capture_devourer() -> bool:
	if not data.crew_rescued or data.devourer:
		return false
	data.devourer = true
	return true


func capture_blackstone(watch: bool, record: bool) -> bool:
	var next := snapshot()
	next.blackstone_watch = next.blackstone_watch or watch
	next.blackstone_record = next.blackstone_record or record
	if next == data or not valid(next):
		return false
	data = next
	return true


func capture_granary(scale: bool, marks: bool) -> bool:
	var next := snapshot()
	next.granary_scale = next.granary_scale or scale
	next.granary_marks = next.granary_marks or marks
	if next == data or not valid(next):
		return false
	data = next
	return true


func capture_hollow_knight() -> bool:
	if not data.granary_scale or data.hollow_knight:
		return false
	data.hollow_knight = true
	return true


func capture_sluice(mode: String, evidence: bool) -> bool:
	var next := snapshot()
	next.sluice_mode = mode
	next.evacuation_register = next.evacuation_register or evidence
	if not valid(next) or next == data:
		return false
	data = next
	return true


func capture_boulevard(bridge: bool, names: bool) -> bool:
	var next := snapshot()
	next.boulevard_bridge = next.boulevard_bridge or bridge
	next.refuge_names = next.refuge_names or names
	if next == data or not valid(next):
		return false
	data = next
	return true


func capture_drowned_king() -> bool:
	if not data.hollow_knight or data.drowned_king:
		return false
	data.drowned_king = true
	return true


func capture_tempered_blank() -> bool:
	if not data.drowned_king or data.tempered_blank:
		return false
	data.tempered_blank = true
	return true


func fit_temper(id: String) -> bool:
	if not data.tempered_blank or id not in Temper.IDS or data.weapon_temper == id or (id == Temper.CLOSE and not data.quench_pattern):
		return false
	data.weapon_temper = id
	return true


func capture_colossus() -> bool:
	if not data.tempered_blank or data.iron_colossus:
		return false
	data.iron_colossus = true
	return true


func capture_ash_eye() -> bool:
	if not data.iron_colossus or data.ash_eye_unbound:
		return false
	data.ash_eye_unbound = true
	return true


func capture_citadel_salvage(id: String) -> bool:
	if not data.iron_colossus or data.citadel_salvage != "none" or id not in ["records","supplies"]:
		return false
	data.citadel_salvage = id
	return true


func capture_ash_general() -> bool:
	if not data.iron_colossus or data.citadel_salvage == "none" or data.ash_general:
		return false
	data.ash_general = true
	return true

func spend_dressing() -> bool:
	if data.citadel_salvage != "supplies" or data.field_dressing_used:
		return false
	data.field_dressing_used = true
	return true


func capture_first_works_seam() -> bool:
	if not data.ash_general or data.first_works_seam:
		return false
	data.first_works_seam = true
	return true

func capture_first_works_rubbing() -> bool:
	if not data.first_works_seam or data.first_works_rubbing:
		return false
	data.first_works_rubbing = true
	return true


func capture_workshop_seal() -> bool:
	if not data.first_works_seam or data.workshop_seal:
		return false
	data.workshop_seal = true
	return true


func capture_ancient_warden() -> bool:
	if not data.workshop_seal or data.ancient_warden:
		return false
	data.ancient_warden = true
	return true


func capture_binding_cuts(north: bool, south: bool) -> bool:
	if not data.ancient_warden:
		return false
	var changed: bool = (north and not data.north_binding_cut) or (south and not data.south_binding_cut)
	data.north_binding_cut = data.north_binding_cut or north
	data.south_binding_cut = data.south_binding_cut or south
	return changed

func capture_royal_confession() -> bool:
	if not data.north_binding_cut or not data.south_binding_cut or data.royal_confession:
		return false
	data.royal_confession = true
	return true


func capture_vault_crew_register() -> bool:
	if not data.north_binding_cut or not data.south_binding_cut or data.vault_crew_register:
		return false
	data.vault_crew_register = true
	return true


func capture_hollow_king() -> bool:
	if not data.north_binding_cut or not data.south_binding_cut or data.hollow_king:
		return false
	data.hollow_king = true
	return true


func record_shift(ticks: int, clean: bool) -> bool:
	if not data.second_shift or not data.homecoming_seen:
		return false
	return ShiftRecords.improve(data.shift_records,ShiftRecords.key_for(data.equipped,data.weapon_temper),ticks,clean)

func capture_counterweight() -> bool:
	if not data.second_shift or data.counterweight:
		return false
	data.counterweight = true
	return true

func pin_quarry_anchor() -> bool:
	if not data.blackstone_exit_order or data.quarry_anchor:
		return false
	data.quarry_anchor = true
	return true

func read_quarry_register() -> bool:
	if not data.quarry_anchor or data.quarry_register:
		return false
	data.quarry_register = true
	return true

func recover_exit_order() -> bool:
	if not data.granary_scale or data.blackstone_exit_order:
		return false
	data.blackstone_exit_order = true
	return true

func capture_second_shift() -> bool:
	if not data.homecoming_seen or data.second_shift:
		return false
	data.second_shift = true
	return true

func capture_homecoming() -> bool:
	if not data.hollow_king or data.homecoming_seen:
		return false
	data.homecoming_seen = true
	return true


func take_gatewatch_armour() -> bool:
	if not data.gatekeeper or data.gatewatch_loot:
		return false
	data.gatewatch_loot = true
	return true

func body_armour_ids() -> Array[String]:
	var ids: Array[String] = [Gear.NONE]
	for id: String in Gear.BODY:
		if data[Gear.BODY[id].owned_flag]:
			ids.append(id)
	return ids

func equip_armour(id: String) -> bool:
	if id not in body_armour_ids() or data.body_armour == id:
		return false
	data.body_armour = id
	return true


func take_freehaul() -> bool:
	if not data.canal_bridge or data.freehaul_loot:
		return false
	data.freehaul_loot = true
	return true


func take_brake_order() -> bool:
	if not data.shift_log or data.brake_record:
		return false
	data.brake_record = true
	return true

func redeem_brake_order() -> bool:
	if not data.brake_record or data.brake_mantle:
		return false
	data.brake_mantle = true
	return true

func claim_bell_clapper() -> bool:
	if not data.signal or data.bell_clapper:
		return false
	data.bell_clapper = true
	return true

func restore_ironhold_bell() -> bool:
	if not data.bell_clapper or data.bell_restored:
		return false
	data.bell_restored = true
	return true

func spend_bell_dressing() -> bool:
	if not data.bell_restored or data.bell_dressing_used:
		return false
	data.bell_dressing_used = true
	return true

func claim_survey_plate(mode: String) -> bool:
	if not data.pump_bled or data.survey_mode != "none" or mode not in ["braced","direct"]:
		return false
	data.survey_mode = mode
	return true

func commission_survey_lift() -> bool:
	if data.survey_mode == "none" or data.survey_lift:
		return false
	data.survey_lift = true
	return true

func experience() -> int:
	return Discipline.experience(data)

func level() -> int:
	return Discipline.level_for(experience())

func training_points() -> int:
	return level()-1-Discipline.invested(int(data.discipline_mask))

func learn(id: int) -> bool:
	if id not in Discipline.IDS or data.discipline_mask & id or training_points() < 1 or not Discipline.unlocked(id,data.hero,data.discipline_mask):
		return false
	data.discipline_mask |= id
	return true

func reset_training() -> bool:
	if data.discipline_mask == 0:
		return false
	data.discipline_mask = 0
	return true


func open_cistern() -> bool:
	if not data.devourer or data.cistern_open:
		return false
	data.cistern_open = true
	return true


func recover_ration_book() -> bool:
	if data.ration_book or not data.cistern_open or not data.granary_marks:
		return false
	data.ration_book = true
	return true

func open_common_oven() -> bool:
	if data.common_oven or not data.ration_book:
		return false
	data.common_oven = true
	return true

func rescue_spillway_keeper() -> bool:
	if not data.hollow_knight or data.spillway_keeper:
		return false
	data.spillway_keeper = true
	return true


func open_keeper_workbench() -> bool:
	if not data.spillway_keeper or data.keeper_workbench:
		return false
	data.keeper_workbench = true
	return true


func capture_quench_pattern() -> bool:
	if not data.tempered_blank or data.quench_pattern:
		return false
	data.quench_pattern = true
	return true


func clear_aqueduct_riveter() -> bool:
	if not data.unbound_names or data.aqueduct_riveter:
		return false
	data.aqueduct_riveter = true
	return true

func recover_aqueduct_harness() -> bool:
	if not data.unbound_names or data.aqueduct_harness:
		return false
	data.aqueduct_harness = true
	return true

func recover_slag_award() -> bool:
	if not data.tempered_blank or data.slag_award:
		return false
	data.slag_award = true
	return true


func rescue_triage_medic() -> bool:
	if not data.iron_colossus or data.triage_rescued:
		return false
	data.triage_rescued = true
	return true


func pack_clinic_kit(id: String) -> bool:
	if not data.triage_rescued or id not in Clinic.CHOICES or data.clinic_kit == id:
		return false
	data.clinic_kit = id
	return true

func spend_clinic_kit() -> bool:
	if not Clinic.ready(data):
		return false
	data.clinic_spent_at = Clinic.resupply_mark(data)
	return true


func read_unbound_names() -> bool:
	if not data.first_works_seam or data.unbound_names:
		return false
	data.unbound_names = true
	return true

func capture_pouring_brake() -> bool:
	if not data.tempered_blank or data.pouring_brake:
		return false
	data.pouring_brake = true
	return true
