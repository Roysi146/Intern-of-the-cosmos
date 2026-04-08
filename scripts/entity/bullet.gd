class_name Bullet
extends Area2D

@export var speed: float = 400.0

var direction: Vector2 = Vector2.ZERO

func _ready() -> void:
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(5.0).timeout
	queue_free()

func _process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body is Human:
		body.die()
	queue_free()
