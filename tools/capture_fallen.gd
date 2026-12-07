extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
var game

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	game = Main.instantiate()
	game.save_path = "user://render-fallen-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	for i in range(9):
		if i == 1:
			game.route.player = Vector2(443,176)
			game.route.fighter.facing = Vector2.RIGHT
			game.route.enemy = Vector2(494,176)
			game.route.foe_state = game.Route.Sentry.WINDUP
		if i == 2:
			game.route.player = Vector2(477,71)
			game.route.foe_state = game.Route.Sentry.DEAD
			game.route.claimed = true
			game.route.shortcut_open = true
		if i == 3:
			game.route.player = game.Route.EXIT
			game.expedition.field_tick(Vector2.ZERO,"interact",false)
			game.forge_selected = 1
		if i == 4:
			game.expedition.use_forge()
			game.expedition.equip("gatewright")
		if i == 5:
			game.expedition.reset_or_drill()
			game.route = game.expedition.route
			game.route.player = Vector2(442,176)
			game.route.enemy = Vector2(494,176)
			game.route.fighter.facing = Vector2.RIGHT
			game.route.moving = true
			game.route.walk_ticks = 10
		if i == 6:
			game.route.moving = false
			game.route.fighter.guard(true)
		if i == 7:
			game.route.fighter.guard(false)
			game.route.fighter.attack(1)
		if i == 8:
			for tick in range(game.route.fighter.current.x+2):
				game.route.fighter.step()
			game.route.hit_flash = 6
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null or image.get_size() != Vector2i(640,360) or image.save_png(path.path_join("fallen_%s.png"%i)) != OK:
			printerr("FAIL: native frame "+str(i))
			quit(1)
			return
	for suffix in ["",".previous"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
	print("Fallen Gate: captured 9 native gameplay frames (640x360).")
	quit()
