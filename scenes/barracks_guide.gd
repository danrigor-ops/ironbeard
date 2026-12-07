extends RefCounted
## Read-only guidance for the opening expedition; never gates a route or rewards.
const Route = preload("res://world/fallen_route.gd")
enum Beat { HIDDEN, WINCH, SENTINEL, CACHE, RETURN }

static func beat(r: Route, drill: bool) -> Beat:
	if drill or r.get_script() != Route or r.fighter.hp <= 0 or r.returned:
		return Beat.HIDDEN
	if r.claimed:
		return Beat.RETURN
	if r.foe_state == Route.Sentry.DEAD:
		return Beat.CACHE
	if r.shortcut_open or r.player.distance_to(r.enemy) <= 140:
		return Beat.SENTINEL
	return Beat.WINCH

static func target(r: Route, stage: Beat) -> Vector2:
	match stage:
		Beat.WINCH: return Route.WINCH
		Beat.SENTINEL: return r.enemy
		Beat.CACHE: return Route.CHEST
		Beat.RETURN: return Route.EXIT
	return Vector2.ZERO

static func objective(stage: Beat) -> String:
	match stage:
		Beat.WINCH: return "Find the freight winch"
		Beat.SENTINEL: return "Get past the sentinel"
		Beat.CACHE: return "Recover the courier's cache"
		Beat.RETURN: return "Bring the iron back to Ironhold"
	return ""

static func advice(r: Route, stage: Beat) -> String:
	match stage:
		Beat.WINCH: return "WASD / Left stick: Move   •   E / B: Use the winch"
		Beat.SENTINEL:
			if r.foe_state == Route.Sentry.STAGGER:
				return "Guard open. J / X: Quick strike"
			if r.foe_state == Route.Sentry.WINDUP:
				return "Spear raised. L / LB: Guard   •   Space / A: Roll"
			if r.foe_state == Route.Sentry.RECOVER:
				return "Spear recovering. J / X: Quick strike"
			return "K / Y: Heavy breaks a frontal guard"
		Beat.CACHE: return "E / B: Open the cache by the north wall"
		Beat.RETURN: return "E / B: At the marked exit"
	return ""
