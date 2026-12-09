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

func witness_impact(room: Throne, kind: int, landing: Vector2, target: Vector2) -> void:
	room.act = Throne.Act.LAST
	room.attack = kind
	room.mark = target
	room.player = landing
	room.foe_state = Route.Sentry.WINDUP
	room.foe_ticks = 1
	room.step(Vector2.ZERO)

func check_witness() -> void:
	var quiet := Throne.new()
	quiet.player = Throne.WITNESS
	quiet.interact()
	check(not quiet.names_read and not quiet.witness_ready(),"scraped stone cannot be used without the record")
	witness_impact(quiet,Throne.Attack.REPLY,Throne.WITNESS,Throne.WITNESS)
	check(quiet.fighter.hp == 72 and not quiet.shelter_spent,"the unlit stone does not stop an echoed order")
	var named := Throne.new()
	named.names_known = true
	named.player = Throne.WITNESS+Vector2(32,0)
	named.interact()
	check(not named.names_read,"reading requires a nearby interaction")
	named.player = Throne.WITNESS
	named.interact()
	check(named.names_read and not named.witness_ready() and not named.words_spoken,"the roll is separate from the confession and only works in the last act")
	witness_impact(named,Throne.Attack.SIGIL,Throne.WITNESS,Throne.WITNESS)
	check(named.fighter.hp == 72 and named.witness_ready() and named.attack == Throne.Attack.REPLY,"the first mark hits the stone normally and still calls its reply")
	named.player = Throne.WITNESS+Vector2(40,0)
	named.foe_ticks = 1
	named.step(Vector2.ZERO)
	check(named.fighter.hp == 72 and named.witness_ready(),"walking clear of a reply doesn't waste the stone")
	var outside := Throne.WITNESS+Vector2(Throne.WITNESS_RADIUS+1,0)
	witness_impact(named,Throne.Attack.REPLY,outside,outside)
	check(named.fighter.hp == 44 and named.witness_ready(),"just outside the visible ring takes normal damage")
	witness_impact(named,Throne.Attack.REPLY,Throne.WITNESS,Throne.WITNESS)
	check(named.fighter.hp == 44 and named.shelter_spent and named.shelter_flash and not named.witness_ready(),"the marked witness ring shelters exactly one reply")
	check(named.status.contains("refuse") and named.foe_state == Route.Sentry.RECOVER and named.foe_ticks == 49,"the protection does not alter the normal punish window")
	witness_impact(named,Throne.Attack.REPLY,Throne.WITNESS,Throne.WITNESS)
	check(named.fighter.hp == 16 and not named.shelter_flash,"the next mark connects after the witness stone is spent")

func check_crew_brake() -> void:
	var r := Throne.new()
	r.player = Throne.CREW_BRAKE
	check(r.walkable(r.player) and r.hint() == "Unmarked brake casing","unmarked brake is accessible but unusable")
	r.crew_brake_known = true
	r.interact()
	check(not r.crew_brake_spent and not r.crew_brake_ready(),"the shell phase cannot spend the crew brake")
	r.act = Throne.Act.LAST
	r.attack = Throne.Attack.SIGIL
	r.foe_state = Route.Sentry.WINDUP
	r.foe_ticks = 20
	r.interact()
	check(not r.crew_brake_spent,"the first mark cannot spend the crew brake")
	r.attack = Throne.Attack.REPLY
	r.mark = r.player
	var fixed := r.mark
	r.player = Throne.CREW_BRAKE+Vector2(-48,0)
	r.interact()
	check(r.crew_brake_ready() and not r.crew_brake_spent,"reply interaction still requires reaching the casing")
	r.player = Throne.CREW_BRAKE
	r.interact()
	check(r.crew_brake_spent and r.crew_brake_pending and r.mark == fixed and r.foe_ticks == 20,"pulling the brake neither moves nor shortens the live mark")
	r.foe_ticks = 1
	r.step(Vector2.ZERO)
	check(r.fighter.hp == 72 and r.foe_state == Route.Sentry.RECOVER and r.foe_ticks == 74,"taking the mark still deals full damage; the opening lasts 25 ticks longer")
	check(not r.crew_brake_pending and not r.shelter_spent,"the brake is consumed independently of witness shelter")
	r.attack = Throne.Attack.REPLY
	r.foe_state = Route.Sentry.WINDUP
	r.foe_ticks = 1
	r.mark = Vector2(250,176)
	r.interact()
	r.step(Vector2.ZERO)
	check(r.foe_ticks == 49 and r.fighter.hp == 72 and not r.crew_brake_ready(),"the next reply has the normal opening")

	var timed := Throne.new()
	timed.crew_brake_known = true
	timed.act = Throne.Act.LAST
	timed.player = Throne.CREW_BRAKE-Vector2(48,0)
	timed.mark = timed.player
	timed.attack = Throne.Attack.REPLY
	timed.foe_state = Route.Sentry.WINDUP
	timed.foe_ticks = 37
	for tick in range(26):
		timed.step(Vector2.RIGHT,"interact" if tick == 15 else "")
	for tick in range(11):
		timed.step(Vector2.ZERO)
	check(timed.fighter.hp == 100 and timed.foe_ticks == 74 and timed.crew_brake_spent,"normal walking can reach the brake and leave the live mark before impact")

func _initialize() -> void:
	check_witness()
	check_crew_brake()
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
	var complete_seed := ex.ledger.snapshot()
	complete_seed.hollow_king = false
	complete_seed.royal_confession = true
	complete_seed.unbound_names = true
	complete_seed.vault_crew_register = true
	write_seed(alt_path,complete_seed)
	var alt := Expedition.new(alt_path)
	r = enter_throne(alt,enter_vault(alt))
	check(r.crew_brake_known and not r.crew_brake_spent,"the saved crew register unlocks the casing on connected entry")
	check(r.confession_known and walk_to(r,Throne.LECTERN),"optional knowledge unlocks the live lectern")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.words_spoken and r.names_known and walk_to(r,Throne.WITNESS),"saved independent discoveries unlock both interactions across actual flooring")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.names_read and r.words_spoken and not alt.dirty,"reading the roll does not write transient encounter state")
	r.crew_brake_spent = true
	var reentry := Expedition.new(alt_path)
	var fresh := enter_throne(reentry,enter_vault(reentry))
	check(fresh.crew_brake_known and not fresh.crew_brake_spent,"cold re-entry resets the brake but keeps the crew note")
	check(fresh.names_known and not fresh.names_read and not fresh.shelter_spent,"cold re-entry keeps the record, not a previous attempt's shelter")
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
