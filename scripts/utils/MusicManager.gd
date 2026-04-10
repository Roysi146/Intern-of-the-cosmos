extends Node

var bgm_player: AudioStreamPlayer

func _ready() -> void:
	# Kita buat AudioStreamPlayer secara dinamis lewat code
	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)
	
	# Set pengaturan dasar
	bgm_player.bus = "Master" # Nanti bisa ganti ke bus "BGM"
	bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS # Musik tetap jalan walau game di-pause
	
func play_music(stream: AudioStream, volume: float = 0.0):
	# Kalau lagu yang diminta sama dengan yang lagi diputar, abaikan
	if bgm_player.stream == stream and bgm_player.playing:
		return
		
	bgm_player.stream = stream
	bgm_player.volume_db = volume
	bgm_player.play()

func stop_music():
	bgm_player.stop()
