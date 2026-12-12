extends Control

@onready var anim_player = $AnimationPlayer

@onready var eye_l = $"Face/EYE_L"
@onready var eye_r = $"Face/EYE_R"
@onready var eye_l_iris = $"Face/EYE_L/EYE_L_IRIS"
@onready var eye_r_iris = $"Face/EYE_R/EYE_R_IRIS"
@onready var eye_l_lid = $"Face/EYE_L/EYE_L_LID"
@onready var eye_r_lid = $"Face/EYE_R/EYE_R_LID"

var is_active = false
var current_content_id: String
var portrait = {}
var dialog = {}

func _ready() -> void:
	visible = false
	Globals.dialog_activated.connect(open_dialog_with_content)

func open_dialog_with_content(dialogType: String, contentId: String):
	if (dialogType == GameUtils.DIALOG_TYPES.NPC):
		visible = true
		var label = $Label
		current_content_id = contentId
		label.text = 'NPC: ' + contentId
		is_active = true
		init_npc()
		anim_player.play('open')

func init_npc():
	print("current_content_id: ", current_content_id)
	var file_path = 'res://SCENES/NPCs/data/' + current_content_id + '.json'
	if not FileAccess.file_exists(file_path):
		push_error("Dialog file not found: " + file_path)
		return

	var file := FileAccess.open(file_path, FileAccess.READ)
	var json_text := file.get_as_text()
	
	var json := JSON.new()
	var error := json.parse(json_text)
	if error == OK and json.data is Dictionary:
		portrait = json.data.portrait
		dialog = json.data.dialog
	else:
		push_error("JSON Parse Error: %s at line %d" % [json.get_error_message(), json.get_error_line()])

	init_portrait()
	blink()
	# start blink timer
	# Init dialog tree

func init_portrait():
	# Head
		#Type
		#Skin Color
	# Hair
		# Back of hair
			# Type
			# Color
		# Front of hair
			# Type
			# Color
	# Brows
		# Type
		# Flip H
		# Color (use hair color)
	# Facial Hair
		# Type
		# Color (use hair color)
	# Eyes
	eye_l_lid.visible = false
	eye_r_lid.visible = false

	# First two eye sprites are reserved, bump 2 to +1
	if portrait.eyes.type > 0:
		eye_l.frame = portrait.eyes.type + 1
		eye_r.frame = portrait.eyes.type + 1
	else:
		eye_l.frame = 0
		eye_r.frame = 0
	var eye_color = Color('bb0022') # Default if color lookup fails
	if portrait.eyes.color in GameUtils.PORTRAIT_COLORS:
		eye_color = Color(GameUtils.PORTRAIT_COLORS[portrait.eyes.color])
	else:
		print('Missing color: ', portrait.eyes.color)
	eye_l_iris.modulate = eye_color
	eye_r_iris.modulate = eye_color

	# Mouth
		# Type
	# Nose
	var nose = $"Face/NOSE"
	if portrait.nose.type > 0:
		nose.frame = portrait.nose.type - 1
	else:
		nose.frame = 0
	# Facepaint
		# Type
		# Color
	# Accessories
		# Types (list)

func blink():
	if (is_active):
		print("Starting action")
		# Randomize delay
		await get_tree().create_timer(randf_range(0.5, 5.0)).timeout
		# Close eyes
		eye_l_lid.visible = true
		eye_r_lid.visible = true

		# Randomize eyes shut time
		await get_tree().create_timer(randf_range(0.1, 0.5)).timeout
		eye_l_lid.visible = false
		eye_r_lid.visible = false
		if (is_active):
			blink()


func _on_close_button_button_up() -> void:
	close_dialog()

func close_dialog():
	anim_player.play('close')
	await anim_player.animation_finished
	current_content_id = ''
	visible = false
	is_active = false
	get_tree().paused = false
