# pause.gd

extends Node2D

@export var is_paused = false
var can_pause = true

func _ready() -> void:
	Globals.can_pause_changed.connect(can_pause_changed)

func _process(_delta: float) -> void:
	if (can_pause && Input.is_action_just_pressed("pause")):
		if (is_paused):
			is_paused = false
			visible = false
			get_tree().paused = false
		else:
			is_paused = true
			visible = true
			get_tree().paused = true

func can_pause_changed(value: bool):
	can_pause = value
