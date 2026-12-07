extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Fittings = preload("res://combat/shield_fitting.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-fittings-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var ex = game.expedition
	ex.ledger.capture_route(true,true,true,true)
	ex.ledger.capture_signal()
	ex.ledger.capture_gatekeeper()
	ex.at_forge = true
	game.fitting_tab = true
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 1:
			ex.ledger.capture_pump(true,true)
		if i == 2:
			ex.fit_blacksteel(Fittings.FLEET)
			game.fitting_selected = 1
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("fitting_%s.png"%i)) != OK:
			printerr("FAIL: native fitting frame ",i)
			quit(1)
			return
	print("Blacksteel fittings: captured 3 native gameplay frames (640x360).")
	quit()
