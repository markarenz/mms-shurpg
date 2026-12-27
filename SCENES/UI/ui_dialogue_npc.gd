extends Control

@onready var anim_player = $AnimationPlayer

@onready var mouth = $"Face/MOUTH"
@onready var mouth_open = $"Face/MOUTH_OPEN"
@onready var head = $"Face/HEAD"
@onready var nose = $"Face/NOSE"
@onready var neck = $"Face/NECK"
@onready var eye_l = $"Face/EYE_L"
@onready var eye_r = $"Face/EYE_R"
@onready var eye_l_iris = $"Face/EYE_L/EYE_L_IRIS"
@onready var eye_r_iris = $"Face/EYE_R/EYE_R_IRIS"
@onready var eye_l_lid = $"Face/EYE_L_LID"
@onready var eye_r_lid = $"Face/EYE_R_LID"
@onready var anim_options = $"OPTIONS/AnimationPlayerOptions"
@onready var brow_l = $"Face/BROW_L"
@onready var brow_r = $"Face/BROW_R"
@onready var hair_back = $"Face/HAIR_BACK"
@onready var hair_front = $"Face/HAIR_FRONT"
@onready var torso = $"Face/TORSO"
@onready var extras1 = $"Face/EXTRAS1"
@onready var extras2 = $"Face/EXTRAS2"

@onready var button_prev = $"SPEECH/BUTTON_PREV"
@onready var button_next = $"SPEECH/BUTTON_NEXT"


const DIALOGUE_MODES = {
	DIALOGUE = 'dialogue',
	VOCAB = 'vocab'
}

const FLIP_SCALE_VALUES = {
	true: - 1,
	false: 1
}

const PORTRAIT_COLORS = {
	SKIN_LIGHT = "e0d8d2",
	SKIN_MEDIUM = "c9a281",
	SKIN_DARK = "84674d",
	SKIN_BLUE = "5b7fa6",
	
	EYES_BLUE = "a7b5f0",
	EYES_GREEN = "63D691",
	EYES_BROWN = "9e5318",
	EYES_GREY = "cccccc",
	EYES_PURPLE = "9e5318",

	HAIR_BROWN = "9e5318",
	HAIR_BLONDE = "eca943",
	HAIR_DARK = "533709",
	HAIR_GREY = "999999",
	HAIR_BLUE = "49698c",
	HAIR_GREEN = "2a9640",
	HAIR_RED = "db3532",

	GREEN = "2a9640",
	RED = "db3532",
	RED_25 = "db353240",
	BLUE = "49698c",
	WHITE = 'ffffff',
	BLACK = "222222"
}

const HEAD_FRAME = {
	DEFAULT = 0,
	CHIN = 1,
	JOWLS = 2
}

const TORSO_FRAME = {
	BUTTON_DOWN = 1,
	T_SHIRT = 2,
	SPACE_SUIT = 3,
}

const HAIR_BACK_FRAME = {
	SHORT_PART = 0,
	LONG_BANGS = 1,
	LONG_PART = 1,
	LONG_PART_SIDE = 1,
	TUFTS = 2,
	SPIKES = 3,
	THIN = 4,
	BALD = 4
}
const HAIR_FRONT_FRAME = {
	SHORT_PART = 6,
	LONG_BANGS = 8,
	LONG_PART = 7,
	LONG_PART_SIDE = 6,
	TUFTS = 10,
	SPIKES = 4,
	THIN = 10,
	BALD = 4
}

const EYES_FRAME = {
	DEFAULT = 0,
	SAD = 1,
	ANGRY = 2,
	IRIS = 3,
	LID = 4
}

const BROWS_FRAME = {
	THICK = 0,
	SHORT = 1,
	THIN = 2,
	GLAM = 3
}

const MOUTH_FRAME = {
	OPEN = 0,
	SMILE = 1,
	FROWN = 2,
	PURSE = 3,
	SMIRK = 4
}

const NOSE_FRAME = {
	DEFAULT = 0,
	WIDE = 1,
	NARROW = 2,
	NOSTRILS = 3
}

const EXTRAS_FRAME = {
	BEARD = 1,
	STACHE = 2,
	EYE_PATCH = 3,
	BLUSH = 4,
	GLASSES = 5 # FULL COLOR
}

var is_active = false
var is_speaking = false
var dialogue_page = 0
var dialogue_page_max = 0
var greeting_key = ''
var flag_checks = []
var are_options_open = false
var current_content_id: String
var current_dialogue_key: String
var portrait = {}
var dialogue = {}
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
	if (dialogType == GameUtils.OUTPOST_TYPES.NPC):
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
	init_dialogue()

func init_npc():
	var file_path = 'res://SCENES/NPCs/data/' + current_content_id + '.json'
	if not FileAccess.file_exists(file_path):
		push_error("Dialogue file not found: " + file_path)
		return

	var file := FileAccess.open(file_path, FileAccess.READ)
	var json_text := file.get_as_text()
	
	var json := JSON.new()
	var error := json.parse(json_text)
	if error == OK and json.data is Dictionary:
		portrait = json.data.portrait
		dialogue = json.data.dialogue
		flag_checks = json.data.flag_checks
	else:
		push_error("JSON Parse Error: %s at line %d" % [json.get_error_message(), json.get_error_line()])
	$VOCAB_BUTTON/BTN_TOPIC_TOGGLE.config_disabled(true)
	init_portrait()
	blink()

func init_portrait():
	# Head
	head.frame = HEAD_FRAME.get(portrait.head.type, 0)
	var skin_color = PORTRAIT_COLORS.get(portrait.head.color, PORTRAIT_COLORS['SKIN_LIGHT'])
	head.modulate = Color(skin_color)
	nose.modulate = Color(skin_color)
	neck.modulate = Color(skin_color)

	# Hair
	var hair_color = PORTRAIT_COLORS.get(portrait.hair.color, PORTRAIT_COLORS['SKIN_LIGHT'])
	hair_back.frame = HAIR_BACK_FRAME.get(portrait.hair.type, 0)
	hair_front.frame = HAIR_FRONT_FRAME.get(portrait.hair.type, 0)
	hair_back.modulate = Color(hair_color)
	hair_front.modulate = Color(hair_color)
	hair_front.scale.x = FLIP_SCALE_VALUES[portrait.hair.flip_h]
	hair_back.scale.x = FLIP_SCALE_VALUES[portrait.hair.flip_h]

	# Brows
	brow_l.frame = BROWS_FRAME.get(portrait.brows.type, 0)
	brow_r.frame = BROWS_FRAME.get(portrait.brows.type, 0)
	brow_l.modulate = Color(hair_color)
	brow_r.modulate = Color(hair_color)
	brow_l.scale.x = FLIP_SCALE_VALUES[portrait.brows.flip_h]
	brow_r.scale.x = FLIP_SCALE_VALUES[portrait.brows.flip_h]

	# Torso
	torso.frame = TORSO_FRAME.get(portrait.torso.type, 0)
	torso.modulate = PORTRAIT_COLORS.get(portrait.torso.color, PORTRAIT_COLORS['GREEN'])

	# First two eye sprites are reserved, bump 2 to +1
	eye_l.frame = EYES_FRAME.get(portrait.eyes.type, 0)
	eye_r.frame = EYES_FRAME.get(portrait.eyes.type, 0)
	var eye_color = PORTRAIT_COLORS.get(portrait.eyes.color, 'bb0022')
	eye_l_iris.modulate = eye_color
	eye_r_iris.modulate = eye_color
	eye_l_lid.visible = false
	eye_r_lid.visible = false
	
	# Mouth
	mouth.frame = MOUTH_FRAME.get(portrait.mouth.type, 1)

	# Nose
	nose.frame = NOSE_FRAME.get(portrait.nose.type, 0)

	# Extras - Supports 2 layers of extras for now.
	if (portrait.extras[0]):
		extras1.visible = true
		extras1.frame = EXTRAS_FRAME.get(portrait.extras[0].type, 0)
		extras1.modulate = PORTRAIT_COLORS.get(portrait.extras[0].color, Color(1, 1, 1))
	else:
		extras1.visible = false
	if (portrait.extras[1]):
		extras2.visible = true
		extras2.frame = EXTRAS_FRAME.get(portrait.extras[1].type, 0)
		extras2.modulate = PORTRAIT_COLORS.get(portrait.extras[1].color, Color(1, 1, 1))
	else:
		extras2.visible = false

func blink():
	if (is_active):
		await get_tree().create_timer(randf_range(0.5, 5.0)).timeout
		eye_l.visible = false
		eye_r.visible = false
		eye_l_lid.visible = true
		eye_r_lid.visible = true

		await get_tree().create_timer(randf_range(0.1, 0.5)).timeout
		eye_l.visible = true
		eye_r.visible = true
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
	if (dialogue_page >= dialogue_page_max):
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

func init_dialogue():
	#We can use Globals to track changes to greetings via flags, etc.
	# Every NPC starts with a default greeting of greeting_1
	greeting_key = GameUtils.DEFAULT_GREETING_KEY
	process_flag_checks()
	current_dialogue_key = greeting_key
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
	var dialogue_obj = dialogue[current_dialogue_key]
	var replies = dialogue_obj.replies
	setup_option_buttons(replies, true)
	$"OPTIONS/OPTION1".grab_focus.call_deferred()
	# Don't openthis if it's already open
	if (!are_options_open):
		anim_options.play('open')
	else:
		print('WARN: NOT opening options because they seem to be already open')
	await anim_options.animation_finished
	setup_option_buttons(replies, false)
	setup_dialog_mode_toggle()

func dialog_option_selected(idx: int):
	anim_options.play('close')
	init_focus()
	await anim_options.animation_finished
	disable_option_buttons()
	var current_dialogue = dialogue[current_dialogue_key]
	var next_dialog_key = current_dialogue.replies[idx].next
	if (next_dialog_key == ''):
		next_dialog_key = greeting_key
	else:
		if (next_dialog_key not in dialogue):
			print('ERROR: Dialogue Key missing: ', next_dialog_key)
			next_dialog_key = GameUtils.DEFAULT_GREETING_KEY
	current_dialogue_key = next_dialog_key
	npc_speech_start()

func npc_speech_start():
	button_prev.visible = false
	button_next.visible = false
	button_prev.disabled = true
	button_next.disabled = true
	dialogue_page = 0
	dialogue_page_max = dialogue[current_dialogue_key].text.size() - 1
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
	var current_dialogue = dialogue[current_dialogue_key]
	set_speech_text(current_dialogue.text[dialogue_page], true)
	var length_text = current_dialogue.text[dialogue_page].length()
	var spech_iterations = floori(length_text / 20)
	$SPEECH/ANIM_LIGHTS.play('start')
	speak(spech_iterations)

func set_up_next_prev_buttons():
	if (dialogue_page > 0):
		button_prev.visible = true
		button_prev.disabled = false
	else:
		if (button_prev.has_focus()):
			button_next.grab_focus()
		button_prev.visible = false
		button_prev.disabled = true
	if (dialogue_page < dialogue_page_max):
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
	if (dialogue_page < dialogue_page_max):
		dialogue_page += 1
		npc_speech()

func _on_buton_prev_pressed() -> void:
	if (dialogue_page > 0):
		dialogue_page -= 1
		npc_speech()


func _on_label_meta_clicked(meta: Variant) -> void:
	var word = str(meta)
	Globals.add_vocab(word)

func setup_dialog_mode_toggle():
	$VOCAB_BUTTON/BTN_TOPIC_TOGGLE.config_disabled(false)

func _on_btn_topic_toggle_pressed() -> void:
	topic_mode_active = !topic_mode_active
	config_topic_mode()

func config_topic_mode():
	if (topic_mode_active):
		set_up_vocab()
		$OPTIONS.visible = false
		are_options_open = false
		$VOCAB.visible = true
	else:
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
		current_dialogue_key = keys[i]
		if (!dialogue.has(current_dialogue_key)):
			current_dialogue_key = 'unknown'
		anim_options.play('RESET')
		init_focus()
		await anim_options.animation_finished
		npc_speech_start()
		_on_btn_topic_toggle_pressed()

func options_anim_open_complete():
	are_options_open = true

func options_anim_close_complete():
	are_options_open = false
