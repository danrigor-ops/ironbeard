extends SceneTree
const Title = preload("res://scenes/title_screen.tscn")
const Game = preload("res://scenes/fallen_gate.tscn")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")

func _initialize() -> void:
	capture.call_deferred()

func save_frame(label: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	return frame != null and frame.get_size() == Vector2i(640,360) and frame.save_png(OS.get_cmdline_user_args()[0].path_join(label+".png")) == OK

func capture() -> void:
	root.size = Vector2i(640,360)
	var title = Title.instantiate()
	root.add_child(title)
	title.page = title.Page.HERO
	title.hero_index = 1
	if not await save_frame("selection"):
		quit(1)
		return
	title.queue_free()
	for hero: String in [Ledger.Kit.DURGAN,Ledger.Kit.THRAIN]:
		var path := "user://capture-hero-%s-%s" % [OS.get_process_id(),hero]
		var game = Game.instantiate()
		game.save_path = path
		if not Store.new(path).save_checkpoint(Ledger.new_run(hero)):
			quit(1)
			return
		root.add_child(game)
		game.set_physics_process(false)
		game.route.fighter.facing = Vector2.RIGHT
		game.route.fighter.attack(1)
		game.queue_redraw()
		var ok := await save_frame(hero)
		game.expedition.at_forge = true
		game.expedition.ledger.capture_route(false,true,true,true)
		game.forge_selected = 1
		game.queue_redraw()
		ok = (await save_frame(hero+"_forge")) and ok
		game.queue_free()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if not ok:
			quit(1)
			return
	print("Character select and both starters: 5 native 640×360 fixtures.")
	quit()
