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


const UPGRADES_CONTENT = {
	weapon = {
		'1' = {
			id = 'weapon__spread',
			required = [],
			label = 'Spread Gun',
			description = 'Aiming is overrated.',
			anim = 'weapon__spread',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 15000
				},
				{
					type = GameUtils.COST_TYPES.IRON,
					amount = 200
				},
			]
		},
		'2' = {
			id = 'weapon__fat_laser',
			required = ['weapon__spread'],
			label = 'Fat Laser',
			description = 'Large and in charge.',
			anim = 'weapon__fat_laser',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 132000
				},
				{
					type = GameUtils.COST_TYPES.IRON,
					amount = 3000
				},
			]
		},
		'3' = {
			id = 'weapon__nuke',
			required = ['weapon__spread', 'weapon__fat_laser'],
			label = 'Nuke',
			description = 'Makes stuff go boom.',
			anim = 'weapon__nuke',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 99900000
				},
				{
					type = GameUtils.COST_TYPES.PLUTONIUM,
					amount = 39000
				},
			]
		},
	},
	defense = {
		'1' = {
			id = 'defense__health_1',
			required = [],
			label = 'Extra Health',
			description = 'Lorem ipsum dolor sit amet.',
			anim = 'defense__health_1',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 20000
				},
			]
		},
		'2' = {
			id = 'defense__health_2',
			required = ['defense__health_1'],
			label = 'Even More Health',
			description = 'Lorem ipsum dolor sit amet.',
			anim = 'defense__health_2',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 200000
				},
			]
		},
		'3' = {
			id = 'defense__health_3',
			required = ['defense__health_1', 'defense__health_2'],
			label = 'Ironsides',
			description = 'Lorem ipsum dolor sit amet.',
			anim = 'defense__health_3',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 20000000
				},
			]
		},
	},
	comms = {
		'1' = {
			id = 'comms__access_c',
			required = [],
			label = 'Access Jammer',
			description = 'Defeat lax security.',
			anim = 'comms__access_c',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 20000
				},
			]
		},
		'2' = {
			id = 'comms__access_b',
			required = ['comms__access_c'],
			label = 'Signal Forger',
			description = 'Tap, tap, tap. I\'m in.',
			anim = 'comms__access_b',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 200000
				},
			]
		},
		'3' = {
			id = 'comms__access_a',
			required = ['comms__access_c', 'comms__access_b'],
			label = 'Access Decryptor',
			description = 'Nobody can stop you now.',
			anim = 'comms__access_a',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 20000000
				},
			]
		},
	},
	utility = {
		'1' = {
			id = 'utility__light_1',
			required = [],
			label = 'Light Upgrade',
			description = 'Cast a wider beam.',
			anim = 'utility__light_1',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 2000
				},
			]
		},
		'2' = {
			id = 'utility__tractor',
			required = ['utility__light_1'],
			label = 'Tractor Pull',
			description = 'Become more attractive.',
			anim = 'utility__tractor',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 20000000
				},
			]
		},
		'3' = {
			id = 'utility__light_2',
			required = ['utility__light_1', 'utility__tractor'],
			label = 'Solar Flare',
			description = 'Light up the night all around.',
			anim = 'utility__light_2',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 2000
				},
			]
		},
	}
}
