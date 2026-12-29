class_name GameUtils
extends RefCounted

const Z_INDEX = {
	"TILEMAPS": 1,
	"AREA": 1,
	"PLAYER": 2,
	"BULLET": 3,
	"OVER_PLAYER": 5,
	"ENEMIES": 1
}

const COLORS = {
	# Hex Color: #137886
	'PRIMARY': Color(0.075, 0.471, 0.525, 1.0),
	'PRIMARY_75': Color(0.075, 0.471, 0.525, 0.75),
	'PRIMARY_50': Color(0.075, 0.471, 0.525, 0.5),
}

const OUTPOST_TYPES = {
	"NPC": 'npc',
	"SHOP": 'shop',
	"GARAGE": 'garage'
}

const UPGRADE_TYPES = {
	"WEAPON": 'weapon',
	"DEFENSE": 'defense',
	"COMMS": 'comms',
	"UTILITY": 'utility'
}

const COST_TYPES = {
	"CASH": 'cash',
	"IRON": 'iron',
	"PLUTONIUM": 'plutonium'
}


const DEFAULT_GREETING_KEY = 'greeting_1'


static func is_player(body: Node2D) -> bool:
	return body.get_groups().has("player")

static func format_with_commas(number: int) -> String:
	var is_negative := number < 0
	var parts := str(abs(number)).split(".")
	var int_part := parts[0]

	for i in range(int_part.length() - 3, 0, -3):
		int_part = int_part.insert(i, ",")

	var result := ("-" if is_negative else "") + int_part
	if parts.size() > 1:
		result += "." + parts[1]
	return result
