extends Control
@export var llm: LLM
@export var chat_input: LineEdit
@export var messagesContainer: VBoxContainer
@export var scroll_container: ScrollContainer
var _follow := true
var messageNode = preload("res://message.tscn")
const VALID_MOVES := ["UP", "DOWN", "LEFT", "RIGHT"]
signal movement_requested(direction: String)

func _ready() -> void:
	scroll_container.get_v_scroll_bar().changed.connect(_on_scroll_range_changed)
	llm.response.connect(_onResponse)
	chat_input.text_submitted.connect(_onSend)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("chatOpen"):
		visible = !visible

func _onSend(text:String) -> void:
	chat_input.clear()
	print(text)
	var message:PanelContainer = messageNode.instantiate()
	message.userMessage = true
	message.text = text
	messagesContainer.add_child(message)
	llm.sendMessage(text)

func _onResponse(text:String) ->void:
	var data := _extract_json(text)

	if data.is_empty():
		push_warning("Model did not return valid JSON. Raw: " + text)
		_add_message(text, false)  #raw text
		return

	# message
	var msg := str(data.get("message", "")).strip_edges()
	if msg != "":
		_add_message(msg, false)

	#  movement 
	var move := str(data.get("movment", data.get("movement", ""))).strip_edges().to_upper()
	if move != "" and move in VALID_MOVES:
		movement_requested.emit(move)
	elif move != "":
		push_warning("Unknown movement value: " + move)



func _add_message(text:String, is_user: bool) -> void:
	var message:PanelContainer = messageNode.instantiate()
	message.userMessage = is_user
	message.text = text
	messagesContainer.add_child(message)


func _on_scroll_range_changed() -> void:
	if _follow:
		scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)

func _extract_json(text: String) -> Dictionary:
	#copied form the internet
	var cleaned := text.strip_edges()

	if cleaned.begins_with("```"):
		var first_newline := cleaned.find("\n")
		if first_newline != -1:
			cleaned = cleaned.substr(first_newline + 1)
		cleaned = cleaned.trim_suffix("```").strip_edges()

	# grab the outermost braces
	var start := cleaned.find("{")
	var end := cleaned.rfind("}")
	if start == -1 or end == -1 or end < start:
		return {}
	cleaned = cleaned.substr(start, end - start + 1)

	var parsed = JSON.parse_string(cleaned)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("failled to parse json")
		return {}
	return parsed
