extends Control

# Pengaturan efek Zero G
@export var float_speed: float = 1.0       # Seberapa cepat 'siklus' mengambang
@export var rotate_amount: float = 2.0     # Seberapa oleng (dalam derajat)
@export var scale_pulse_amount: float = 0.02 # Seberapa besar 'napas'-nya (scale)

var time_passed: float = 0.0
var base_rotation: float
var base_scale: Vector2

func _ready() -> void:
	# Penting: Scale & Rotate dari tengah tombol, biar nggak 'patah'
	pivot_offset = size / 2
	base_rotation = rotation_degrees
	base_scale = scale
	
	# Acak waktu awal biar nggak gerak barengan kalau ditempel ke banyak tombol
	time_passed = randf_range(0.0, 10.0)

func _process(delta: float) -> void:
	# Gunakan sinus untuk gerakan yang halus (oscillation)
	time_passed += delta * float_speed
	
	# 1. Efek Oleng (Rotation) - Gunakan sin agar goyang kiri-kanan
	var rotation_offset = sin(time_passed) * rotate_amount
	rotation_degrees = base_rotation + rotation_offset
	
	# 2. Efek Bernapas (Scale) - Gunakan cos agar membesar-mengecil dikit
	# +1.0 supaya base scale-nya tetap 1, pulse_amount cuma tambahan kecil
	var scale_pulse = (cos(time_passed * 1.5) * scale_pulse_amount) + 1.0
	scale = base_scale * scale_pulse
