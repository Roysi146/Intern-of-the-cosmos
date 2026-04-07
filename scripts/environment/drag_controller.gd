class_name DragController
extends Node2D

@export var grab_radius: float = 60.0

var dragged_object: CosmicObject = null
var drag_offset: Vector2 = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_try_grab()
		else:
			_release()

func _physics_process(_delta: float) -> void:
	if dragged_object:
		dragged_object.global_position = get_global_mouse_position() + drag_offset

func _try_grab() -> void:
	var mouse_pos := get_global_mouse_position()
	var closest: CosmicObject = null
	var closest_dist := grab_radius

	for obj in get_tree().get_nodes_in_group("draggable"):
		if obj is CosmicObject:
			var dist := mouse_pos.distance_to(obj.global_position)
			if dist < closest_dist:
				closest_dist = dist
				closest = obj

	if closest:
		dragged_object = closest
		drag_offset = closest.global_position - mouse_pos

func _release() -> void:
	dragged_object = null
