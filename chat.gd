extends Control
@export var llm: LLM
@export var chat: TextEdit


func _ready() -> void:
	llm.response.connect(_createResponse)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_send_button_pressed() -> void:
	var text: = chat.text
	print("sending: ", text)
	llm.send_message("Alex", "ai", "Hello how are you ?")

func _createResponse(message:String, err:bool) -> void:
	if err == true:
		print("Canceled")
		return
	print(message)
