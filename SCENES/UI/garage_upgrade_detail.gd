extends Control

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
		var upgrade_details = GameUtils.UPGRADES_CONTENT[upgrade_type][str(i + 1)]
		var dot = get_node_or_null("BTN_UPGRADE_" + str(i + 1) + "/DOT")
		var lock = get_node_or_null("BTN_UPGRADE_" + str(i + 1) + "/LOCK")
		if (Globals.check_ship_upgrade(upgrade_details.id)):
			dot.frame=DOT_FRAMES.ON
		else:
			dot.frame=DOT_FRAMES.OFF
		var locked = false
		for required_id in upgrade_details.required:
			if !Globals.check_ship_upgrade(required_id):
				locked = true
		lock.visible = locked

func check_if_can_buy():
	var upgrade_details = get_upgrade_details()
	var can_buy = true
	if Globals.check_ship_upgrade(upgrade_details.id):
		can_buy = false

	for required_id in upgrade_details.required:
		if !Globals.check_ship_upgrade(required_id):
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
	$LABEL_DESCRIPTION.text = upgrade_details.description
	# TODO: ANIM
	if (upgrade_type == 'weapon'):
		var anim_name = upgrade_type + '_' + str(active_panel)
		$IMG.play(anim_name)
	else:
		$IMG.play('UNKNOWN')
	var cost_str = ''
	for cost_item in upgrade_details.cost:
		if (cost_item.type == GameUtils.COST_TYPES.CASH):
			cost_str += '◊ ' + GameUtils.format_with_commas(cost_item.amount) + '\n'
		else:
			cost_str += GameUtils.format_with_commas(cost_item.amount) + ' units ' + cost_item.type.capitalize() + '\n'
	$LABEL_COST.text = cost_str
	set_header_dots()

func get_upgrade_details():
	return GameUtils.UPGRADES_CONTENT[upgrade_type][str(active_panel)]
