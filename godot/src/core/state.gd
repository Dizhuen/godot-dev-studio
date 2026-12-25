class_name State
extends Node
## Base class for typed Finite State Machine (FSM) states.

signal transition_requested(next_state: StringName, context: Dictionary)

var owner_actor: Node


func enter(_context: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass
