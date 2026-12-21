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

const DIALOG_TYPES = {
	"NPC": 'npc',
	"SHOP": 'shop'
}
const DEFAULT_GREETING_KEY = 'greeting_1'

const PORTRAIT_COLORS = {
	"skin-light": "c9a281",
	"skin-medium": "8f5727",
	"eyes-blue": "a7b5f0",
	"eyes-green": "63D691",
	"eyes-brown": "9e5318",
	"hair-brown": "9e5318"
}

static func is_player(body: Node2D) -> bool:
	return body.get_groups().has("player")
