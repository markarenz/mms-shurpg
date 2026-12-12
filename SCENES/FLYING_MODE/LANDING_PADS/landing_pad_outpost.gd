class_name Outpost
extends StaticBody2D

@export var outpost_type = GameUtils.DIALOG_TYPES.NPC
@export var npc_id = ''

@onready var animation_player = $AnimationPlayer

func _on_area_process_trigger_body_entered(body: Node2D) -> void:
	if (GameUtils.is_player):
		animation_player.play('close')
		body.clear_movement()
		get_tree().paused = true
		await animation_player.animation_finished
		activateOutpost()

func _on_area_process_trigger_body_exited(_body: Node2D) -> void:
	animation_player.play_backwards('close')

func activateOutpost():
	Globals.activate_dialog(outpost_type, npc_id)
