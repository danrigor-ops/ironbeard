extends SceneTree
const Game = preload("res://scenes/fallen_gate.tscn")
const Survey = preload("res://world/mine_counterload.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.size = Vector2i(640,360)
	var game = Game.instantiate()
	game.save_path = "user://survey-render-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var room := Survey.new()
	game.route = room
	for i in range(3):
		if i == 0 or i == 1:
			room.player = Survey.GROUND if i == 0 else Survey.POWER
			room.interact()
		if i == 2:
			room.player = Vector2(402,176)
			room.foe_state = Survey.Sentry.WINDUP
			room.foe_ticks = 16
			room.foe_direction = Vector2.LEFT
			room.status = "Hauler charging. It can't change direction."
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(OS.get_cmdline_user_args()[0].path_join("survey_%d.png" % i)) != OK:
			quit(1)
			return
	print("Counterload Junction: three native 640×360 frames.")
	quit()
