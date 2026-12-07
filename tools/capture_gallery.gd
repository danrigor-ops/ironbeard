extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Gallery = preload("res://world/signal_gallery.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-gallery-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	game.expedition.ledger.capture_route(true,true,true,true)
	game.expedition.at_forge = true
	game.expedition.enter_gallery()
	game.route = game.expedition.route
	var g := game.route as Gallery
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 1:
			g.player = g.enemy-Vector2(45,0)
			g.foe_state = g.Sentry.WINDUP
			g.foe_direction = Vector2.LEFT
			g.fighter.aim(Vector2.RIGHT)
		if i == 2:
			g.player = Gallery.LATCH
			g.restore_signal()
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("gallery_%s.png"%i)) != OK:
			printerr("FAIL: native gallery frame ",i)
			quit(1)
			return
	print("Signal Gallery: captured 3 native gameplay frames (640x360).")
	quit()
