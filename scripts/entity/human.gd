class_name Human
extends RigidBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

## --- UI SPAWN SETTINGS ---
# Kita simpan path filenya. Jadi gak perlu narik node lagi di tiap level.
@export var game_over_scene: PackedScene

var is_alive: bool = true
var is_dead: bool = false

signal died

func _ready() -> void:
	gravity_scale = 1
	anim.play("idle")

func die() -> void:
	if not is_alive or is_dead:
		return
	
	is_alive = false
	is_dead = true 
	
	anim.play("dead")
	died.emit()
	
	# Matikan fisika & collision segera
	set_deferred("freeze", true)
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)

	# --- JURUS SPAWN AMAN ---
	await get_tree().create_timer(1.0).timeout
	
	if game_over_scene:
		var ui_instance = game_over_scene.instantiate()
		ui_instance.name = "Gameover"
		
		# GUNAKAN call_deferred agar spawn dilakukan di frame berikutnya 
		# secara independen dari siklus hidup Human
		get_tree().root.call_deferred("add_child", ui_instance)
		print("UI Gameover berhasil di-spawn lewat deferred")

	# Tunggu animasi selesai
	if anim.is_playing():
		await anim.animation_finished
	
	anim.visible = false
	
	# Kasih jeda kecil sebelum queue_free untuk memastikan UI sudah aman di root
	await get_tree().process_frame
	queue_free()
