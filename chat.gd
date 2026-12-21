extends Control
@export var llm: LLM
@export var chat: TextEdit


func _ready() -> void:
	pass



func _on_send_button_pressed() -> void:
	var text: = chat.text
	chat.clear()
	
	llm.sendMessage(text)
