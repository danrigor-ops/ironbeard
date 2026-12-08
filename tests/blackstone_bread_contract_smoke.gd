extends "res://tests/blackstone_cistern_smoke.gd"
const Granary = preload("res://world/blackstone_granary.gd")
const Home = preload("res://world/ironhold_homecoming.gd")

func _initialize() -> void:
	var old := old_save(36)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","cistern_open"]: old[key] = true
	var data := Ledger.normalize(old)
	check(not data.is_empty() and not data.ration_book and not data.common_oven,"v36 restores solved cistern without invented quest awards")
	var invalid := data.duplicate()
	invalid.ration_book = true
	check(not Ledger.valid(invalid),"household book needs both evidence sources")
	invalid.ration_book = false
	invalid.common_oven = true
	check(not Ledger.valid(invalid),"settlement can't precede handover")

	var solo := Granary.new()
	solo.player = Granary.DISPATCH
	solo.step(Vector2.ZERO,"interact")
	check(solo.inspected and not solo.bread_hatch_open() and not solo.walkable(Granary.BREAD_HATCH),"dispatch marks alone keep the hatch solid")
	solo.player = Granary.RATION_BOOK
	solo.interact()
	check(not solo.ration_book,"locked hatch cannot grant the book")

	var store := Store.new(path)
	if not store.save_checkpoint(data):
		check(false,"prepare repaired v36 checkpoint")
		_finish()
		return
	var ex := Expedition.new(path)
	check(Journal.ids(data).size() == 5 and Journal.entry(Journal.BREAD,data).state == "OPEN","five-entry journal posts the optional investigation")
	var b := visit(ex)
	if b == null:
		check(false,"castle route reached")
		_finish()
		return
	b.player = Bastion.EAST_GATE
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Granary
	if r == null:
		check(false,"entered live granary")
		_finish()
		return
	check(r.cistern_tally and not r.bread_hatch_open() and not r.walkable(Granary.BREAD_HATCH),"cistern proof without marks keeps passage closed")
	check(not walk_to(r,Granary.RATION_BOOK),"alcove is physically isolated until evidence matches")
	check(walk_to(r,Granary.DISPATCH),"reach dispatch marks on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.bread_hatch_open() and r.walkable(Granary.BREAD_HATCH) and not r.shortcut_open,"matched proof opens only optional door, not Oath Hall")
	check(walk_to(r,Granary.RATION_BOOK),"walk through unlocked hatch without solving main scale")
	var before := ex.ledger.experience()
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.ration_book and store.load_checkpoint().ration_book and not ex.ledger.data.common_oven,"household book persists before return")
	check(ex.ledger.experience() == before and Journal.entry(Journal.BREAD,ex.ledger.data).state == "RETURN","collecting doesn't award handover XP")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.experience() == before,"rereading doesn't award XP")
	var stage := ProjectSettings.globalize_path(path+".new")
	DirAccess.make_dir_absolute(stage)
	for i in range(10):
		if ex.at_forge:
			break
		ex.reset_or_drill()
	check(ex.at_forge and not ex.ledger.data.common_oven and ex.ledger.experience() == before,"failed forge write rolls back oven and XP")
	DirAccess.remove_absolute(stage)
	ex._offer_ironhold_rewards()
	check(ex.ledger.data.common_oven and store.load_checkpoint().common_oven and ex.ledger.experience() == before+40,"return transaction restores oven and grants 40 XP")
	check(Journal.entry(Journal.BREAD,ex.ledger.data).state == "DONE","finished journal tells where the reward went")
	ex._offer_ironhold_rewards()
	var cold := Expedition.new(path)
	check(cold.ledger.data.common_oven and cold.ledger.experience() == before+40,"return and reload cannot grant the XP twice")
	cold._open_homecoming()
	var courtyard := cold.route as Home
	check(courtyard.common_oven and walk_to(courtyard,Home.OVEN),"oven physically accessible in the epilogue")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(courtyard.status.contains("Nobody needs a stamp") and courtyard.page < 0,"oven has its own interaction, not an ending trigger")
	var unearned := Home.new()
	check(walk_to(unearned,Home.OVEN) and unearned.hint().is_empty(),"alternate epilogue doesn't claim oven restoration")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Bread Without a Stamp: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
