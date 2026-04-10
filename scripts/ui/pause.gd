extends Button

## --- SETTINGS ---
@export var pause_menu_path: NodePath # Tarik node PauseMenu kamu ke sini di Inspector
@export var click_sfx: AudioStream

func _ready() -> void:
	pressed.connect(_on_pause_pressed)
	
	# Sembunyikan menu saat game baru mulai
	var pause_menu = get_node_or_null(pause_menu_path)
	if pause_menu:
		pause_menu.hide()

func _on_pause_pressed() -> void:
	# 1. Mainkan Suara
	if click_sfx:
		_play_ui_sfx(click_sfx, -5.0)
	
	# 2. Ambil referensi node PauseMenu
	var pause_menu = get_node_or_null(pause_menu_path)
	
	if pause_menu:
		# 3. Pause jalannya waktu game
		get_tree().paused = true
		
		# 4. Tampilkan Menu Pause
		pause_menu.show()

## Fungsi sakti SFX (sama seperti sebelumnya)
func _play_ui_sfx(stream: AudioStream, volume: float) -> void:
	if stream == null: return
	var sfx_player = AudioStreamPlayer.new()
	get_tree().root.add_child(sfx_player) 
	sfx_player.stream = stream
	sfx_player.volume_db = volume
	sfx_player.bus = "SFX"
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)
