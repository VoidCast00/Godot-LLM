extends Node

@export_category("System Prompt")
@export var system_prompt = """You are {{char}}. You Live inside a  world. You can answer only in valid JSON format. you can move by using the keyword "UP", "LEFT", "RIGHT", "DOWN". You can say want you want inside the "message" 
The Json format is supoed to look like this {
	"message":"Hello what a wonderful day!",
	"movment":"UP"
} """

@export_category("Names")
@export var user:String = "David"
@export var character:String = "Alex"

@export_group("Core Settings")
@export var model_name: String = "koboldcpp"
@export var max_tokens: int = 150
@export var seed: int = -1 

@export_group("Sampling & Creativity")
# Higher = more creative/unpredictable. Lower = more focused/repetitive. (0.0 to 2.0)
@export_range(0.0, 2.0, 0.05) var temperature: float = 0.85
# Nucleus sampling: Keeps only the top tokens that add up to this probability. (0.0 to 1.0)
@export_range(0.0, 1.0, 0.05) var top_p: float = 0.9
# Limits the AI to only consider the top 'K' most likely tokens. (0 disables this)
@export var top_k: int = 0
# Minimum probability threshold for a token to be considered. Great alternative to top_p. (0.0 to 1.0)
@export_range(0.0, 1.0, 0.05) var min_p: float = 0.05

@export_group("Penalties (Prevents Repetition)")
# Penalizes new tokens based on whether they appear in the text at all. (-2.0 to 2.0)
@export_range(-2.0, 2.0, 0.1) var presence_penalty: float = 0.0
# Penalizes new tokens based on their existing frequency in the text so far. (-2.0 to 2.0)
@export_range(-2.0, 2.0, 0.1) var frequency_penalty: float = 0.0
# KoboldCpp specific: Multiplies the penalty for repeating the exact same phrase.
@export var repeat_penalty: float = 1.1

@export_group("Formatting & Control")
# Set to true to receive the response word-by-word (requires chunk handling in your HTTP script)
@export var stream_response: bool = false
# The AI will immediately stop generating if it outputs any of these strings.
@export var stop_sequences: PackedStringArray = [
	"\nUser:", 
	"\nAssistant:"
]

var context:Array[Dictionary] = [
			
		]

func get_payload() -> Dictionary:
	var current_seed = seed if seed != -1 else randi()
	return {
		"model": model_name,
		"messages": context,
		"temperature": temperature,
		"top_p": top_p,
		"top_k": top_k,
		"min_p": min_p,
		"presence_penalty": presence_penalty,
		"frequency_penalty": frequency_penalty,
		"repeat_penalty": repeat_penalty,
		"max_tokens": max_tokens,
		"seed": current_seed,
		"stop": stop_sequences,
		"stream": stream_response
	}
