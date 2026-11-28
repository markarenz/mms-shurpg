extends StaticBody2D

@export var next_area_id = ''

@onready var animation_player = $AnimationPlayer

func _on_area_process_trigger_body_entered(body: Node2D) -> void:
	if (GameUtils.is_player):
		animation_player.play('close')
		var facing = Globals.stats.player.facing

		#body.clear_movement()
		#Globals.set_camera_lock(true)
		#get_tree().paused = true
		#animation_player.play("active")
		#await animation_player.animation_finished
		#Globals.change_area(next_area_id)

func _on_area_process_trigger_body_exited(body: Node2D) -> void:
	animation_player.play_backwards('close')
