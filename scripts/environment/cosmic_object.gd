class_name CosmicObject
extends AnimatableBody2D

@export var gravity_strength: float = 300.0
var is_active: bool = true # Flag baru

func _ready() -> void:
	sync_to_physics = true
	add_to_group("draggable")
	add_to_group("cosmic_objects")

func get_gravity_force(target_pos: Vector2) -> Vector2:
	if not is_active:
		return Vector2.ZERO
		
	var direction := global_position - target_pos
	var distance := direction.length()
	
	if distance < 1.0:
		return Vector2.ZERO
	
	# Formula gravitasi standar
	var magnitude := gravity_strength / (distance * distance) * 10000
	return direction.normalized() * magnitude

# Fungsi helper untuk mematikan/menghidupkan objek (Gaya Unity SetActive)
func set_active(active: bool) -> void:
	is_active = active
	visible = active
	
	# Matikan proses dan fisika
	set_physics_process(active)
	set_process(active)
	
	# Matikan collision agar tidak mengganggu objek di arena
	# Pakai call_deferred karena kita tidak boleh ubah physics state saat physics step
	$CollisionShape2D.call_deferred("set_disabled", !active)
	
	if active:
		add_to_group("cosmic_objects")
		add_to_group("draggable")
	else:
		remove_from_group("cosmic_objects")
		remove_from_group("draggable")
