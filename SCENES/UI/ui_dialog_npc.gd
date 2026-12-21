extends Control

@onready var anim_player = $AnimationPlayer

@onready var mouth = $"Face/MOUTH"
@onready var mouth_open = $"Face/MOUTH_OPEN"
@onready var eye_l = $"Face/EYE_L"
@onready var eye_r = $"Face/EYE_R"
@onready var eye_l_iris = $"Face/EYE_L/EYE_L_IRIS"
@onready var eye_r_iris = $"Face/EYE_R/EYE_R_IRIS"
@onready var eye_l_lid = $"Face/EYE_L/EYE_L_LID"
@onready var eye_r_lid = $"Face/EYE_R/EYE_R_LID"
@onready var anim_options = $"OPTIONS/AnimationPlayerOptions"
@onready var button_prev = $"SPEECH/BUTTON_PREV"
@onready var button_next = $"SPEECH/BUTTON_NEXT"

const DIALOG_MODES = {
	DIALOG = 'dialog',
	VOCAB = 'vocab'
}

var is_active = false
var is_speaking = false
var dialog_page = 0
var dialog_page_max = 0
var greeting_key = ''
var flag_checks = []
var are_options_open = false
var current_content_id: String
var current_dialog_key: String
var portrait = {}
var dialog = {}
var topic_mode_active = false
var topics = {}

func _ready() -> void:
	visible = false
	Globals.dialog_activated.connect(open_dialog_with_content)
	disable_option_buttons()
	config_topic_mode()
	set_up_topic_btns()

func init_focus():
	$"CloseButton".grab_focus.call_deferred()

func open_dialog_with_content(dialogType: String, contentId: String):
	if (dialogType == GameUtils.DIALOG_TYPES.NPC):
		visible = true
		current_content_id = contentId
		is_active = true
		init_npc()
		set_speech_text('', false)
		anim_player.play('open')
		Globals.set_can_pause(false)
		init_focus()
		await anim_player.animation_finished
		post_init_npc()

func post_init_npc():
	init_dialog()

func init_npc():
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
		flag_checks = json.data.flag_checks
	else:
		push_error("JSON Parse Error: %s at line %d" % [json.get_error_message(), json.get_error_line()])
	$VOCAB_BUTTON/BTN_TOPIC_TOGGLE.config_disabled(true)
	init_portrait()
	blink()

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
		print('ERROR: Missing color: ', portrait.eyes.color)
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
		await get_tree().create_timer(randf_range(0.5, 5.0)).timeout
		eye_l_lid.visible = true
		eye_r_lid.visible = true

		await get_tree().create_timer(randf_range(0.1, 0.5)).timeout
		eye_l_lid.visible = false
		eye_r_lid.visible = false
		if (is_active):
			blink()

func speak(iterations: int):
	if (is_active && iterations >= 0):
		await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
		mouth.visible = false
		mouth_open.visible = true
		await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
		mouth.visible = true
		mouth_open.visible = false
		if (is_active && iterations > 0):
			speak(iterations - 1)
		else:
			set_up_next_prev_buttons()
			await get_tree().create_timer(0.1).timeout
			speak_complete()

func speak_complete():
	if (dialog_page >= dialog_page_max):
		load_dialog_options()

func _on_close_button_button_up() -> void:
	close_dialog()

func close_dialog():
	anim_player.play('close')
	if are_options_open:
		anim_options.play('close')
	await anim_player.animation_finished
	Globals.set_can_pause(true)
	current_content_id = ''
	visible = false
	is_active = false
	get_tree().paused = false

func init_dialog():
	#We can use Globals to track changes to greetings via flags, etc.
	# Every NPC starts with a default greeting of greeting_1
	greeting_key = GameUtils.DEFAULT_GREETING_KEY
	process_flag_checks()
	current_dialog_key = greeting_key
	npc_speech_start()

func process_flag_checks():
	for check in flag_checks:
		if check.flag in Globals.stats.flags and Globals.stats.flags[check.flag]:
			for action in check.actions:
				process_action(action.verb, action.noun)

func process_action(verb: String, noun: String):
	match verb:
		"set_greeting":
			greeting_key = noun
		_:
			print("ERROR: Unknown verb. ", verb)

func disable_option_buttons():
	for i in range(4):
		var option_button = get_node("OPTIONS/OPTION" + str(i + 1))
		option_button.visible = false
		option_button.disabled = true
	
func setup_option_buttons(replies, only_visible: bool):
	for i in range(4):
		var option_button = get_node("OPTIONS/OPTION" + str(i + 1))
		if (replies.size() >= i + 1):
			option_button.text = replies[i].text
			option_button.visible = true
			if (not only_visible):
				option_button.disabled = false
		else:
			option_button.visible = false
			if (not only_visible):
				option_button.disabled = true
	
func load_dialog_options():
	var dialog_obj = dialog[current_dialog_key]
	var replies = dialog_obj.replies
	setup_option_buttons(replies, true)
	$"OPTIONS/OPTION1".grab_focus.call_deferred()
	# Don't openthis if it's already open
	if (!are_options_open):
		anim_options.play('open')
	else:
		print('NOT opening options because they seem to be already open')
		print('..: ?? ', $OPTIONS/OPTION1.visible, ' ', are_options_open)
	await anim_options.animation_finished
	setup_option_buttons(replies, false)
	setup_dialog_mode_toggle()

func dialog_option_selected(idx: int):
	anim_options.play('close')
	init_focus()
	await anim_options.animation_finished
	disable_option_buttons()
	var current_dialog = dialog[current_dialog_key]
	var next_dialog_key = current_dialog.replies[idx].next
	if (next_dialog_key == ''):
		next_dialog_key = greeting_key
	else:
		if (next_dialog_key not in dialog):
			print('ERROR: Dialog Key missing: ', next_dialog_key)
			next_dialog_key = GameUtils.DEFAULT_GREETING_KEY
	current_dialog_key = next_dialog_key
	npc_speech_start()

func npc_speech_start():
	button_prev.visible = false
	button_next.visible = false
	button_prev.disabled = true
	button_next.disabled = true
	dialog_page = 0
	dialog_page_max = dialog[current_dialog_key].text.size() - 1
	npc_speech()

func set_speech_text(new_text: String, animate: bool):
	var label = $"SPEECH/LABEL"
	var processed_text = process_dialog_text(new_text)
	label.text = processed_text
	if (animate):
		label.visible_ratio = 0.0
		var tween := create_tween()
		tween.tween_property(label, "visible_ratio", 1.0, 0.5)

func process_dialog_text(text: String) -> String:
	var regex := RegEx.create_from_string("\\{\\{(.*?)\\}\\}")
	return regex.sub(text, '[url="$1"][color=#25a8ba][b]$1[/b][/color][/url]', true)

func npc_speech():
	var current_dialog = dialog[current_dialog_key]
	set_speech_text(current_dialog.text[dialog_page], true)
	var length_text = current_dialog.text[dialog_page].length()
	var spech_iterations = floori(length_text / 20)
	$SPEECH/ANIM_LIGHTS.play('start')
	speak(spech_iterations)

func set_up_next_prev_buttons():
	if (dialog_page > 0):
		button_prev.visible = true
		button_prev.disabled = false
	else:
		if (button_prev.has_focus()):
			button_next.grab_focus()
		button_prev.visible = false
		button_prev.disabled = true
	if (dialog_page < dialog_page_max):
		button_next.visible = true
		button_next.disabled = false
	else:
		if (button_next.has_focus()):
			button_prev.grab_focus()
		button_next.visible = false
		button_next.disabled = true

func _on_option_1_pressed() -> void:
	dialog_option_selected(0)
func _on_option_2_pressed() -> void:
	dialog_option_selected(1)
func _on_option_3_pressed() -> void:
	dialog_option_selected(2)
func _on_option_4_pressed() -> void:
	dialog_option_selected(3)

func _on_buton_next_pressed() -> void:
	if (dialog_page < dialog_page_max):
		dialog_page += 1
		npc_speech()

func _on_buton_prev_pressed() -> void:
	if (dialog_page > 0):
		dialog_page -= 1
		npc_speech()


func _on_label_meta_clicked(meta: Variant) -> void:
	var word = str(meta)
	Globals.add_vocab(word)

func setup_dialog_mode_toggle():
	$VOCAB_BUTTON/BTN_TOPIC_TOGGLE.config_disabled(false)

func _on_btn_topic_toggle_pressed() -> void:
	topic_mode_active = !topic_mode_active
	print('_on_btn_topic_toggle_pressed ', topic_mode_active)
	config_topic_mode()

func config_topic_mode():
	if (topic_mode_active):
		print('config_topic_mode active')
		set_up_vocab()
		$OPTIONS.visible = false
		are_options_open = false
		$VOCAB.visible = true
	else:
		print('config_topic_mode inactive')
		$OPTIONS.visible = true
		$VOCAB.visible = false
	
func set_up_vocab():
	topics = Globals.stats.player.vocab
	var keys = topics.keys()
	var num_keys = keys.size()
	for i in range(0, 3): 
		var j = i + 1
		var btn = get_node_or_null("VOCAB/TOPIC_BTNS/TOPIC_%d" % j)
		if (i < num_keys):
			btn.text = keys[i]
			btn.visible = true
		else:
			btn.visible = false
	if (topics.size() == 0):
		$VOCAB/NO_TOPICS.visible = true
		$VOCAB/TOPIC_BTNS.visible = false
	else:
		$VOCAB/NO_TOPICS.visible = false
		$VOCAB/TOPIC_BTNS.visible = true
		

func set_up_topic_btns():
	$VOCAB/TOPIC_BTNS/TOPIC_1.pressed.connect(_on_topic_pressed.bind(1))
	$VOCAB/TOPIC_BTNS/TOPIC_2.pressed.connect(_on_topic_pressed.bind(2))
	$VOCAB/TOPIC_BTNS/TOPIC_3.pressed.connect(_on_topic_pressed.bind(3))

func _on_topic_pressed(which: int) -> void:
	var i = which - 1;
	var keys = topics.keys()
	if (i < keys.size()):
		current_dialog_key = keys[i]
		if (!dialog.has(current_dialog_key)):
			current_dialog_key = 'unknown'
		anim_options.play('RESET')
		init_focus()
		await anim_options.animation_finished
		npc_speech_start()
		print('topic_pressed ', current_dialog_key)
		_on_btn_topic_toggle_pressed()

func options_anim_open_complete():
	print('OPTIONS OPEN')
	are_options_open=true

func options_anim_close_complete():
	print('OPTIONS CLOSED')
	are_options_open=false
