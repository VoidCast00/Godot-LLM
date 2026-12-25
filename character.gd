class_name Character
extends Node2D

@export var Name:String = "Adam"
@export var Age:int = 22
@export var server:LLM



func _ready() -> void:
	var question:Dictionary= {"message" : "hey who are you fully describe"}
	var answer:Dictionary = await server.ask(question) 
	print(answer)

func _process(delta: float) -> void:
	pass
