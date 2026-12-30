extends Node

# Ephemeral Vars
var player_input_lock = false
var camera_lock = false
var can_pause = true
# Vars that are saved/loaded
var stats = {
	"player": {
		"health": 4,
		"max_health": 4.0,
		"xp": 0,
		"facing": 1,
		"area": 'area_0',
		"area_last": '',
		"vocab": {},
		"inventory": {
			"cash": 100000,
			"iron": 15000,
			"plutonium": 0
		},
	},
	"ship": {
		"light_level": 4,
	},
	"flags": {},
}

signal camera_lock_changed()
signal area_change_triggered()
signal area_changed()
signal player_health_updated(new_health: float)
signal player_death()
signal xp_updated()
# signal ship_light_changed()
signal dialog_activated(dialogType: String, contentId: String)
signal flag_changed(flag_name: String)
signal can_pause_changed(value: bool)
signal vocab_updated(num_words: int)
signal inventory_updated()
signal ship_upgraded_updated()

func set_camera_lock(val: bool) -> void:
	camera_lock = val
	camera_lock_changed.emit()

func add_xp(points: int) -> void:
	stats.player.xp += points
	xp_updated.emit()
	
func init_player():
	stats.player.health = stats.player.max_health
	player_health_change(0)

func player_health_change(value: float) -> void:
	if stats.player.health > 0:
		stats.player.health = clamp(stats.player.health + value, 0, stats.player.max_health)
		player_health_updated.emit(stats.player.health)
		if (stats.player.health <= 0):
			player_input_lock = true
			player_death.emit()

func change_area(next_area_id: String) -> void:
	stats.player.area_last = stats.player.area
	stats.player.area = next_area_id
	area_change_triggered.emit()

func area_change_transition_complete() -> void:
	area_changed.emit()

# func change_player_light(value: int) -> void:
# 	stats.ship.light = value
# 	ship_light_changed.emit()

#func clearInputs() -> void:
	#for action in InputMap.get_actions():
		#Input.action_release(action)

func activate_dialog(dialogType: String, contentId: String):
	dialog_activated.emit(dialogType, contentId)

func set_flag(flag: String, value: bool) -> void:
	stats.flags[flag] = value
	flag_changed.emit(flag)

func get_flag(flag: String) -> bool:
	return stats.flags[flag]

func set_can_pause(value: bool) -> void:
	can_pause = (value)
	can_pause_changed.emit(can_pause)

func add_vocab(value: String) -> void:
	stats.player.vocab[value] = true
	vocab_updated.emit(stats.player.vocab.size())

func update_inventory_item_qty(key: String, d_qty: int) -> void:
	stats.player.inventory[key] += d_qty
	inventory_updated.emit()

func check_inventory_qty(key: String, qty: int) -> bool:
	return Globals.stats.player.inventory[key] >= qty

func update_ship_upgrade(key: String) -> void:
	stats.ship[key] = true
	ship_upgraded_updated.emit()

func check_ship_upgrade(key: String) -> bool:
	return bool(stats.ship.get(key, false))

func get_light_level() -> int:
	var light_level = 1
	if "utility__light_1" in stats.ship:
		light_level += 1
	if "utility__light_2" in stats.ship:
		light_level += 1
	return light_level
