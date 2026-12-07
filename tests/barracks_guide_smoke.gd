extends SceneTree
const Guide = preload("res://scenes/barracks_guide.gd")
const Route = preload("res://world/fallen_route.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Game = preload("res://scenes/fallen_gate.tscn")
const Store = preload("res://progression/checkpoint_store.gd")
const Ledger = preload("res://progression/run_ledger.gd")

var good := 0
var bad := 0
func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func _initialize() -> void:
	run.call_deferred()

func press(id: String, frames := 1) -> void:
	Input.action_press(id)
	for i in range(frames+1):
		await physics_frame
	Input.action_release(id)
	await physics_frame

func run() -> void:
	var p := "user://barracks-guide-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())
	var game := Game.instantiate()
	game.save_path = p
	root.add_child(game)
	await physics_frame
	var route: Route = game.route
	check(Guide.beat(route,false) == Guide.Beat.WINCH and Guide.target(route,Guide.Beat.WINCH) == Route.WINCH,"fresh live scene points to the real winch")
	await press("move_right",101)
	await press("move_up",14)
	check(route.player.distance_to(Route.WINCH) < 34 and route.hint().contains("freight winch"),"walking from live spawn reveals the real interaction")
	await press("interact")
	check(route.shortcut_open and route.walkable(Route.DOOR) and Guide.beat(route,false) == Guide.Beat.SENTINEL,"actual Interact opens the winch and advances guidance")
	check(game.expedition.ledger.data.shortcut and not game.expedition.ledger.data.sentinel,"guide grants no victory or new reward")
	game.queue_free()
	await process_frame
	await process_frame

	var model := Route.new()
	model.player = Route.SENTINEL-Vector2(37,0)
	check(Guide.beat(model,false) == Guide.Beat.SENTINEL and not model.shortcut_open,"walking around the freight gate does not force the optional winch")
	model.foe_state = Route.Sentry.WINDUP
	check(Guide.advice(model,Guide.Beat.SENTINEL).contains("Guard"),"raised spear displays defensive controls")
	model.foe_state = Route.Sentry.STAGGER
	check(Guide.advice(model,Guide.Beat.SENTINEL).contains("Quick strike"),"staggers display follow-up controls instead")
	model.foe_state = Route.Sentry.DEAD
	check(Guide.beat(model,false) == Guide.Beat.CACHE and Guide.target(model,Guide.Beat.CACHE) == Route.CHEST,"real victory state points to the cache")
	model.claimed = true
	check(Guide.beat(model,false) == Guide.Beat.RETURN and Guide.target(model,Guide.Beat.RETURN) == Route.EXIT,"real cache state points to the return door")
	check(Guide.beat(model,true) == Guide.Beat.HIDDEN and Guide.beat(Gallery.new(),false) == Guide.Beat.HIDDEN,"practice and subsequent rooms have no beginner markers")
	model.fighter.hp = 0
	check(Guide.beat(model,false) == Guide.Beat.HIDDEN,"retry state retains normal death messaging")

	var ledger := Ledger.DEFAULTS.duplicate()
	for name in ["sentinel","cache","returned"]:
		ledger[name] = true
	check(Store.new(p).save_checkpoint(ledger),"prepare legitimate return checkpoint for forge UI case")
	game = Game.instantiate()
	game.save_path = p
	root.add_child(game)
	await physics_frame
	check(game.expedition.at_forge and game.forge_selected == 1 and game.expedition.ledger.iron() == 1,"reward is highlighted without spending iron")
	await press("interact")
	check(game.expedition.ledger.data.forged and game.expedition.ledger.iron() == 0 and game.expedition.ledger.data.equipped == "vanguard","confirm crafts exactly one axe and does not auto-equip")
	await press("interact")
	check(game.expedition.ledger.data.equipped == "gatewright" and game.expedition.ledger.iron() == 0,"second confirm equips the sidegrade for no extra charge")
	await press("enter_gallery")
	check(game.route is Gallery and game.route.fighter.profile == Ledger.SIDEGRADE,"equipped result carries into the next room through real input")
	game.queue_free()
	await process_frame
	await process_frame
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p+suffix))
	print("First expedition guidance: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
