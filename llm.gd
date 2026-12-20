class_name LLM
extends Node


@onready var http_request = $HTTPRequest


signal response(message:String, error:bool)


func _ready():
	http_request.request_completed.connect(_on_request_completed)
	

func send_message(user:String, character:String,user_input: String):
	var url = "http://localhost:5001/v1/chat/completions"
	
	var headers = ["Content-Type: application/json"]
	
	var payload = {
		"model": "koboldcpp", 
		"messages": [
			{
				"role": "system",
				"content": "You are "+character+", an helpfull asistant"
			},
			{
				"role": "user",
				"name": user,
				"content": user_input
			}
		],
		"temperature": 0.85, 
		"max_tokens": 150,  
		#"stop": ["\nUser:", "\n+character+:", "\n+user+:"] 
	}
	
	var json_string = JSON.stringify(payload)
	
	print("Sending request to KoboldCpp...")
	var error = http_request.request(url, headers, HTTPClient.METHOD_POST, json_string)
	
	if error != OK:
		push_error("An error occurred in the HTTP request: ", error)
		_emit_response("", true)

func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
	if response_code != 200:
		push_error("HTTP Request failed with code: ", response_code)
		print("Body: ", body.get_string_from_utf8())
		_emit_response("", true)
		return
		
	var json = JSON.parse_string(body.get_string_from_utf8())
	if not json or not json.has("choices"):
		push_error("Invalid JSON response from KoboldCpp: ", json)
		_emit_response("", true)
		return

	var message = json["choices"][0]["message"]["content"]
	_emit_response(message)
	print(message)



func _emit_response(message: String, error: bool = false) -> void:
	response.emit(message, error)


	
