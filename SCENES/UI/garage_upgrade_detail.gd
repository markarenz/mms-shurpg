extends Control

const upgrades_content = {
	weapon = {
		'1' = {
			id = 'weapon__spread',
			label = 'Spread Gun',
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
			label = 'Fat Laser',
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
			label = 'Nuke',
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
			label = 'Extra Health',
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
			label = 'Even More Health',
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
			label = 'Ironsides',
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
			label = 'Access Jammer',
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
			label = 'Signal Forger',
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
			label = 'Access Decryptor',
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
			label = 'Light',
			anim = 'utility__light_1',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 20000
				},
			]
		},
		'2' = {
			id = 'utility__tractor',
			label = 'Tractor',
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
			label = 'Sun Gun',
			anim = 'utility__light_2',
			cost = [
				{
					type = GameUtils.COST_TYPES.CASH,
					amount = 200000
				},
			]
		},
	}
}

const DOT_FRAMES = {
	"ON" = 31,
	"OFF" = 30
}

@export var upgrade_type: String = GameUtils.UPGRADE_TYPES.WEAPON

var active_panel = 1

func _ready() -> void:
	set_up_header_btns()
	init()

func init():
	#LOAD CONTENT for all 3
	check_if_can_buy()
	set_content()
	active_panel = 1
	var newButtonPlayer = get_node_or_null("BTN_UPGRADE_" + str(active_panel) + "/AnimationPlayer_" + str(active_panel))
	if (newButtonPlayer):
		newButtonPlayer.play('open')
	

func set_up_header_btns():
	$BTN_UPGRADE_1.pressed.connect(_on_btn_upgrade_pressed.bind(1))
	$BTN_UPGRADE_2.pressed.connect(_on_btn_upgrade_pressed.bind(2))
	$BTN_UPGRADE_3.pressed.connect(_on_btn_upgrade_pressed.bind(3))

func set_header_dots():
	for i in range(3):
		var id = upgrades_content[upgrade_type][str(i + 1)].id
		var dot = get_node_or_null("BTN_UPGRADE_" + str(i + 1) + "/DOT")
		if (Globals.check_ship_upgrade(id)):
			dot.frame=DOT_FRAMES.ON
		else:
			dot.frame=DOT_FRAMES.OFF

func check_if_can_buy():
	var upgrade_details = get_upgrade_details()
	var can_buy = true
	if Globals.check_ship_upgrade(upgrade_details.id):
		can_buy = false
	for cost_item in upgrade_details.cost:
		if (!Globals.check_inventory_qty(cost_item.type, cost_item.amount)):
			can_buy = false
	$BTN_BUY.disabled = !can_buy

func purchase():
	var upgrade_details = get_upgrade_details()
	Globals.update_ship_upgrade(upgrade_details.id)
	for cost_item in upgrade_details.cost:
		Globals.update_inventory_item_qty(cost_item.type, -1 * cost_item.amount)
	set_content()
	check_if_can_buy()

func _on_btn_upgrade_pressed(idx: int):
	if (active_panel == idx ):
		return
	var old_active_panel = active_panel
	active_panel = idx
	var oldButtonPlayer = get_node_or_null("BTN_UPGRADE_" + str(old_active_panel) + "/AnimationPlayer_" + str(old_active_panel))
	if (oldButtonPlayer):
		oldButtonPlayer.play('close')
	var newButtonPlayer = get_node_or_null("BTN_UPGRADE_" + str(active_panel) + "/AnimationPlayer_" + str(active_panel))
	if (newButtonPlayer):
		newButtonPlayer.play('open')
	set_content()
	check_if_can_buy()

func set_content():
	var upgrade_details = get_upgrade_details()
	$LABEL_UPGRADE.text = upgrade_details.label
	# TODO: ANIM
	
	var cost_str = ''
	for cost_item in upgrade_details.cost:
		if (cost_item.type == GameUtils.COST_TYPES.CASH):
			cost_str += '◊ ' + GameUtils.format_with_commas(cost_item.amount) + '\n'
		else:
			cost_str += GameUtils.format_with_commas(cost_item.amount) + ' units ' + cost_item.type.capitalize() + '\n'
	$LABEL_COST.text = cost_str
	set_header_dots()

func get_upgrade_details():
	return upgrades_content[upgrade_type][str(active_panel)]
	
	
