extends Node2D

@export var explosion_sfx: AudioStream
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	# 1. Mainkan Animasi
	if anim:
		anim.play("default") # Sesuaikan dengan nama animasi ledakanmu
	
	# 2. Mainkan Suara Ledakan
	if explosion_sfx:
		_play_explosion_sound()

func _play_explosion_sound() -> void:
	var sfx_player = AudioStreamPlayer2D.new() # Pakai 2D supaya suara ada posisinya
	add_child(sfx_player)
	sfx_player.stream = explosion_sfx
	sfx_player.bus = "SFX" # Opsional: arahkan ke Bus SFX
	sfx_player.play()
	
	# Suara akan otomatis terhapus saat node explosion ini queue_free

# Signal dari AnimatedSprite2D
func _on_animated_sprite_2d_animation_finished() -> void:
	# Sebelum hapus, kita sembunyikan dulu sprite-nya 
	# supaya kalau suaranya lebih panjang dari animasi, tidak aneh
	anim.visible = false
	
	# Tunggu sebentar atau langsung hapus jika animasi adalah patokan durasi
	queue_free()
