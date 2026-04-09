extends Control

## --- PENGATURAN ANIMASI ---
@export_group("Floating Settings")
@export var float_speed: float = 1.0
@export var rotate_amount: float = 2.0
@export var scale_pulse_amount: float = 0.03

## --- PENGATURAN NAVIGASI ---
@export_group("Navigation Settings")
@export var is_play_button: bool = false       ## Centang jika ini tombol START utama
@export_file("*.tscn") var intro_scene: String ## Scene Intro/Cutscene
@export_file("*.tscn") var level_select: String ## Scene Level Select

@export var is_quit_button: bool = false
@export_file("*.tscn") var target_scene: String ## Untuk tombol biasa (Settings, Credit, dll)

var time_passed: float = 0.0
var base_rotation: float
var base_scale: Vector2

func _ready() -> void:
	pivot_offset = size / 2
	base_rotation = rotation_degrees
	base_scale = scale
	time_passed = randf_range(0.0, 10.0)
	
	if has_signal("pressed"):
		connect("pressed", _on_button_pressed)

func _process(delta: float) -> void:
	time_passed += delta * float_speed
	rotation_degrees = base_rotation + (sin(time_passed) * rotate_amount)
	scale = base_scale * ((cos(time_passed * 1.5) * scale_pulse_amount) + 1.0)

func _on_button_pressed() -> void:
	# 1. Logic Keluar
	if is_quit_button:
		get_tree().quit()
		return

	# 2. Logic Tombol PLAY (Cek Intro)
	if is_play_button:
		if SaveManager.save_data["has_seen_intro"]:
			if level_select != "":
				get_tree().change_scene_to_file(level_select)
			else:
				push_error("Level Select scene belum diisi!")
		else:
			if intro_scene != "":
				get_tree().change_scene_to_file(intro_scene)
			else:
				push_error("Intro scene belum diisi!")
		return

	# 3. Logic Tombol Biasa (Target Scene)
	if target_scene != "":
		get_tree().change_scene_to_file(target_scene)
	else:
		push_warning("Tombol diklik, tapi tidak ada aksi yang ditentukan!")

func _on_resized() -> void:
	pivot_offset = size / 2
