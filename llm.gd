class_name LLM
extends Node

@onready var llm_manger: LlmManager = $llm_manger
@onready var chat: Control = $"../UI/Chat"

signal response(message:String)
signal movement_requested(direction: String)


func _ready() -> void:
	llm_manger.response.connect(_procces_response)
	LlmSetting.context.append({"role": "system", "content": _build_prompt(LlmSetting.system_prompt)})

func sendMessage(message:String) -> void:
	
	LlmSetting.context.append({"role": "user", "content": message})
	var payload = LlmSetting.get_payload()
	llm_manger.processRequest(payload)



func _procces_response(message:String, error:String) -> void:
	print(message, error)
	if	error:
		push_error(error)
		return
	response.emit(message)
	LlmSetting.context.append({"role": "system", "content": message})
	
	var data := _extract_json(message)

	if data.is_empty():
		push_warning("Model did not return valid JSON. Raw: " + message)
		response.emit(message)  
		return

	# message================================================
	var msg := str(data.get("message", "")).strip_edges()
	if msg != "":
		response.emit(msg)

	#  movement ================================================
	var move := str(data.get("movment", data.get("movement", ""))).strip_edges().to_upper()
	if move != "":
		movement_requested.emit(move)
		print("MOVMENT: ",move)
	elif move != "":
		push_warning("Unknown movement value: " + move)
		


func _build_prompt(system:String) -> String:
	var out :String = system
	out = out.replace("{{char}}", LlmSetting.character)
	out = out.replace("{{user}}", LlmSetting.user)
	
	return out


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
