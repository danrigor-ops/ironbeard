extends RefCounted
## One blacksteel blank, with two reversible configurations at the smith.
const NONE := "none"
const BRACE := "brace"
const FLEET := "fleet"
const IDS := [BRACE,FLEET]
const BRACE_REFUND := 12
const FLEET_DODGE_DISCOUNT := 6

static func label(id: String) -> String:
	match id:
		BRACE: return "Oath Brace"
		FLEET: return "Fleet Hinge"
		_: return "No fitting"
