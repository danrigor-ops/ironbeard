extends SceneTree
const Brake = preload("res://world/fallen_brakehouse.gd")
const Game = preload("res://scenes/fallen_gate.tscn")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.size = Vector2i(640,360)
	var game = Game.instantiate()
	game.save_path = "user://brake-render-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var room := Brake.new()
	game.route = room
	for i in range(2):
		if i == 0:
			room.player = Vector2(271,176)
			room.tick = Brake.WARN+5
		else:
			room.player = Brake.WHEEL
			room.interact()
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(OS.get_cmdline_user_args()[0].path_join("brakehouse_%d.png" % i)) != OK:
			quit(1)
			return
	print("Brakehouse native warning and shutdown fixtures rendered.")
	quit()
