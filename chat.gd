extends Control
@export var llm: LLM
@export var chat_input: LineEdit
@export var messagesContainer: VBoxContainer
@export var scroll_container: ScrollContainer
var _follow := true
var messageNode = preload("res://message.tscn")

func _ready() -> void:
	scroll_container.get_v_scroll_bar().changed.connect(_on_scroll_range_changed)
	chat_input.text_submitted.connect(_onSend)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("chatOpen"):
		visible = !visible

func _onSend(text:String) -> void:
	chat_input.clear()
	add_message(text, true)
	var question :Dictionary = {
		"user" : "Admin",
		"message" : text,
		}
	var data : Dictionary= await llm.ask(question)
	var message = data.get("message", "EMPTY MESSAGE")
	add_message(message, false)




func add_message(text:String, is_user: bool) -> void:
	var message:PanelContainer = messageNode.instantiate()
	message.userMessage = is_user
	message.text = text
	messagesContainer.add_child(message)

func _on_scroll_range_changed() -> void:
	if _follow:
		scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)
