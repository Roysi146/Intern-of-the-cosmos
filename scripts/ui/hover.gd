extends Control

## --- PENGATURAN ANIMASI ---
@export_group("Floating Settings")
@export var float_speed: float = 1.0       ## Kecepatan mengambang
@export var rotate_amount: float = 2.0     ## Jarak oleng/rotasi (derajat)
@export var scale_pulse_amount: float = 0.03 ## Seberapa besar 'napas' (scale)

## --- PENGATURAN NAVIGASI ---
@export_group("Navigation Settings")
@export_file("*.tscn") var target_scene: String ## Tarik file .tscn tujuan ke sini
@export var is_quit_button: bool = false       ## Centang jika ini tombol Quit

var time_passed: float = 0.0
var base_rotation: float
var base_scale: Vector2

func _ready() -> void:
	# Pastikan pivot di tengah
	pivot_offset = size / 2
	
	base_rotation = rotation_degrees
	base_scale = scale
	
	# Randomize waktu
	time_passed = randf_range(0.0, 10.0)
	
	# CARA AMAN: Pakai string "pressed" supaya nggak dicek saat compile
	if has_signal("pressed"):
		connect("pressed", _on_button_pressed)

func _process(delta: float) -> void:
	# Logika Oscillation (Mengambang)
	time_passed += delta * float_speed
	
	# Efek Rotasi (Oleng)
	var rotation_offset = sin(time_passed) * rotate_amount
	rotation_degrees = base_rotation + rotation_offset
	
	# Efek Scale (Napas)
	var scale_pulse = (cos(time_passed * 1.5) * scale_pulse_amount) + 1.0
	scale = base_scale * scale_pulse

func _on_button_pressed() -> void:
	if is_quit_button:
		get_tree().quit()
	elif target_scene != "":
		# Pindah scene langsung tanpa transisi
		get_tree().change_scene_to_file(target_scene)
	else:
		push_warning("Tombol diklik, tapi target_scene belum diisi di Inspector!")

# Menjaga pivot tetap di tengah kalau ukuran tombol berubah (misal window resize)
func _on_resized() -> void:
	pivot_offset = size / 2
