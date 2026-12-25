extends Button

@onready var anim = $ANIM

var highlight_open = false

const BUTTON_STATES = {
	"DEFAULT": 'default',
	"HOVER": "hover",
	"FOCUS": 'focus',
	"PRESSED": 'pressed'
}
const LINE_COLORS = {
	"DEFAULT": Color.TRANSPARENT,
	"HOVER": GameUtils.COLORS.PRIMARY_75,
	"FOCUS": GameUtils.COLORS.PRIMARY_50,
	"PRESSED": GameUtils.COLORS.PRIMARY,
}
var buttonState = BUTTON_STATES.DEFAULT

func _ready() -> void:
	configButtonState(BUTTON_STATES.DEFAULT)

func configButtonState(newState: String):
	if (!highlight_open && buttonState != newState && newState != BUTTON_STATES.DEFAULT):
		anim.play('open')
		highlight_open = true
	if (highlight_open && buttonState != newState && newState == BUTTON_STATES.DEFAULT):
		anim.play('close')
		highlight_open = false
	buttonState = newState
	var line = $LINE
	if (buttonState == BUTTON_STATES.DEFAULT):
		pass
	else:
		if (buttonState == BUTTON_STATES.HOVER):
			line.color = LINE_COLORS.HOVER
		if (buttonState == BUTTON_STATES.FOCUS):
			line.color = LINE_COLORS.FOCUS
		if (buttonState == BUTTON_STATES.PRESSED):
			line.color = LINE_COLORS.PRESSED

func _on_focus_exited() -> void:
	if(buttonState == BUTTON_STATES.FOCUS):
		configButtonState(BUTTON_STATES.DEFAULT)

func _on_focus_entered() -> void:
	if(buttonState != BUTTON_STATES.PRESSED):
		configButtonState(BUTTON_STATES.FOCUS)

func _on_mouse_entered() -> void:
	configButtonState(BUTTON_STATES.HOVER)

func _on_mouse_exited() -> void:
	if(buttonState == BUTTON_STATES.HOVER):
		configButtonState(BUTTON_STATES.DEFAULT)


func _on_button_down() -> void:
	configButtonState(BUTTON_STATES.PRESSED)
