extends Control
@export var llm: LLM
@export var chat_input: LineEdit
@export var messagesContainer: VBoxContainer
@export var scroll_container: ScrollContainer
var _follow := true
var messageNode = preload("res://message.tscn")

func _ready() -> void:
	scroll_container.get_v_scroll_bar().changed.connect(_on_scroll_range_changed)
	llm.response.connect(_onResponse)
	chat_input.text_submitted.connect(_onSend)



func _onSend(text:String) -> void:
	chat_input.clear()
	print(text)
	var message:PanelContainer = messageNode.instantiate()
	message.userMessage = true
	message.text = text
	messagesContainer.add_child(message)
	llm.sendMessage(text)

func _onResponse(text:String) -> void:
	var message:PanelContainer = messageNode.instantiate()
	message.userMessage = false
	message.text = text
	messagesContainer.add_child(message)


func _on_scroll_range_changed() -> void:
	if _follow:
		scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)
