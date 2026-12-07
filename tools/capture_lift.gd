extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Gallery = preload("res://world/signal_gallery.gd")
const Landing = preload("res://world/lift_landing.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-lift-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var ex = game.expedition
	ex.ledger.capture_route(true,true,true,true)
	ex.ledger.capture_signal()
	ex.at_forge = true
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	game.route = ex.route
	var lift := game.route as Landing
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 1:
			lift.player = Landing.NORTH
			for j in range(2): ex.field_tick(Vector2.ZERO,"interact",false)
			lift.player = Landing.SOUTH
			ex.field_tick(Vector2.ZERO,"interact",false)
			lift.player = Landing.DECK
		if i == 2:
			lift.player = Landing.LOG
			ex.field_tick(Vector2.ZERO,"interact",false)
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("lift_%s.png"%i)) != OK:
			printerr("FAIL: native lift frame ",i)
			quit(1)
			return
	print("Lift Landing: captured 3 native gameplay frames (640x360).")
	quit()
