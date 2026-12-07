extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Warden = preload("res://world/forgotten_warden_sanctum.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-ancient-warden-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var room := Warden.new()
	game.expedition.route = room
	game.route = room
	for i in range(3):
		match i:
			0:
				room.player = Warden.STATION+Vector2(-22,0)
				room.interact()
			1:
				room.player = room.enemy+Vector2(-43,0)
				room.wave_next = true
				room.step(Vector2.ZERO)
				room.foe_ticks = 1
				for f in range(25): room.step(Vector2.ZERO)
			2:
				room.restore_victory()
				room.player = Warden.OUTLET+Vector2(0,26)
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("warden_%s.png"%i)) != OK:
			printerr("FAIL: native Ancient Warden frame ",i)
			quit(1)
			return
	print("Forgotten Ancient Warden: captured 3 native gameplay frames (640x360).")
	quit()
