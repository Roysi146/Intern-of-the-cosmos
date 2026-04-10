extends Node # <--- Pakai Node (paling umum, bisa nempel di mana saja)

@export var level_music: AudioStream

func _ready() -> void:
	# Kita beri sedikit jeda (deferred) agar Singleton MusicPlayer 
	# dipastikan sudah siap lebih dulu saat scene dimuat
	call_deferred("_play_level_music")

func _play_level_music() -> void:
	if level_music and has_node("/root/MusicPlayer"):
		MusicPlayer.play_music(level_music, -5.0)
