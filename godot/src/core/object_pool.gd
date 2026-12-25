class_name ObjectPool
extends Node
## Generic Node pool to avoid runtime instantiation/free spikes for bullets, VFX, and enemies.

var _factory: Callable
var _available: Array[Node] = []
var _active: Array[Node] = []
var _max_size: int = 0


func configure(factory: Callable, initial_count: int = 0, max_size: int = 0) -> void:
	_factory = factory
	_max_size = max_size
	for _i in range(initial_count):
		var item: Node = _create_instance()
		if item != null:
			_deactivate(item)
			_available.append(item)


func acquire() -> Node:
	var item: Node = null
	if not _available.is_empty():
		item = _available.pop_back()
	elif _max_size <= 0 or (_active.size() + _available.size()) < _max_size:
		item = _create_instance()
	else:
		return null

	if item != null:
		_activate(item)
		_active.append(item)
	return item


func release(item: Node) -> void:
	var idx: int = _active.find(item)
	if idx == -1:
		return
	_active.remove_at(idx)
	_deactivate(item)
	_available.append(item)


func release_all() -> void:
	while not _active.is_empty():
		var item: Node = _active.pop_back()
		_deactivate(item)
		_available.append(item)


func get_active_count() -> int:
	return _active.size()


func get_available_count() -> int:
	return _available.size()


func _create_instance() -> Node:
	if not _factory.is_valid():
		return null
	var instance: Variant = _factory.call()
	if instance is Node:
		var node: Node = instance as Node
		add_child(node)
		return node
	return null


func _activate(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_INHERIT
	if node is CanvasItem:
		(node as CanvasItem).visible = true
	elif node is Node3D:
		(node as Node3D).visible = true


func _deactivate(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_DISABLED
	if node is CanvasItem:
		(node as CanvasItem).visible = false
	elif node is Node3D:
		(node as Node3D).visible = false
