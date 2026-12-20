extends TextureButton

var num_words = 0

func _ready() -> void:
	Globals.vocab_updated.connect(on_vocab_update)

func on_vocab_update(new_num_words: int):
	if (new_num_words > num_words):
		$ANIM.play('explode')
	num_words = new_num_words
	$LABEL.text = str(num_words)

func config_disabled(value: bool):
	disabled = value
	if disabled:
		modulate.a = 0.25
		mouse_default_cursor_shape = Control.CURSOR_ARROW
	else:
		modulate.a = 1.0
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
