extends PanelContainer

var text:String
var userMessage = true

func _ready() -> void:
	if userMessage:
		size_flags_horizontal = Control.SIZE_SHRINK_END
	else:
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	$Label.text = text
