extends "res://tests/forgotten_warden_smoke.gd"
const VaultDiscipline = preload("res://progression/discipline.gd")
const VaultHome = preload("res://world/ironhold_homecoming.gd")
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
	check(not r.walkable(Vault.SERVICE_GATE) and not walk_to(r,Vault.REGISTER),"the crew room can't be reached round the locked service hatch")
	check(walk_to(r,Vault.VENT),"the inactive vent is accessible")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(not r.service_open and r.status.contains("locked by pressure"),"vent cannot be pulled before bleeding pressure")
	check(walk_to(r,Vault.BYPASS),"walk to the bypass")
	partial.field_tick(Vector2.ZERO,"interact",false)
	for tick in range(Vault.BLEED_WINDOW):
		partial.field_tick(Vector2.ZERO,"",false)
	check(r.bleed_ticks == 0 and not r.service_open and r.status.contains("Pressure returned"),"pressure resets without trapping the dwarf")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(r,Vault.VENT) and r.bleed_ticks > 0,"normal walking reaches the vent in time, without a dodge")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(r.service_open and r.walkable(Vault.SERVICE_GATE) and not partial.ledger.data.vault_crew_register,"pulling the vent lifts physical collision without granting the discovery early")
	check(walk_to(r,Vault.REGISTER),"use the opened hatch to reach the night crew's register")
	var xp := VaultDiscipline.experience(partial.ledger.snapshot())
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(partial.ledger.data.vault_crew_register and not partial.dirty and VaultDiscipline.experience(partial.ledger.snapshot()) == xp+60,"reading the worker register saves sixty discovery XP")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(VaultDiscipline.experience(partial.ledger.snapshot()) == xp+60,"repeat reading cannot farm XP")
	check(walk_to(r,Vault.ENTRY),"return from the vault remains open")
	partial.field_tick(Vector2.ZERO,"interact",false)
	check(partial.route is Warden and partial.route.player == Warden.OUTLET,"return leads directly to the cleared stair")
	var cold := Expedition.new(path)
	r = enter_vault(cold)
	check(r.slate_saved and r.shortcut_open and r.slate_page == 0,"cold restore keeps both cuts and evidence but no partial dialog")
	check(r.register_saved and r.service_open and r.walkable(Vault.SERVICE_GATE),"cold restore keeps the crew register and its hatch")
	cold._open_homecoming()
	check(cold.route is VaultHome and cold.route.witness_line().contains("night crew"),"Ironhold remembers the actual discovery")
	var prior := old_save(56)
	check(Ledger.normalize(prior).get("vault_crew_register",true) == false,"v56 migration does not award the new discovery")
	prior.vault_crew_register = true
	check(Ledger.normalize(prior).is_empty(),"v56 cannot claim a v57 discovery")
	var invalid := cold.ledger.snapshot()
	invalid.south_binding_cut = false
	check(not Ledger.valid(invalid),"refuses a confession before both collars were cut")
	invalid.royal_confession = false
	check(not Ledger.valid(invalid),"refuses a crew register collected before both collar cuts")
	invalid.vault_crew_register = false
	invalid.ancient_warden = false
	check(not Ledger.valid(invalid),"refuses a cut before entry is possible")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Throne Binding Vault: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
