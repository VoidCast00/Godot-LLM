class_name Character
extends CharacterBody2D

@export var server:LLM
@onready var speech_bubble: SpeechBubble = $SpeechBubble

@export_group("Profile")
@export var charName = "Adam"
@export var Age:int = 22
@export_multiline var personality: String = "Friendly and curious. Talks casually."

@export_group("Behaviour")
@export var speed: float = 80.0              ## walking speed in pixels per second
@export var arrive_distance: float = 48.0    ## stop this close to the target (so it doesn't push into the player)
@export var max_walk_distance: float = 400.0 ## ignore targets further than this (model made up a far-away position)
@export var max_history: int = 20    ## messages kept in memory (system prompt not counted)

# This character's own conversation: system prompt + history. Other characters can't see it.
var context: Array[Dictionary] = []

var target: Vector2
var walking := false


func _ready() -> void:
	context.append({"role": "system", "content": LlmSetting.build_system_prompt(get_profile())})


func get_profile() -> String:
	return "Your name: " + charName + "\nAge: " + str(Age) + "\nPersonality: " + personality


# speaker: the node that spoke (used to tell the AI where they are)
# addressed: true if the speaker was talking to this character
func conversation(text:Dictionary, speaker: Node2D = null, addressed: bool = true) -> void:
	var event:Dictionary = {
		"event": "heard_speech",
		"speaker": text.get("name", "someone"),
		"message": text.get("message", ""),
		"addressed_to_you": addressed,
	}
	event["your_position"] = to_json_pos(global_position)
	if speaker:
		event["speaker_position"] = to_json_pos(speaker.global_position)

	_trim_history()
	var output:Dictionary = await server.ask(event, context)

	if output.has("ERROR"):
		push_warning(charName + " could not answer: " + str(output["ERROR"]))
		return

	var answer:String = str(output.get("message", "")).strip_edges()

	if answer != "":  # "" means the character chose to stay silent
		speech_bubble.say(answer)

	var move_to = output.get("move_to")  # {"x": .., "y": ..} or null
	if move_to is Dictionary and move_to.has("x") and move_to.has("y"):
		walk_to(Vector2(float(move_to["x"]), float(move_to["y"])))


func walk_to(pos: Vector2) -> void:
	if global_position.distance_to(pos) > max_walk_distance:
		push_warning(charName + ": target " + str(pos) + " is too far, ignoring")
		return
	target = pos
	walking = true


func _physics_process(_delta: float) -> void:
	if not walking:
		return
	if global_position.distance_to(target) <= arrive_distance:
		walking = false
		velocity = Vector2.ZERO
		return
	velocity = global_position.direction_to(target) * speed
	move_and_slide()
	if get_real_velocity().length() < 1.0:  # blocked by a wall/body -> give up
		walking = false


# Vector2 -> {"x": 174, "y": -43}. JSON.stringify would turn a Vector2 into the string "(174.0, -43.0)".
func to_json_pos(v: Vector2) -> Dictionary:
	return {"x": roundi(v.x), "y": roundi(v.y)}


func _trim_history() -> void:
	while context.size() > max_history + 1:
		context.remove_at(1)
