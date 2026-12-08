extends SceneTree
const Game = preload("res://scenes/fallen_gate.tscn")
const Exp = preload("res://progression/expedition.gd")
const Cable = Exp.Cable
const Canal = Exp.Canal
const Den = Exp.Den

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.size = Vector2i(640,360)
	var game = Game.instantiate()
	game.save_path = "user://rescue-render-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var cable := Cable.new()
	cable.surveyed_service = true
	cable.player = Cable.SERVICE_RELEASE
	game.route = cable
	for i in range(3):
		if i == 1:
			var canal := Canal.new()
			canal.configure_crew(true)
			canal.player = Canal.WEST_WINCH
			canal.interact()
			game.route = canal
		if i == 2:
			var den := Den.new()
			den.clue = true
			den.reinforced_bait = true
			den.player = Den.BAIT
			game.route = den
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(OS.get_cmdline_user_args()[0].path_join("rescue_%d.png" % i)) != OK:
			quit(1)
			return
	print("Rescue routes: three native 640×360 fixtures.")
	quit()
