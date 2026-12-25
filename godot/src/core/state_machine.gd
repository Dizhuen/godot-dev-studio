class_name StateMachine
extends Node
## Reusable Finite State Machine (works for 2D/3D characters, AI, and game loops).

signal state_changed(previous_state: StringName, new_state: StringName)

@export var initial_state: State

var current_state: State
var _states: Dictionary = {}


func _ready() -> void:
	register_child_states()
	if initial_state != null:
		transition_to(StringName(initial_state.name))


func register_child_states() -> void:
	_states.clear()
	for child in get_children():
		if child is State:
			var st: State = child as State
			st.owner_actor = get_parent()
			var key := StringName(st.name)
			_states[key] = st
			if not st.transition_requested.is_connected(_on_transition_requested):
				st.transition_requested.connect(_on_transition_requested)


func transition_to(state_name: StringName, context: Dictionary = {}) -> bool:
	if not _states.has(state_name):
		push_warning("StateMachine: unknown state '%s'" % String(state_name))
		return false

	var next_state: State = _states[state_name] as State
	if next_state == current_state:
		return false

	var prev_name: StringName = StringName(current_state.name) if current_state != null else &""
	if current_state != null:
		current_state.exit()

	current_state = next_state
	current_state.enter(context)
	state_changed.emit(prev_name, state_name)
	return true


func _process(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state != null:
		current_state.handle_input(event)


func _on_transition_requested(next_state: StringName, context: Dictionary) -> void:
	transition_to(next_state, context)
