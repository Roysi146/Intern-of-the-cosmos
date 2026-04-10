extends Button

@export_group("Level Settings")
@export var level_number: int = 1
@export_file("*.tscn") var level_path: String

@export_group("Visual Assets")
@export var unlocked_icon: Texture2D
@export var locked_icon: Texture2D

@export var click_sfx: AudioStream # Tarik file .wav klik kamu ke sini

func _ready():
	# Kosongkan teks agar tidak menimpa gambar hardcode artist
	text = "" 
	# Pastikan icon memenuhi button
	expand_icon = true
	
	setup_button()
	pressed.connect(_on_pressed)

func setup_button():
	var is_unlocked = SaveManager.save_data["unlocked_levels"] >= level_number
	
	if is_unlocked:
		apply_icon(unlocked_icon)
		disabled = false
		modulate = Color.WHITE
	else:
		apply_icon(locked_icon)
		disabled = true
		modulate = Color(0.8, 0.8, 0.8) # Sedikit redup kalau terkunci

func _on_pressed():
	if click_sfx:
		_play_sfx_global(click_sfx)
	if level_path != "":
		get_tree().change_scene_to_file(level_path)
	else:
		push_warning("Level path belum diisi!")

# Ganti nama fungsi agar tidak bentrok dengan native class
func apply_icon(tex: Texture2D):
	if tex:
		add_theme_icon_override("icon", tex)
		
		
## Fungsi helper agar suara tetap bunyi meskipun node ini dihapus/scene pindah
func _play_sfx_global(stream: AudioStream) -> void:
	var sfx_player = AudioStreamPlayer.new()
	# Masukkan ke root agar tidak ikut terhapus saat scene ganti
	get_tree().root.add_child(sfx_player) 
	sfx_player.stream = stream
	sfx_player.play()
	
	# Otomatis hapus sfx_player dari memori kalau sudah selesai bunyi
	sfx_player.finished.connect(sfx_player.queue_free)
