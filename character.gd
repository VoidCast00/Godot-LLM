class_name Character
extends StaticBody2D

@export var server:LLM
@onready var speech_bubble: SpeechBubble = $SpeechBubble

@export_group("Profile")
@export var charName = "Adam"
@export var Age:int = 22
@export_multiline var personality: String = "Friendly and curious. Talks casually."

@export_group("Behaviour")
@export var step: float = 10.0       ## pixels moved per movement command
@export var max_history: int = 20    ## messages kept in memory (system prompt not counted)

# This character's own conversation: system prompt + history. Other characters can't see it.
var context: Array[Dictionary] = []


func _ready() -> void:
	context.append({"role": "system", "content": LlmSetting.build_system_prompt(get_profile())})


func get_profile() -> String:
	return "Your name: %s\nAge: %d\nPersonality: %s" % [charName, Age, personality]


# speaker: the node that spoke (used to tell the AI where they are)
# addressed: true if the speaker was talking to this character
func conversation(text:Dictionary, speaker: Node2D = null, addressed: bool = true) -> void:
	var event:Dictionary = {
		"event": "heard_speech",
		"speaker": text.get("name", "someone"),
		"message": text.get("message", ""),
		"addressed_to_you": addressed,
	}
	if speaker:
		event["speaker_direction"] = direction_to(speaker.global_position)

	_trim_history()
	var output:Dictionary = await server.ask(event, context)

	if output.has("ERROR"):
		push_warning(charName + " could not answer: " + str(output["ERROR"]))
		return

	var answer:String = str(output.get("message", "")).strip_edges()
	var movement:String = str(output.get("movement", "NONE")).to_upper()

	if answer != "":  # "" means the character chose to stay silent
		speech_bubble.say(answer)

	match movement:  # in Godot +y is down
		"UP":
			position.y -= step
		"DOWN":
			position.y += step
		"LEFT":
			position.x -= step
		"RIGHT":
			position.x += step


# Which way something is from this character, as one of the movement words.
func direction_to(target: Vector2) -> String:
	var d := target - global_position
	if absf(d.x) > absf(d.y):
		return "RIGHT" if d.x > 0 else "LEFT"
	return "DOWN" if d.y > 0 else "UP"


func _trim_history() -> void:
	while context.size() > max_history + 1:
		context.remove_at(1)
