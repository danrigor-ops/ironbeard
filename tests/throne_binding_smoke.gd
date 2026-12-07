extends "res://tests/forgotten_warden_smoke.gd"
const Vault = preload("res://world/throne_binding_vault.gd")

func enter_vault(ex: Expedition) -> Vault:
	var r := enter_warden(ex,enter_shop(ex))
	if r == null or not walk_to(r,Warden.OUTLET): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Vault

func attempt(ex: Expedition, r: Vault, index: int, right_facing: bool, good_window: bool) -> void:
	var target := Vault.NORTH if index == 0 else Vault.SOUTH
	if not walk_to(r,target-Vector2(32,0)): return
	var budget := Vault.CYCLE+50
	while budget > 0:
		if r.fighter.phase == Fighter.Phase.IDLE and (r.remaining(index) < 25 if good_window else r.remaining(index) in range(121,145)):
			break
		ex.field_tick(Vector2.ZERO,"",false)
		budget -= 1
	r.fighter.aim(Vector2.RIGHT if right_facing else Vector2.LEFT)
	ex.field_tick(Vector2.ZERO,"light",false)
	for i in range(17):
		ex.field_tick(Vector2.ZERO,"",false)
		if r.severed(index) or r.flash_block[index] > 0: break

func _initialize() -> void:
	var seed := old_save(24)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam","workshop_seal","ancient_warden"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.north_binding_cut and not ex.ledger.data.royal_confession,"v24 migration leaves the bindings and testimony intact")
	var r := enter_vault(ex)
	if r == null:
		printerr("FAIL: the Warden stair must reach the Binding Vault")
		quit(1)
		return
	check(r.player == Vault.ENTRY and r.fighter == ex.warden_return.fighter,"stair transfers the same fighter to a safe spot")
	check(not r.walkable(Vault.LOCK) and not r.clear_line(Vault.LOCK-Vector2(32,0),Vault.SLATE) and not walk_to(r,Vault.SLATE),"closed throne binding has collision and cannot be walked around")
	attempt(ex,r,0,false,true)
	check(not r.north_severed and r.flash_block[0] == 0,"pale collar is not cut by an attack facing away")
	attempt(ex,r,0,true,false)
	check(not r.north_severed and r.flash_block[0] > 0 and r.fighter.hp == 100,"charged collar deflects direct contact, harmlessly")
	attempt(ex,r,0,true,true)
	check(r.north_severed and not r.south_severed and ex.ledger.data.north_binding_cut and not ex.dirty,"actual stock light cuts a pale collar and saves just that cut")
	check(not r.walkable(Vault.LOCK),"one cut does not open the lock")
	var partial := Expedition.new(path)
	r = enter_vault(partial)
	check(r.north_severed and not r.south_severed and not r.walkable(Vault.LOCK),"cold start preserves a partial cut without exposing the center")
	attempt(partial,r,1,true,true)
	check(r.south_severed and r.north_severed and r.walkable(Vault.LOCK) and partial.ledger.data.south_binding_cut,"cutting the other collar opens the actual center gate")
	check(walk_to(r,Vault.SLATE),"walk through the center to the optional slate")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(r.slate_page == 1 and r.status.begins_with("FIRST ENTRY") and not partial.ledger.data.royal_confession,"first entry starts testimony without marking it heard")
	check(walk_to(r,Vector2(400,176)) and r.slate_page == 0,"leaving after a partial read resets it")
	check(walk_to(r,Vault.OUTLET-Vector2(32,0)) and not partial.ledger.data.royal_confession,"can reach the next threshold without the optional evidence")
	check(walk_to(r,Vault.SLATE),"backtracking to the slate remains possible")
	partial.field_tick(Vector2.ZERO,"interact",false)
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(not r.slate_saved and r.status.begins_with("SECOND ENTRY"),"the middle entry doesn't silently skip to confession")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(partial.ledger.data.royal_confession and not partial.dirty and r.status.contains("flood doors"),"the final entry saves the king's admission")
	check(walk_to(r,Vault.ENTRY),"return from the vault remains open")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(partial.route is Warden and partial.route.player == Warden.OUTLET,"return leads directly to the cleared stair")
	var cold := Expedition.new(path)
	r = enter_vault(cold)
	check(r.slate_saved and r.shortcut_open and r.slate_page == 0,"cold restore keeps both cuts and evidence but no partial dialog")
	var invalid := cold.ledger.snapshot()
	invalid.south_binding_cut = false
	check(not Ledger.valid(invalid),"refuses a confession before both collars were cut")
	invalid.royal_confession = false
	invalid.ancient_warden = false
	check(not Ledger.valid(invalid),"refuses a cut before entry is possible")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Throne Binding Vault: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
