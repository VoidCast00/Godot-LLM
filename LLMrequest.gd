class_name LLMrequest
extends RefCounted


signal completed(response:Dictionary)
var message:Dictionary
var context:Array[Dictionary] # conversation this request belongs to (system prompt + history)
