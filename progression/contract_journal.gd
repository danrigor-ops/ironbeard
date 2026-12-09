extends RefCounted
## Pure read model over the expedition ledger. Opening the journal never changes a save.
const MAIN := "main"
const BELL := "bell"
const BRAKE := "brake"
const SURVEY := "survey"
const BREAD := "bread"
const KEEPER := "keeper"
const QUARRY := "quarry"
const QUENCH := "quench"
const TRIAGE := "triage"
const AQUEDUCT := "aqueduct"
const NIGHT_CREW := "night_crew"
const STEP := [
	["cache","The missing courier","Read the warning before you strike the sentinel.","Find the courier's cache along the barracks' north wall."],
	["returned","Back to the First Forge","Deliver the cache at the marked southeast exit.","The smith can turn the courier's iron into a class weapon."],
	["signal","Raise the signal","Leave Ironhold for Signal Gallery with R / RB.","Defeat the shutter guard, then light the relay."],
	["gatekeeper","Open the mine stair","From Signal Gallery, cross the Lift Landing and enter Gate Court.","Read the floor and defeat the Gatekeeper."],
	["pump_bled","Release the pressure","At the Pumpworks, find the relief valve on the far side.","The north catwalk avoids the steam."],
	["crew_rescued","Bring the lift crew home","Find Mara in the Cable Gallery.","Defeat the hauler or reach the service isolator."],
	["devourer","Beyond the Lower Canal","Ride the ferry east and follow the track to the Devourer.","Move clear of the marked floor before the beast surfaces."],
	["blackstone_record","Follow the missing rations","Use Blackstone's pillars for cover and recover the levy record.","Try the west cistern or fight across the courtyard."],
	["granary_scale","Open the inner passage","Push the loaded crate onto the granary scale.","The entry winch will reset a bad move."],
	["hollow_knight","The inner watch","Defeat the Hollow Knight in the Oath Hall.","The dispatch marks can break its echo."],
	["drowned_king","Cross the Sunken Halls","Brace on the upper span or wait out the lower drain jets.","Climb high stone; the wounded king sends a second wave."],
	["tempered_blank","Work the Emberforge","Balance the furnace feed and draft, then take a tempered blank.","Cross cold, use the lower catwalk, or disable the ram."],
	["iron_colossus","Free the casting chamber","Use the far brake on the first Pouring Walk crossing.","Punish the Colossus between piston strikes and heat purges."],
	["ash_general","Break the siege","Cross Siege Terrace and choose a salvage wing.","Read the marked row before the General's formation strikes."],
	["workshop_seal","Open the first works","Align both relays, then record an echo in the workshop.","Use it to hold the west plate while you reach the east."],
	["ancient_warden","Silence the Warden","Reach its sanctum through the Echo Workshop.","Use the opening in the moving wall."],
	["hollow_king","The throne beneath","Sever both collars in the Binding Vault.","Watch the king's blade, sigil and floor warnings."],
	["homecoming_seen","The first bell","Return to Ironhold and ring the bell in the courtyard.","The settlement remembers the records and people you saved."],
]

static func ids(data: Dictionary) -> Array[String]:
	var result: Array[String] = [MAIN]
	if data.get("returned",false):
		result.append_array([BELL,BRAKE])
	if data.get("gatekeeper",false):
		result.append(SURVEY)
	if data.get("devourer",false):
		result.append(BREAD)
	if data.get("hollow_knight",false):
		result.append(KEEPER)
	if data.get("granary_scale",false):
		result.append(QUARRY)
	if data.get("tempered_blank",false):
		result.append(QUENCH)
	if data.get("iron_colossus",false):
		result.append(TRIAGE)
	if data.get("first_works_seam",false):
		result.append(AQUEDUCT)
	if data.get("north_binding_cut",false) and data.get("south_binding_cut",false):
		result.append(NIGHT_CREW)
	return result

static func entry(id: String, data: Dictionary) -> Dictionary:
	match id:
		QUARRY:
			if data.get("quarry_register",false):
				return card("The quarry's last shift","DONE","The quarry register is out of the refuge.","The names can be read in Ironhold after the expedition.")
			if data.get("quarry_anchor",false):
				return card("The quarry's last shift","OPEN","The refuge approach is clear.","Recover the workers' register beyond the anchor.")
			if data.get("blackstone_exit_order",false):
				return card("The quarry's last shift","OPEN","Use the signed exit order at the loft's far stair.","The order opens the way down to the quarry refuge.")
			return card("The quarry's last shift","OPEN","Take the granary's east stair to the watch loft.","Find a signed order for the workers who left.")
		QUENCH:
			if data.get("quench_pattern",false):
				return card("The third temper","DONE","Close Quench is available at the Emberforge bench.","It favours light strikes at close range.")
			return card("The third temper","OPEN","Take the north-east stair in the Patternworks.","Find the old pattern beyond the quench beds.")
		TRIAGE:
			if data.get("triage_rescued",false):
				return card("The medic in the ash","DONE","Nera's clinic is now open at the First Forge.","Pack a field treatment before your next expedition.")
			return card("The medic in the ash","OPEN","Take the west wing's north passage in the Salvage Wings.","Find Nera and escort her away from the bombardment.")
		AQUEDUCT:
			if not data.get("unbound_names",false):
				return card("The return aqueduct","OPEN","The Names Archive stair is across the First Works seam.","Read the names, then take the stair beside their record.")
			if data.get("aqueduct_harness",false) and data.get("aqueduct_riveter",false):
				return card("The return aqueduct","DONE","Harness recovered; riveter stilled.","The aqueduct still connects the archive and workshop.")
			if data.get("aqueduct_harness",false):
				return card("The return aqueduct","OPEN","The harness is in your Field Pack.","Optional: challenge the riveter in the east alcove.")
			return card("The return aqueduct","OPEN","Take the archive's far stair to the aqueduct.","Ground the bridge to open the rack by the dry stair.")
		NIGHT_CREW:
			if data.get("vault_crew_register",false):
				return card("The night crew's register","DONE","The crew's register is in your keeping.","In the last phase, pull the south brake on the second mark.")
			return card("The night crew's register","OPEN","Look for the service hatch past the Binding Vault collars.","Bleed the west bypass, then reach the east vent.")
		KEEPER:
			if data.get("keeper_workbench",false):
				return card("The keeper above water","DONE","The keeper’s repair bench is open in Ironhold.","Sluicekeeper Coat: evade a blow to recover stamina.")
			if data.get("spillway_keeper",false):
				return card("The keeper above water","RETURN","Meet the keeper at the First Forge.","The wedge still works at the memorial’s south pilaster.")
			return card("The keeper above water","OPEN","Take the west stair from the Flooded Boulevard.","Cross both surges to reach the keeper at the far winch.")
		BREAD:
			if data.get("common_oven",false):
				return card("Bread Without a Stamp","DONE","Ironhold's common oven is lit.","The ration book earned 40 XP when you handed it in.")
			if data.get("ration_book",false):
				return card("Bread Without a Stamp","RETURN","Bring the household book to the First Forge.","The smith will use it to set up a common oven.")
			if not data.get("cistern_open",false):
				return card("Bread Without a Stamp","OPEN","Read the tally at the top of Blackstone's west cistern.","Then compare it with the marks in the granary.")
			if not data.get("granary_marks",false):
				return card("Bread Without a Stamp","OPEN","Read the marks in Blackstone's granary.","The cistern tally should identify a second door.")
			return card("Bread Without a Stamp","OPEN","Walk to the open north-west bread hatch.","Find the household book in the hidden alcove.")
		BELL:
			if data.get("bell_restored",false):
				return card("Ironhold's missing bell","DONE","The evacuation bell is back at the forge.",
					"The infirmary's dressing has been used." if data.get("bell_dressing_used",false) else "One field dressing ready: C / L3 when wounded.")
			if data.get("bell_clapper",false):
				return card("Ironhold's missing bell","RETURN","Bring the clapper to the First Forge.","The smith will restore the bell and arrange a field dressing.")
			if not data.get("signal",false):
				return card("Ironhold's missing bell","LOCKED","Light the relay in Signal Gallery to open the foundry.","The smith wants the old evacuation clapper back.")
			return card("Ironhold's missing bell","OPEN","Take the south-east door in Signal Gallery.","The ringer pulls twice. Retrieve the clapper and return to the forge.")
		SURVEY:
			if data.get("survey_lift",false):
				return card("The relief-shaft survey","DONE","The lift now runs from the First Forge to Pumpworks.","Use T / D-pad Right at the forge to ride down.")
			if data.get("survey_mode","none") != "none":
				return card("The relief-shaft survey","RETURN","Bring the survey plate to the smith at the First Forge.","The plate marks an old lift back into the mines.")
			if not data.get("pump_bled",false):
				return card("The relief-shaft survey","LOCKED","Release the pressure in the Pumpworks to open the annex.","Look for the lower east survey gate.")
			return card("The relief-shaft survey","OPEN","Take the lower east gate from the Pumpworks.","Ground the rail or power the short route. Recover the survey plate.")
		BRAKE:
			if data.get("brake_mantle",false):
				return card("The brake crew's order","DONE","The smith recognised the crew's mark.","Brakehand Mantle: cheaper heavy swings, costlier rolls.")
			if data.get("brake_record",false):
				return card("The brake crew's order","RETURN","Take the recovered crew order to Ironhold.","The smith at the First Forge will read it.")
			if not data.get("shift_log",false):
				return card("The brake crew's order","LOCKED","Read the shift log after balancing the Lift Landing.","The entry record marks the crew's brakehouse.")
			return card("The brake crew's order","OPEN","Take the south-east door on Lift Landing.","Time the kick or use the sheltered interlock. Recover the order.")
	for step: Array in STEP:
		if not data.get(step[0],false):
			if step[0] == "crew_rescued" and data.get("survey_mode","none") != "none":
				return card(step[1],"STORY",step[2],"The survey revealed a disconnect just inside Cable Gallery.")
			if step[0] == "devourer":
				var advice := "The saved hauler can lower the bridge from the west." if data.get("crew_isolated",false) else "Read the east sounding rail for Mara's salvaged chain."
				return card(step[1],"STORY","Cross the Lower Canal and enter the Devourer den.",advice)
			if step[0] in ["workshop_seal","ancient_warden"] and not data.get("unbound_names",false):
				return card(step[1],"STORY",step[2],"Optional: look for the archive stair past the seam.")
			if step[0] == "ash_general" and not data.get("triage_rescued",false):
				return card(step[1],"STORY",step[2],"Optional: the west wing leads to the trapped medic.")
			if step[0] == "iron_colossus" and not data.get("quench_pattern",false):
				return card(step[1],"STORY",step[2],"Optional: the north-east stair hides a third temper.")
			if step[0] == "hollow_knight" and data.get("blackstone_exit_order",false) and not data.get("quarry_register",false):
				return card(step[1],"STORY",step[2],"Optional: use the signed order at the loft's far stair.")
			if step[0] == "hollow_knight" and not data.get("blackstone_exit_order",false):
				return card(step[1],"STORY",step[2],"Optional: the east granary stair leads to the watch loft.")
			if step[0] == "drowned_king":
				return card(step[1],"STORY",step[2],"Use the keeper’s wedge at the memorial’s south pilaster." if data.get("spillway_keeper",false) else "Optional: the boulevard’s west stair leads to a spillway.")
			if step[0] == "blackstone_record" and data.get("cistern_open",false):
				return card(step[1],"STORY",step[2],"The cistern rear stair stays open on both sides.")
			return card(step[1],"STORY",step[2],step[3])
	return card("Ironhold endures","DONE","The expedition is complete.","Revisit the courtyard from the forge with H / View.")

static func card(title: String, state: String, first: String, second: String) -> Dictionary:
	return {"title":title,"state":state,"first":first,"second":second}
