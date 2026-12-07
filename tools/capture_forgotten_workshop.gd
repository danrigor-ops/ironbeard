extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Workshop = preload("res://world/forgotten_echo_workshop.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-echo-workshop-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var room := Workshop.new()
	room.has_rubbing = true
	game.expedition.route = room
	game.route = room
	for i in range(3):
		match i:
			0:
				room.player = Workshop.TUNER+Vector2(-23,0)
				room.interact()
			1:
				room.player = Workshop.COPY_PAD
				room.step(Vector2.ZERO,"interact")
				room.player = Workshop.LIVE_PAD+Vector2(-18,0)
				for f in range(7): room.step(Vector2.ZERO)
			2:
				for f in range(Workshop.HOLD_TICKS): room.step(Vector2.ZERO)
				room.player = Workshop.GATE+Vector2(-19,0)
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("workshop_%s.png"%i)) != OK:
			printerr("FAIL: native Echo Workshop frame ",i)
			quit(1)
			return
	print("Forgotten Echo Workshop: captured 3 native gameplay frames (640x360).")
	quit()
