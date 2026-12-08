extends "res://tests/ironhold_homecoming_smoke.gd"
const Clock = preload("res://progression/journey_clock.gd")
const End = preload("res://world/ironhold_counterweight.gd")
const Pack = preload("res://scenes/field_pack.gd")
const InputBindings = preload("res://scenes/player_inputs.gd")

func press(pack: Pack,ex: Expedition,action: String) -> void:
	Input.action_press(action)
	pack.input(ex)
	Input.action_release(action)

func _initialize() -> void:
	var timer := Clock.new()
	var data := Clock.empty()
	timer.sample(data,0,1000,true,false)
	timer.sample(data,0,1100,true,false)
	check(Clock.elapsed(data) == 0,"no launch or input-free time counted")
	timer.sample(data,0,1170,true,true)
	timer.sample(data,0,1270,true,false)
	timer.sample(data,1,1300,true,false)
	check(data[0] == 170 and data[1] == 30,"monotonic active samples go to the current region")
	timer.sample(data,1,1330,false,true)
	timer.sample(data,1,1340,true,false)
	check(data[1] == 30,"focus loss drops idle grace and does not count input")
	timer.sample(data,1,10000,true,true)
	timer.sample(data,-1,10100,true,true)
	timer.sample(data,1,10200,true,false)
	check(data[1] == 30,"suspension and off-route practice don't inflate campaign time")
	timer.sample(data,2,10300,true,true)
	var fixed := int(data[2])
	for i in range(510):
		timer.sample(data,2,10400+i*100,true,false)
	check(data[2] == Clock.IDLE_MS and data[2] > fixed,"ordinary reading counts until exactly the idle cap")
	check(Clock.label(3728900) == "1:02:08","display formats duration rather than a clock time")
	var bad_data := Clock.empty()
	bad_data[1] = 1.25
	check(not Clock.valid(bad_data) and not Clock.valid([2]),"fractional or malformed buckets are rejected")

	var seed := old_save(47)
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.journey_partial and Clock.elapsed(ex.ledger.data.journey_ms) == 0,"pre-log checkpoints migrate explicitly as partial")
	check(ex.journey_segment() == 0,"new barracks time belongs to Fallen Gate")
	ex.drill = true
	check(ex.journey_segment() == -1,"pre-campaign practice is excluded")
	ex.drill = false
	ex.route = Mine.new()
	check(ex.journey_segment() == 1,"mine room belongs to Hollow Mines")
	ex.route = Works.new()
	check(ex.journey_segment() == 6,"side-quest work inherits actual room chapter")
	ex.route = Home.new()
	check(ex.journey_segment() == 8,"first homecoming counts through the ending")
	ex.route = End.new()
	check(ex.journey_segment() == -1,"Counterweight time isn't campaign time")
	var own := Ledger.new_run(Ledger.Kit.BORIN)
	check(not own.journey_partial and Clock.elapsed(own.journey_ms) == 0,"truly fresh campaigns are marked as tracked from start")
	own.journey_ms[2] = 12500
	check(Clock.elapsed(Ledger.new_run(Ledger.Kit.BORIN).journey_ms) == 0,"fresh slots never share the time ledger array")

	ex.ledger.data.journey_ms[0] = 43210
	ex.dirty = true
	check(ex.save_pending(),"campaign time is written with checkpoints")
	var resumed := Expedition.new(path)
	check(int(resumed.ledger.data.journey_ms[0]) == 43210 and resumed.ledger.data.journey_partial,"Continue cold-reloads the recorded interval and partial flag")
	var invalid := resumed.ledger.snapshot()
	invalid.journey_ms[1] = -400
	check(not Ledger.valid(invalid) and resumed.ledger.data.journey_ms[1] == 0,"nested checkpoints are not shared and reject negative elapsed time")

	InputBindings.install()
	var ui := Pack.new()
	ui.start(resumed)
	press(ui,resumed,"dodge")
	check(ui.journey_page and not ui.training_page and not ui.journal_page,"Roll maps to Trip Log only while the pack is open")
	press(ui,resumed,"dodge")
	check(not ui.journey_page,"the same action returns to inventory")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Journey clock: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
