extends "res://tests/field_pack_smoke.gd"
const Clinic = preload("res://progression/clinic_kit.gd")

func run() -> void:
	var path := "user://clinic-kit-%s.json" % OS.get_process_id()
	var current := Ledger.new_run(Ledger.Kit.THRAIN)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","triage_rescued","bell_clapper","bell_restored"]:
		current[key] = true
	var old := current.duplicate()
	old.version = 42
	for version in range(43,Ledger.VERSION+1):
		for key: String in Ledger.ADDITIONS[version]:
			old.erase(key)
	var expected_migration := current.duplicate()
	expected_migration.journey_partial = true
	check(Ledger.normalize(old) == expected_migration,"old v42 keeps rescued medic but does not pack a free treatment")
	var invalid := current.duplicate()
	invalid.triage_rescued = false
	invalid.clinic_kit = Clinic.SALT
	check(not Ledger.valid(invalid),"kits cannot be obtained without a rescued medic")
	invalid = current.duplicate()
	invalid.clinic_kit = Clinic.WRAP
	invalid.clinic_spent_at = 1
	check(not Ledger.valid(invalid),"a save cannot mark a future dose as used")
	invalid.clinic_spent_at = -0.5
	check(not Ledger.valid(invalid),"a save cannot use a fractional dose mark")
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var main := Game.instantiate()
	main.save_path = path
	root.add_child(main)
	await physics_frame
	var ex: Expedition = main.expedition
	check(ex.at_forge and not Clinic.ready(ex.ledger.data),"clinic is optional and unlocked at the forge")
	await tap("field_pack")
	await tap("bell_dressing")
	check(main.pack.open and main.pack.clinic_page and not main.pack.journal_page,"existing Heal action opens clinic only from the pack")
	await tap("move_right")
	await tap("interact")
	check(ex.ledger.data.clinic_kit == Clinic.SALT and Clinic.ready(ex.ledger.data),"keyboard selects and saves Ember Salts")
	await tap("field_pack")
	await tap("enter_gallery")
	check(not ex.at_forge and not ex.pack_clinic_kit(Clinic.WRAP),"field cannot swap a treatment after leaving the forge")
	ex.route.fighter.hp = 70
	ex.route.fighter.stamina = 40
	var staged := ProjectSettings.globalize_path(path+".new")
	DirAccess.make_dir_absolute(staged)
	var blocked := ex.use_field_treatment()
	check(not blocked and ex.route.fighter.stamina == 40 and Clinic.ready(ex.ledger.data) and not ex.ledger.data.bell_dressing_used,"failed clinic save spends neither dose and gives no benefit")
	DirAccess.remove_absolute(staged)
	await tap("bell_dressing")
	check(ex.route.fighter.hp == 70 and ex.route.fighter.stamina >= 74 and not Clinic.ready(ex.ledger.data),"Heal action uses salts first without healing health")
	check(not ex.ledger.data.bell_dressing_used and Store.new(path).load_checkpoint().clinic_spent_at == 0,"consumed dose persists without spending the Bell dressing")
	check(ex.use_field_treatment() and ex.route.fighter.hp == 100 and ex.ledger.data.bell_dressing_used,"with the clinic pouch empty, original Bell dressing still works")
	ex.reset_or_drill()
	check(ex.at_forge and ex.pack_clinic_kit(Clinic.WRAP) and not Clinic.ready(ex.ledger.data),"switching kits at the forge does not duplicate the dose")
	var loaded := Expedition.new(path)
	check(loaded.ledger.data.clinic_kit == Clinic.WRAP and not Clinic.ready(loaded.ledger.data),"cold load keeps the new recipe and spent state")
	loaded.ledger.data.citadel_salvage = "records"
	check(loaded.ledger.capture_ash_general() and Clinic.ready(loaded.ledger.data),"General milestone resupplies the existing pouch")
	check(loaded.store.save_checkpoint(loaded.ledger.snapshot()) and loaded.enter_gallery(),"save the resupplied state")
	check(not loaded.use_field_treatment() and Clinic.ready(loaded.ledger.data),"a red wrap is never wasted at full health")
	loaded.route.fighter.hp = 93
	check(loaded.use_field_treatment() and loaded.route.fighter.hp == 100 and loaded.route.status.contains("+7"),"red wrap clamps health and reports actual gain")
	check(not loaded.use_field_treatment() and not Clinic.ready(loaded.ledger.data),"there is one new dose for this milestone")
	loaded.ledger.data.first_works_seam = true
	loaded.ledger.data.workshop_seal = true
	check(loaded.ledger.capture_ancient_warden() and Clinic.ready(loaded.ledger.data) and loaded.ledger.data.clinic_spent_at == 1,"Ancient Warden earns exactly one subsequent dose")
	loaded.route.fighter.hp = 42
	check(loaded.use_field_treatment() and loaded.route.fighter.hp == 66 and loaded.ledger.data.clinic_spent_at == 2,"second resupply consumes and heals exactly once")
	main.queue_free()
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Ironhold clinic: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
