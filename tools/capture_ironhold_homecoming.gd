extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Home = preload("res://world/ironhold_homecoming.gd")
const Route = preload("res://world/fallen_route.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-homecoming-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var room := Home.new()
	room.named_refuge = true
	room.rescued_by_isolator = true
	room.royal_record = true
	room.salvage = "supplies"
	game.expedition.route = room
	game.route = room
	for i in range(5):
		match i:
			0:
				room.player = Home.WITNESS-Vector2(25,0)
				room.interact()
			1:
				room.player = Home.BELL-Vector2(24,0)
				room.step(Vector2.ZERO,"interact")
			_:
				room.step(Vector2.ZERO,"interact")
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("home_%s.png"%i)) != OK:
			printerr("FAIL: native Homecoming frame ",i)
			quit(1)
			return
	print("Ironhold Homecoming: captured 5 native gameplay frames (640x360).")
	quit()
