class_name LLM
extends Node

@onready var llm_manger: LlmManager = $llm_manger

signal response(message:String)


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
		


func _build_prompt(system:String) -> String:
	var out :String = system
	out = out.replace("{{char}}", LlmSetting.character)
	out = out.replace("{{user}}", LlmSetting.user)
	
	return out
