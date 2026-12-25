class_name LLM
extends Node

@onready var llm_manger: LlmManager = $llm_manger


var queue:Array[LLMrequest] = []
var busy:= false


func _ready() -> void:
	# default context for callers without their own (admin chat)
	LlmSetting.context.append({"role": "system", "content": LlmSetting.build_system_prompt("Your name: " + LlmSetting.character)})


func processRequest(request :Dictionary, context: Array[Dictionary]) -> Dictionary:
	
	context.append({
		"role": "user",
		"content": JSON.stringify(request)
	})
	var payload = LlmSetting.get_payload(context)
	llm_manger.processRequest(payload)
	
	var result: Array = await llm_manger.response
	var message: String = result[0]
	var error: String = result[1]
	
	
	print(message, error)
	if	error:
		context.pop_back() # remove the failed user message
		push_error(error)
		return {"ERROR" : error}
		
	context.append({"role": "assistant", "content": message})

	var data := _extract_json(message)

	if data.is_empty():
		push_warning("Model did not return valid JSON. Raw: " + message)
		return {"ERROR" : message}
	
	return data

	



	
	# message================================================
	#var msg := str(data.get("message", "")).strip_edges()
	#if msg != "":
	#	response.emit(msg)

	#  movement ================================================
	#var move := str(data.get("movment", data.get("movement", ""))).strip_edges().to_upper()
	#if move != "":
	#	movement_requested.emit(move)
	#	print("MOVMENT: ",move)
	#elif move != "":
	#	push_warning("Unknown movement value: " + move)
	




func _process(_delta: float) -> void:
	if busy:
		return
	busy = true
	while not queue.is_empty():
		var req:LLMrequest = queue.pop_front()
		var answer:Dictionary = await processRequest(req.message, req.context)
		req.completed.emit(answer)
	busy = false


# context: the conversation to continue (each Character passes its own).
# Leave it out to use the shared fallback LlmSetting.context.
func ask(message:Dictionary, context: Array[Dictionary] = []) -> Dictionary:
	var req = LLMrequest.new()
	req.message = message
	req.context = context if not context.is_empty() else LlmSetting.context
	queue.append(req)
	#proccesQue call defered
	return await req.completed
	















	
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
