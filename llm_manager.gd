class_name LlmManager
extends HTTPRequest

signal response(message:String, error:String)


func _ready():
	
	request_completed.connect(_on_request_completed)
	

func processRequest(payload:Dictionary):
	var url = "http://localhost:5001/v1/chat/completions"
	
	var headers = ["Content-Type: application/json"]
	
	var edited_payload = replace_placeholders(payload);
	
	var json_string = JSON.stringify(edited_payload)
	
	var error = request(url, headers, HTTPClient.METHOD_POST, json_string)
	
	if error != OK:
		_emit_response("", "request could not be sent " + error)





func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	
	if result != HTTPRequest.RESULT_SUCCESS:
		_emit_response("", "could not reach the server: " + str(result))
		return
	
	var text :String = body.get_string_from_utf8()
	
	if response_code != 200:
		_emit_response("", "server returned: " + str(response_code) + str(text))
	
	
	var json = JSON.parse_string(text)
	
	if typeof(json) != TYPE_DICTIONARY:
		_emit_response("", " invalid JSON response" + json)
		return

	var choices = json.get("choices", [])
	if not choices is Array or choices.is_empty():
		_emit_response("", " response contained no choices")
		return

	var content = choices[0].get("message", {}).get("content", "")
	if content == "":
		_emit_response("", "message was empty")
		return

	_emit_response(content)

func replace_placeholders(value: Variant) -> Variant: # recursive
	match typeof(value):
		TYPE_STRING:
			return value.format({
				"char": LlmSetting.character,
				"user": LlmSetting.user,
			}, "{{_}}")
		TYPE_DICTIONARY:
			var dict: Dictionary = value.duplicate()
			for key in value:
				dict[key] = replace_placeholders(value[key])
			return dict
		TYPE_ARRAY:
			var array: Array = value.duplicate()
			for i in array.size():
				array[i] = replace_placeholders(array[i])
			return array
		_:
			return value


func _emit_response(message: String, error:String = "") -> void:
	response.emit(message, error)
