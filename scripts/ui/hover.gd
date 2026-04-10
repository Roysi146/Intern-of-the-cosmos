extends Control

## --- PENGATURAN ANIMASI ---
@export_group("Floating Settings")
@export var float_speed: float = 1.0
@export var rotate_amount: float = 2.0
@export var scale_pulse_amount: float = 0.03

## --- PENGATURAN NAVIGASI ---
@export_group("Navigation Settings")
@export_file("*.tscn") var target_scene: String
@export var is_quit_button: bool = false
@export var is_reset_button: bool = false  ## Variabel baru, default false

## --- AUDIO SETTINGS ---
@export var click_sfx: AudioStream # Tarik file .wav klik kamu ke sini

var time_passed: float = 0.0
var base_rotation: float
var base_scale: Vector2

func _ready() -> void:
	# --- HAPUS KODE SAPU BERSIH DARI SINI ---
	# (Jangan ada queue_free di ready, karena itu bikin UI bunuh diri)
	
	pivot_offset = size / 2
	base_rotation = rotation_degrees
	base_scale = scale
	time_passed = randf_range(0.0, 10.0)
	
	if has_signal("pressed"):
		if is_connected("pressed", _on_button_pressed):
			disconnect("pressed", _on_button_pressed)
		connect("pressed", _on_button_pressed)

func _on_button_pressed() -> void:
	if click_sfx:
		_play_sfx_global(click_sfx)
		
	if is_quit_button:
		get_tree().quit()
	
	elif is_reset_button:
		# CARA BERSIH: Cari root node UI ini sendiri (si Gameover) lalu hapus
		# Kita cari manual di root agar pasti hilang sebelum reload
		var old_ui = get_tree().root.get_node_or_null("Gameover")
		if old_ui:
			old_ui.queue_free()
		
		get_tree().reload_current_scene()

	elif target_scene != "":
		# Jika pindah ke scene lain (misal Main Menu), hapus juga UI-nya
		var old_ui = get_tree().root.get_node_or_null("Gameover")
		if old_ui:
			old_ui.queue_free()
			
		get_tree().change_scene_to_file(target_scene)

func _process(delta: float) -> void:
	time_passed += delta * float_speed
	
	var rotation_offset = sin(time_passed) * rotate_amount
	rotation_degrees = base_rotation + rotation_offset
	
	var scale_pulse = (cos(time_passed * 1.5) * scale_pulse_amount) + 1.0
	scale = base_scale * scale_pulse


func _on_resized() -> void:
	pivot_offset = size / 2
	

## Fungsi helper agar suara tetap bunyi meskipun node ini dihapus/scene pindah
func _play_sfx_global(stream: AudioStream) -> void:
	var sfx_player = AudioStreamPlayer.new()
	# Masukkan ke root agar tidak ikut terhapus saat scene ganti
	get_tree().root.add_child(sfx_player) 
	sfx_player.stream = stream
	sfx_player.play()
	
	# Otomatis hapus sfx_player dari memori kalau sudah selesai bunyi
	sfx_player.finished.connect(sfx_player.queue_free)
