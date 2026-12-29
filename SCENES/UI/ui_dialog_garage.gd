extends Control

@onready var anim_player = $AnimationPlayer
@onready var ship_rot = $SHIP_ROT

const max_ship_state = 4

var is_active = false
var ship_state = 1
var interaction_lockout = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	Globals.dialog_activated.connect(open_dialog_with_content)


func open_dialog_with_content(dialogType: String, contentId: String):
	if (dialogType != GameUtils.OUTPOST_TYPES.GARAGE):
		return
	ship_state = 1
	
	anim_player.play('open')
	Globals.set_can_pause(false)
	init_focus()
	await anim_player.animation_finished
	is_active = true

func init_focus():
	$CloseButton.grab_focus.call_deferred()

func _on_close_button_pressed() -> void:
	close_dialog()

func close_dialog():
	if (!is_active):
		return
	anim_player.play('close')
	await anim_player.animation_finished
	Globals.set_can_pause(true)
	visible = false
	is_active = false
	get_tree().paused = false

func play_intro_ship_anim():
	ship_rot.play('INTRO')
	await get_tree().create_timer(0.3).timeout
	$FEATURES/FEATURE_WEAPONS.visible = true
	$FEATURES/FEATURE_DEFENSE.visible = true
	$FEATURES/FEATURE_DEFENSE.modulate = Color.TRANSPARENT
	$FEATURES/FEATURE_COMMS.visible = true
	$FEATURES/FEATURE_COMMS.modulate = Color.TRANSPARENT
	$FEATURES/FEATURE_UTILITY.visible = true
	$FEATURES/FEATURE_UTILITY.modulate = Color.TRANSPARENT

	print('playing backwards close for weapons - visible: ', $FEATURES/FEATURE_WEAPONS.visible, ' mod: ', $FEATURES/FEATURE_WEAPONS.modulate)
	$FEATURES/FEATURE_WEAPONS/AnimationPlayer.play_backwards('close')

func change_ship_state(dir: int) -> void:
	if (interaction_lockout):
		return
	interaction_lockout = true
	var old_ship_state = ship_state
	ship_state += dir
	if (ship_state < 1):
		ship_state = max_ship_state
	if (ship_state > max_ship_state):
		ship_state = 1
	var anim_to_play = 'ship_' + str(old_ship_state) + '_to_' + str(ship_state)
	ship_rot.play(anim_to_play)
	print('> old: ', old_ship_state, ' new: ', ship_state)
	if (ship_state == 1):
		if (dir > 0):
			$FEATURES/FEATURE_WEAPONS/AnimationPlayer.play_backwards('close')
		else:
			$FEATURES/FEATURE_WEAPONS/AnimationPlayer.play('open')
	if (old_ship_state == 1):
		if (dir > 0):
			$FEATURES/FEATURE_WEAPONS/AnimationPlayer.play_backwards('open')
		else:
			$FEATURES/FEATURE_WEAPONS/AnimationPlayer.play('close')
	if (ship_state == 2):
		if (dir > 0):
			$FEATURES/FEATURE_DEFENSE/AnimationPlayer.play_backwards('close')
		else:
			$FEATURES/FEATURE_DEFENSE/AnimationPlayer.play('open')
	if (old_ship_state == 2):
		if (dir > 0):
			$FEATURES/FEATURE_DEFENSE/AnimationPlayer.play_backwards('open')
		else:
			$FEATURES/FEATURE_DEFENSE/AnimationPlayer.play('close')
	if (ship_state == 3):
		if (dir > 0):
			$FEATURES/FEATURE_COMMS/AnimationPlayer.play_backwards('close')
		else:
			$FEATURES/FEATURE_COMMS/AnimationPlayer.play('open')
	if (old_ship_state == 3):
		if (dir > 0):
			$FEATURES/FEATURE_COMMS/AnimationPlayer.play_backwards('open')
		else:
			$FEATURES/FEATURE_COMMS/AnimationPlayer.play('close')
	if (ship_state == 4):
		if (dir > 0):
			$FEATURES/FEATURE_UTILITY/AnimationPlayer.play_backwards('close')
		else:
			$FEATURES/FEATURE_UTILITY/AnimationPlayer.play('open')
	if (old_ship_state == 4):
		if (dir > 0):
			$FEATURES/FEATURE_UTILITY/AnimationPlayer.play_backwards('open')
		else:
			$FEATURES/FEATURE_UTILITY/AnimationPlayer.play('close')
		
	await ship_rot.animation_finished
	interaction_lockout = false

func _on_btn_next_pressed() -> void:
	change_ship_state(1)

func _on_btn_prev_pressed() -> void:
	change_ship_state(-1)
