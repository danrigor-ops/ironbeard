extends RefCounted
## Catalog IDs are stable across versions. The empty body slot is the stock combat baseline.
const NONE := "none"
const HAUBERK := "gatewatch_hauberk"
const JACK := "freehaul_jack"
const MANTLE := "brakehand_mantle"
const COAT := "sluicekeeper_coat"
const PLATE := "ashworks_plate"
const HARNESS := "counterflow_harness"
const BODY := {
	HAUBERK: {"name":"Gatewatch Hauberk","chip_reduction":3,"roll_cost":4,"tier":"UNCOMMON","owned_flag":"gatewatch_loot"},
	JACK: {"name":"Freehaul Jack","chip_reduction":-2,"roll_cost":-6,"tier":"UNCOMMON","owned_flag":"freehaul_loot"},
	MANTLE: {"name":"Brakehand Mantle","chip_reduction":0,"roll_cost":2,"heavy_reduction":3,"tier":"UNCOMMON","owned_flag":"brake_mantle"},
	COAT: {"name":"Sluicekeeper Coat","chip_reduction":0,"roll_cost":0,"heavy_reduction":-4,"evade_refund":10,"tier":"RARE","owned_flag":"keeper_workbench"},
	PLATE: {"name":"Ashworks Plate","chip_reduction":0,"roll_cost":5,"guard_discount":5,"tier":"RARE","owned_flag":"slag_award"},
	HARNESS: {"name":"Counterflow Harness","chip_reduction":0,"roll_cost":0,"heavy_reduction":6,"guard_discount":-4,"tier":"RARE","owned_flag":"aqueduct_harness"}
}
