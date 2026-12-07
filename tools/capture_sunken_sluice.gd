extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Sluice = preload("res://world/sunken_sluice.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-sluice-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var landing := Sluice.new()
	game.expedition.route = landing
	game.route = landing
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			landing.player = Vector2(337,80)
		if i == 1:
			landing.player = Sluice.WEST+Vector2(0,19)
			landing.interact()
		if i == 2:
			landing.player = Sluice.REGISTER+Vector2(0,19)
			landing.interact()
		game.clock = i*22
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("sluice_%s.png"%i)) != OK:
			printerr("FAIL: native sluice frame ",i)
			quit(1)
			return
	print("Sunken Sluice: captured 3 native gameplay frames (640x360).")
	quit()
