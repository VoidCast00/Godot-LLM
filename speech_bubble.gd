class_name SpeechBubble
extends Node2D
## A text block that pops up above whoever it's attached to.
## Usage:  $SpeechBubble.say("Hello!")

@export var max_width: float = 220.0     ## text wraps after this many pixels
@export var duration: float = 4.0        ## seconds before it hides (0 = stay until hide())

@onready var panel: PanelContainer = $Panel
@onready var label: Label = $Panel/Label
@onready var timer: Timer = $Timer


func _ready() -> void:
	hide()
	timer.timeout.connect(hide)


func say(text: String) -> void:
	label.text = text

	# Shrink to the text, but wrap long text at max_width
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var width := minf(text_width + 1.0, max_width)
	label.custom_minimum_size.x = width
	label.size.x = width       # re-wrap at the real width now, otherwise height is measured at ~0 px wide
	panel.size = Vector2.ZERO  # Controls only grow on their own, so force a shrink to the new minimum

	modulate.a = 0.0  # invisible until positioned
	show()
	await get_tree().process_frame  # let the wrapped label compute its height
	panel.reset_size()
	panel.position = Vector2(-panel.size.x / 2.0, -panel.size.y)  # centered, sitting on this node
	modulate.a = 1.0

	timer.stop()
	if duration > 0.0:
		timer.start(duration)
