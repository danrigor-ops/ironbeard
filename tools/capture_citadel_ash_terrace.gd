extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Terrace = preload("res://world/citadel_ash_terrace.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-terrace-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var r := Terrace.new()
	game.expedition.route = r
	game.route = r
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			r.player = Vector2(328,144)
			r.step(Vector2.ZERO)
		if i == 1:
			for j in range(Terrace.WARN): r.step(Vector2.RIGHT)
		if i == 2:
			r.player = Terrace.VESSEL+Vector2(0,20)
			r.interact()
		game.clock = i*37
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("terrace_%s.png"%i)) != OK:
			printerr("FAIL: native terrace frame ",i)
			quit(1)
			return
	print("Citadel Siege Terrace: captured 3 native gameplay frames (640x360).")
	quit()
