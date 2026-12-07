extends RefCounted
## Catalog IDs are stable across versions. The empty body slot is the stock combat baseline.
const NONE := "none"
const HAUBERK := "gatewatch_hauberk"
const JACK := "freehaul_jack"
const BODY := {
	HAUBERK: {"name":"Gatewatch Hauberk","chip_reduction":3,"roll_cost":4,"tier":"UNCOMMON","owned_flag":"gatewatch_loot"},
	JACK: {"name":"Freehaul Jack","chip_reduction":-2,"roll_cost":-6,"tier":"UNCOMMON","owned_flag":"freehaul_loot"}
}
