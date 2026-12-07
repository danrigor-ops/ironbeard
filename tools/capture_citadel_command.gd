extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Command = preload("res://world/citadel_command_hall.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-command-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var hall := Command.new()
	hall.load_id = "records"
	game.expedition.route = hall
	game.route = hall
	for i in range(3):
		match i:
			0:
				hall.player = hall.enemy+Vector2(-61,0)
				hall.order_next = true
				hall.step(Vector2.ZERO)
			1:
				hall.player += Vector2(-9,34)
				hall.foe_ticks = 1
				hall.step(Vector2.ZERO)
			2:
				hall.restore_victory()
				hall.player = Command.OUTLET+Vector2(0,22)
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("command_%s.png"%i)) != OK:
			printerr("FAIL: native Command Hall frame ",i)
			quit(1)
			return
	print("Citadel Command Hall: captured 3 native gameplay frames (640x360).")
	quit()
