extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Furnace = preload("res://world/emberforge_furnace.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-furnace-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var room := Furnace.new()
	game.expedition.route = room
	game.route = room
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			room.player = Vector2(296,144)
			room.fed = true
			room.heat = 85.0
			room.step(Vector2.RIGHT)
		if i == 1:
			room.player = Furnace.DAMPER+Vector2(0,18)
			room.heat = 63.0
			room.interact()
		if i == 2:
			room.player = Furnace.PRESS+Vector2(0,19)
			room.interact()
			for j in range(16): room.step(Vector2.ZERO)
		game.clock = i*23
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("furnace_%s.png"%i)) != OK:
			printerr("FAIL: native furnace frame ",i)
			quit(1)
			return
	print("Emberforge Furnace: captured 3 native gameplay frames (640x360).")
	quit()
