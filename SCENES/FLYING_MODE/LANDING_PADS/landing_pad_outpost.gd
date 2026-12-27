class_name Outpost
extends StaticBody2D

@export var outpost_type = GameUtils.OUTPOST_TYPES.NPC
@export var npc_id = ''
@export var color_fill: Color = Color.WHITE

@onready var animation_player = $AnimationPlayer

func _ready() -> void:
	var display_house = $HOUSE
	var display_garage = $GARAGE
	var display_shop = $SHOP
	display_house.visible = false
	display_garage.visible = false
	display_shop.visible = false
	match outpost_type:
		GameUtils.OUTPOST_TYPES.GARAGE:
			display_garage.visible = true
			$GARAGE/FILL.modulate = color_fill
		GameUtils.OUTPOST_TYPES.NPC:
			display_house.visible = true
			$HOUSE/FILL.modulate = color_fill
		GameUtils.OUTPOST_TYPES.SHOP:
			display_shop.visible = true
			#$SHOP/FILL.modulate = color_fill
		_:
			print("ERROR: Unknown outpost type. ", outpost_type)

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
