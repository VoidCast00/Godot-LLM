extends Node

@export_category("System Prompt")
# Rules shared by EVERY character. Each character's own profile is appended after this
# (see build_system_prompt). Keep this part identical for everyone: KoboldCpp reuses the
# cached prompt prefix, so switching between characters only re-processes the short profile.
var shared_rules = """You are a character living in a 2D top-down game world, together with other characters and a player.

Each user message is one event from the world, written as JSON:
- "heard_speech": someone near you said something.
  "speaker" is who spoke, "message" is what they said,
  "addressed_to_you" is true if they were talking to you,
  "your_position" and "speaker_position" are positions in the world in pixels, as {"x": ..., "y": ...}.
  x grows to the RIGHT and y grows DOWN: a bigger x is further RIGHT, a smaller y is further UP.
If "addressed_to_you" is false, you only overheard it: usually stay silent ("message": "") or react very briefly.

Reply with exactly one JSON object and nothing else - no markdown, no code fences, no text before or after it:
- "message": what you say out loud, in character, 1-3 short sentences. Use "" to stay silent.
- "move_to": the world position you want to walk to, as {"x": ..., "y": ...}, or null to stay where you are.
  To go to someone, use their position. To walk away, pick a position further away from them than you are now.

Example (you are at {"x": 200, "y": 50}, the speaker is at {"x": 40, "y": 60}):
{"message": "Oh, hi! I'll come over.", "move_to": {"x": 40, "y": 60}}

Always stay in character as described below.

WHO YOU ARE:
"""


func build_system_prompt(profile: String) -> String:
	return shared_rules + profile

@export_category("Names")
@export var user:String = "David"
@export var character:String = "Alex"

@export_group("Core Settings")
@export var model_name: String = "koboldcpp"
@export var max_tokens: int = 150
@export var seed: int = -1
# Hard cap on "message" length in characters, so the JSON never gets cut off by max_tokens.
# ~300 chars ≈ 75 tokens. If you raise this, raise max_tokens too.
@export var max_message_length: int = 300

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

# Fallback context, used when LLM.ask() is called without one (e.g. the admin chat).
# Characters keep their own context, so they each have their own memory.
var context:Array[Dictionary] = []

func get_payload(messages: Array[Dictionary]) -> Dictionary:
	var current_seed = seed if seed != -1 else randi()
	return {
		"model": model_name,
		"messages": messages,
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
		"stream": stream_response,
		"response_format": get_response_format(),
	}


# KoboldCpp turns this schema into a grammar so the model can only output
# {"message": "...", "move_to": {"x": int, "y": int} or null}
func get_response_format() -> Dictionary:
	return {
		"type": "json_schema",
		"json_schema": {
			"name": "reply",
			"strict": true,
			"schema": {
				"type": "object",
				"properties": {
					"message": {"type": "string", "maxLength": max_message_length},
					"move_to": {"anyOf": [
						{
							"type": "object",
							"properties": {"x": {"type": "integer"}, "y": {"type": "integer"}},
							"required": ["x", "y"],
							"additionalProperties": false,
						},
						{"type": "null"},
					]},
				},
				"required": ["message", "move_to"],
				"additionalProperties": false,
			},
		},
	}
