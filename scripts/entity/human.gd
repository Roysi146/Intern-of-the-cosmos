class_name Human
extends RigidBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var is_alive: bool = true

signal died
signal reached_goal

func _ready() -> void:
	gravity_scale = 1
	anim.play("idle")

func _physics_process(_delta: float) -> void:
	if not is_alive:
		return
	

func die() -> void:
	if not is_alive:
		return
	#is_alive = false
	#anim.play("dead")
	#died.emit()
	#freeze = true
	#await get_tree().create_timer(1.0).timeout
	#get_tree().reload_current_scene()
