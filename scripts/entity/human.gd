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
	

var is_dead: bool = false
func die() -> void:
	if not is_alive:
		return
	is_alive = false
	
	# Emit signal game_over di sini nanti untuk memanggil UI
	# Nanti kamu bisa panggil animasi atau sprite "Human_Death.png" di sini
	anim.play("dead")
	died.emit()
	
	if is_dead: return # Mencegah fungsi dipanggil dua kali
	is_dead = true 
	
	# Hentikan semua momentum fisika agar dia tidak melayang lagi
	# set_deferred untuk perubahan yang mempengaruhi fisika
	set_deferred("linear_velocity", Vector2.ZERO)
	set_deferred("gravity_scale", 0)
	
	# Membekukan RigidBody sepenuhnya untuk berhenti berinteraksi dengan environment
	# Menggantikan tulisan freeze = true yang rawan error
	set_deferred("freeze", true)
	
	# Matikan collision agar dia tidak memantul-mantul setelah mati
	# deferred digunakan agar physics engine tidak error saat mematikan collision
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Jeda waktu, lalu start level
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
	
	
	
