class_name CosmicObject
extends AnimatableBody2D


func _ready() -> void:
	sync_to_physics = true  # penting agar push RigidBody2D saat digerakkan
	add_to_group("draggable")
	add_to_group("cosmic_objects")
