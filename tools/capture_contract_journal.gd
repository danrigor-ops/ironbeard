extends SceneTree
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Game = preload("res://scenes/fallen_gate.tscn")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.size = Vector2i(640,360)
	var game = Game.instantiate()
	game.save_path = "user://journal-render-%s" % OS.get_process_id()
	var data := Ledger.new_run(Ledger.Kit.BORIN)
	for key in ["shortcut","sentinel","cache","returned","signal"]:
		data[key] = true
	if not Store.new(game.save_path).save_checkpoint(data):
		quit(1)
		return
	root.add_child(game)
	game.set_physics_process(false)
	for i in range(3):
		if i > 0:
			game.pack.open = true
			game.pack.journal_page = true
			game.pack.journal_selection = 1
		if i == 2:
			game.expedition.ledger.data.bell_restored = true
			game.expedition.ledger.data.shift_log = true
			game.pack.journal_selection = 2
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(OS.get_cmdline_user_args()[0].path_join("journal_%d.png" % i)) != OK:
			quit(1)
			return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("Journal: three native 640×360 frames.")
	quit()
