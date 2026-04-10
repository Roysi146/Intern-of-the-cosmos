class_name Human
extends RigidBody2D

signal reached_goal  # <--- TAMBAHKAN BARIS INI

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@export var gameover: AudioStream
@export var death_sfx: AudioStream # Slot untuk suara "Aaakh!" atau ledakan kecil

## --- UI SPAWN SETTINGS ---
# Kita simpan path filenya. Jadi gak perlu narik node lagi di tiap level.
@export var game_over_scene: PackedScene

var is_alive: bool = true
var is_dead: bool = false
var has_reached_goal = false

signal died

func _ready() -> void:
	gravity_scale = 1
	anim.play("idle")
	# Hubungkan sinyal reached_goal ke fungsi lokal jika diperlukan
	if has_signal("reached_goal"):
		reached_goal.connect(func(): has_reached_goal = true)


func die() -> void:
	# Cek paling atas
	if has_reached_goal or is_dead: 
		return
		
	if not is_alive or is_dead:
		return
		
	is_alive = false
	is_dead = true 
	
	if death_sfx:
		_play_sfx(death_sfx)
		
	anim.play("dead")
	died.emit()
	
	# Matikan fisika & collision segera
	set_deferred("freeze", true)
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)

	# --- JURUS SPAWN AMAN ---
	await get_tree().create_timer(1.0).timeout
	
	if gameover and has_node("/root/MusicPlayer"):
		MusicPlayer.play_music(gameover, -5.0)
	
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
	
	
	
func _play_sfx(stream: AudioStream) -> void:
	var sfx_player = AudioStreamPlayer.new()
	get_tree().root.add_child(sfx_player) # Tambah ke root supaya gak hilang pas Human queue_free
	sfx_player.stream = stream
	sfx_player.volume_db = -2.0 # Sesuaikan volume
	sfx_player.play()
	
	# Hapus sfx_player otomatis kalau suaranya sudah habis
	sfx_player.finished.connect(sfx_player.queue_free)
