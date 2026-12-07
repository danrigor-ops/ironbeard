extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Hall = preload("res://world/blackstone_oath_hall.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-oath-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var hall := Hall.new()
	game.expedition.route = hall
	game.route = hall
	hall.player = hall.enemy+Vector2(-49,13)
	hall.step(Vector2.ZERO)
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 1:
			hall.foe_ticks = 1
			hall.fighter.aim(hall.enemy-hall.player)
			hall.step(Vector2.ZERO,"",true)
		if i == 2:
			hall.evidence = true
			hall.foe_state = hall.Sentry.WATCH
			hall.echo = false
			hall.player = Hall.WITNESS+Vector2(0,23)
			hall.interact()
		game.clock = i*21
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("oath_%s.png"%i)) != OK:
			printerr("FAIL: native Oath Hall frame ",i)
			quit(1)
			return
	print("Oath Hall: captured 3 native gameplay frames (640x360).")
	quit()
