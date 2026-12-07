extends "res://tests/throne_binding_smoke.gd"
const Throne = preload("res://world/throne_hollow_king.gd")

func enter_throne(ex: Expedition, vault: Vault) -> Throne:
	if vault == null or not walk_to(vault,Vault.OUTLET): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Throne

func clear_king(ex: Expedition, r: Throne) -> bool:
	var saw_binding := false
	var saw_last := false
	var saw_reply := false
	for i in range(5000):
		if r.act == Throne.Act.RELEASED or r.fighter.hp <= 0: break
		saw_binding = saw_binding or r.act == Throne.Act.BINDING
		saw_last = saw_last or r.act == Throne.Act.LAST
		saw_reply = saw_reply or (r.attack == Throne.Attack.REPLY and r.foe_state == Route.Sentry.WINDUP)
		var focus := r.enemy
		if r.act == Throne.Act.BINDING:
			focus = Throne.SOUTH_LINK if r.north_cut else Throne.NORTH_LINK
		var toward := focus-r.player
		var movement := toward.normalized() if toward.length() > 40.0 else Vector2.ZERO
		var timing := false
		if r.foe_state == Route.Sentry.WINDUP:
			movement = Vector2.ZERO
			if r.attack == Throne.Attack.BLADE:
				timing = r.foe_ticks <= 3
			elif r.player.distance_to(r.mark) < r.mark_radius()+5.0:
				var away := r.player-r.mark
				movement = (away if away.length() > 1.0 else r.player-r.enemy).normalized()
				if movement == Vector2.ZERO: movement = Vector2.LEFT
		var punish := r.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER] and r.foe_ticks >= 12 and toward.length() <= 48.0
		r.fighter.aim(toward)
		ex.field_tick(movement,"light" if punish and r.fighter.phase == Fighter.Phase.IDLE else "",timing)
	if r.act != Throne.Act.RELEASED or r.fighter.hp != 100:
		print("king fixture: act=%s boss=%s player_hp=%s player=%s enemy=%s state=%s reply=%s" % [r.act,r.foe_hp,r.fighter.hp,r.player,r.enemy,r.status,saw_reply])
	return saw_binding and saw_last and saw_reply and r.act == Throne.Act.RELEASED and r.fighter.hp == 100

func _initialize() -> void:
	var shell := Throne.new()
	shell.resolve_hit(999,true)
	check(shell.foe_hp == Throne.SHELL_HP,"an inactive shell rejects attacks until an opening")
	shell.foe_state = Route.Sentry.RECOVER
	shell.resolve_hit(999,true)
	check(shell.act == Throne.Act.BINDING and shell.foe_state != Route.Sentry.DEAD and shell.foe_ticks == 39,"shell damage cannot skip the collars")
	shell.resolve_hit(999,true)
	check(shell.act == Throne.Act.BINDING and not shell.north_cut and not shell.south_cut,"attacking the bound body releases neither collar")
	var confession := Throne.new()
	confession.confession_known = true
	confession.player = Throne.LECTERN
	confession.interact()
	check(confession.words_spoken and confession.status.contains("your own words"),"the optional testimony creates a voiced callback")
	confession.foe_state = Route.Sentry.RECOVER
	confession.resolve_hit(999,true)
	check(confession.foe_ticks == 70 and confession.act == Throne.Act.BINDING,"reading the words extends the binding opening, it doesn't bypass it")
	var order := Throne.new()
	order.act = Throne.Act.LAST
	order.foe_state = Route.Sentry.WINDUP
	order.attack = Throne.Attack.SIGIL
	order.foe_ticks = 1
	order.mark = Vector2(368,160)
	order.player = Vector2(412,160)
	order.step(Vector2.ZERO)
	check(order.attack == Throne.Attack.REPLY and order.mark == Vector2(412,160) and order.fighter.hp == 100 and order.flash_at == Vector2(368,160),"last voice places a new fixed warning after the first detonates")
	order.foe_ticks = 1
	order.player = Vector2(368,160)
	order.step(Vector2.ZERO)
	check(order.foe_state == Route.Sentry.RECOVER and order.fighter.hp == 100,"step off the second mark before impact to take no damage")
	var seed := old_save(25)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam","workshop_seal","ancient_warden","north_binding_cut","south_binding_cut"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.hollow_king,"v25 migration does not invent the final victory")
	var vault := enter_vault(ex)
	var r := enter_throne(ex,vault)
	if r == null:
		printerr("FAIL: no throne hall from the Binding Vault")
		quit(1)
		return
	check(r.fighter == vault.fighter and r.player == Throne.ENTRY and not r.walkable(Throne.OUTLET),"connected throne hall transfers the fighter; way home is locked")
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == vault and vault.player == Vault.OUTLET and vault.fighter.hp == 100 and ex.warden_return.fighter == vault.fighter,"interrupted encounter returns to the right door with a renewed shared fighter")
	r = enter_throne(ex,vault)
	check(walk_to(r,Vector2(272,176)),"reach the confrontation over the authored floor")
	check(clear_king(ex,r) and not r.words_spoken,"assisted stock axe clears all three phases, including the second mark, undamaged without testimony")
	check(ex.ledger.data.hollow_king and not ex.dirty and walk_to(r,Throne.OUTLET),"victory saves and the exit becomes walkable")
	var cold := Expedition.new(path)
	r = enter_throne(cold,enter_vault(cold))
	check(r.act == Throne.Act.RELEASED and r.north_cut and r.south_cut and r.flash_ticks == 0 and r.walkable(Throne.OUTLET),"cold restore keeps only the settled victory")
	seed.royal_confession = true
	write_seed(alt_path,seed)
	var alt := Expedition.new(alt_path)
	r = enter_throne(alt,enter_vault(alt))
	check(r.confession_known and walk_to(r,Throne.LECTERN),"optional knowledge unlocks the live lectern")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.words_spoken and clear_king(alt,r),"speaking the recorded words changes the opening but still requires an assisted full clear")
	var invalid := alt.ledger.snapshot()
	invalid.south_binding_cut = false
	invalid.royal_confession = false
	check(not Ledger.valid(invalid),"save validation rejects victory before entry is possible")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Throne Hollow King: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
