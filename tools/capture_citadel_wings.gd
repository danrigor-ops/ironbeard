extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Wings = preload("res://world/citadel_salvage_wings.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-wings-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var wings := Wings.new()
	game.expedition.route = wings
	game.route = wings
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			wings.player = Wings.ARCHIVE+Vector2(0,18)
			wings.interact()
		if i == 1:
			wings.restore_salvage(Wings.RECORDS)
			wings.player = Wings.NORTH
		if i == 2:
			wings = Wings.new()
			game.expedition.route = wings
			game.route = wings
			wings.service_open = true
			wings.restore_salvage(Wings.SUPPLIES)
			wings.player = Wings.SOUTH
		game.clock = i*20
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("wings_%s.png"%i)) != OK:
			printerr("FAIL: native Wings frame ",i)
			quit(1)
			return
	print("Citadel Salvage Wings: captured 3 native gameplay frames (640x360).")
	quit()
