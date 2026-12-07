extends RefCounted
const Route = preload("res://world/fallen_route.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Fighter = preload("res://combat/fighter.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")

var ledger := Ledger.new()
var store: Store
var route: Route
var at_forge := false
var drill := false
var in_gallery := false
var note := ""
var dirty := false

func _init(path := "user://ironbeard_checkpoint.json") -> void:
	store = Store.new(path)
	ledger.restore(store.load_checkpoint())
	note = store.issue
	at_forge = ledger.data.returned
	_enter_barracks(false)

func _enter_barracks(practice: bool) -> void:
	drill = practice
	in_gallery = false
	route = Route.new()
	route.fighter = Fighter.new(ledger.equipped())
	route.shortcut_open = ledger.data.shortcut
	route.claimed = ledger.data.cache
	if ledger.data.sentinel and not drill:
		route.foe_state = Route.Sentry.DEAD
		route.foe_hp = 0
		route.status = "Continue from the barracks entrance."
	if drill:
		route.status = "%s drill. The cache does not respawn." % ledger.equipped().label

func enter_gallery() -> bool:
	if not at_forge or not ledger.data.returned:
		return false
	var gallery := Gallery.new()
	gallery.fighter = Fighter.new(ledger.equipped())
	if ledger.data.signal:
		gallery.restore_signal()
	in_gallery = true
	drill = false
	at_forge = false
	route = gallery
	if not dirty:
		note = ""
	return true

func field_tick(heading: Vector2, action: String, guard: bool) -> void:
	if at_forge:
		return
	route.step(heading,action,guard)
	if in_gallery:
		if (route as Gallery).rail_lit and ledger.capture_signal():
			dirty = true
			save_pending()
		if route.returned:
			save_pending()
			at_forge = true
			if not dirty:
				note = "Signal relay lit. The lower passage is open." if ledger.data.signal else "Back from the Signal Gallery."
		return
	if not drill and ledger.capture_route(route.shortcut_open,route.foe_state == Route.Sentry.DEAD,route.claimed,route.returned):
		dirty = true
		save_pending()
	if route.returned:
		at_forge = true
		if not dirty:
			note = "Courier recovered. The smith can put the iron to work." if not drill else "Training ended. No additional loot."

func save_pending() -> bool:
	if not dirty:
		return true
	if not store.save_checkpoint(ledger.snapshot()):
		note = store.issue
		return false
	dirty = false
	note = ""
	return true

func reset_or_drill() -> void:
	if at_forge:
		at_forge = false
		if not dirty:
			note = ""
		_enter_barracks(true)
	elif in_gallery:
		save_pending()
		at_forge = true
		if not dirty:
			note = "Back from the Signal Gallery."
	elif drill:
		at_forge = true
		note = "Back from the drill."
	else:
		save_pending()
		_enter_barracks(false)

func use_forge() -> bool:
	if not at_forge or ledger.data.forged or ledger.iron() != 1:
		return false
	var prior := ledger.snapshot()
	if not ledger.forge_gatewright():
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = "Gatewright Axe forged. Select a weapon and press E / B to equip."
	return true

func equip(id: String) -> bool:
	if not at_forge:
		return false
	var prior := ledger.snapshot()
	if not ledger.equip(id):
		return false
	if not store.save_checkpoint(ledger.snapshot()):
		ledger.restore(prior)
		note = store.issue
		return false
	dirty = false
	note = ledger.equipped().label + " equipped."
	return true
