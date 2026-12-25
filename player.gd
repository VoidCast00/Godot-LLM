extends CharacterBody2D

@export var speed = 10000
@export var friction = 1
@export var acceleration = 1
@onready var chat: ColorRect = $CanvasLayer/Chat
@onready var chat_input: LineEdit = $CanvasLayer/Chat/TextInput/HBoxContainer/Input/ChatInput
@export var server:LLM
@export var playerName = "David"
@onready var speech_bubble: SpeechBubble = $SpeechBubble
@onready var area_message: Area2D = $AreaMessage


func _ready() -> void:
	chat_input.text_submitted.connect(sendGlobalMessage)

func get_input():
	var vertical = Input.get_axis("up", "down")
	var horizontal = Input.get_axis("left", "right")
	return Vector2(horizontal, vertical)


func _physics_process(delta):
	var direction = get_input()
	if direction.length() > 0:
		velocity = velocity.lerp(direction.normalized() * speed * delta, acceleration)
	else:
		velocity = velocity.lerp(Vector2.ZERO, friction)
	move_and_slide()
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inGameChat"):
		chat.visible = !chat.visible
		chat_input.grab_focus()



func sendGlobalMessage(text:String) -> void:
	if text == "":
		return
	var message : Dictionary = {
		"name" : playerName,
		"message" : text
	}
	print(message)
	speech_bubble.say(text)

	var listeners: Array[Character] = []
	for body: Node2D in area_message.get_overlapping_bodies():
		if body is Character:
			listeners.append(body)
	if listeners.is_empty():
		return

	# Who is the player talking to? Anyone whose name is in the text, otherwise the nearest one.
	var addressed: Array[Character] = []
	for c in listeners:
		if text.to_lower().contains(str(c.charName).to_lower()):
			addressed.append(c)
	if addressed.is_empty():
		var nearest: Character = listeners[0]
		for c in listeners:
			if c.global_position.distance_to(global_position) < nearest.global_position.distance_to(global_position):
				nearest = c
		addressed.append(nearest)

	for c in listeners:
		c.conversation(message, self, c in addressed)
			
