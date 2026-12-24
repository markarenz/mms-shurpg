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

const DEFAULT_GREETING_KEY = 'greeting_1'


static func is_player(body: Node2D) -> bool:
	return body.get_groups().has("player")
