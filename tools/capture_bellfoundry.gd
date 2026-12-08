extends SceneTree
const Game = preload("res://scenes/fallen_gate.tscn")
const Bell = preload("res://world/gate_bellfoundry.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.size = Vector2i(640,360)
	var game = Game.instantiate()
	game.save_path = "user://bell-render-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var room := Bell.new()
	game.route = room
	room.player = Vector2(430,176)
	room.foe_direction = Vector2.LEFT
	room.foe_state = Bell.Sentry.WINDUP
	room.foe_ticks = 14
	for i in range(3):
		if i == 1:
			room.answering = true
			room.status = "Answering stroke! Break away or guard again."
		if i == 2:
			game.expedition.at_forge = true
			game.expedition.ledger.data.bell_restored = true
			game.expedition.note = "The smith: Ring it once for me. The infirmary packed you a dressing."
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(OS.get_cmdline_user_args()[0].path_join("bell_%d.png" % i)) != OK:
			quit(1)
			return
	print("Bellfoundry: three native 640×360 warning and restoration frames.")
	quit()
