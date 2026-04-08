class_name CosmicObject
extends AnimatableBody2D

@export var gravity_strength: float = 300.0

func _ready() -> void:
	sync_to_physics = true
	add_to_group("draggable")
	add_to_group("cosmic_objects")

func get_gravity_force(target_pos: Vector2) -> Vector2:
	var direction := global_position - target_pos
	var distance := direction.length()
	
	if distance < 1.0:
		return Vector2.ZERO
	
	var magnitude := gravity_strength / (distance * distance) * 10000
	return direction.normalized() * magnitude
