extends Line2D

@export var start_button: Button
@export var end_button: Button
@export var target_level_index: int

func _ready() -> void:
	# 1. PAKSA REPEAT VIA KODE (Jurus Anti-Nyari Menu)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_mode = Line2D.LINE_TEXTURE_TILE
	
	# 2. BUAT TEKSTUR TITIK-TITIK (Procedural Circle)
	var grad = Gradient.new()
	# Membuat transisi tajam di tengah untuk membentuk lingkaran
	grad.offsets = [0.0, 0.4, 0.45, 1.0]
	grad.colors = [Color.WHITE, Color.WHITE, Color.TRANSPARENT, Color.TRANSPARENT]
	
	var tex = GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 20   # Atur lebar canvas tekstur (jarak antar titik)
	tex.height = 20  # Harus sama dengan width biar bulat sempurna
	
	# JURUS KUNCI: Pakai Radial biar jadi lingkaran
	tex.fill = GradientTexture2D.FILL_RADIAL
	
	# Pindahkan titik pusat ke tengah tekstur
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.9, 0.5) 
	
	texture = tex
	
	# 3. UPDATE POSISI
	await get_tree().process_frame
	update_path()

func update_path() -> void:
	if not start_button or not end_button: return
	
	# Ambil posisi tengah global
	var pos_a = start_button.global_position + (start_button.size / 2)
	var pos_b = end_button.global_position + (end_button.size / 2)
	
	clear_points()
	# Gunakan to_local agar tidak nyasar
	add_point(to_local(pos_a))
	add_point(to_local(pos_b))
	
	# Logika Warna Unlock
	var is_unlocked = SaveManager.save_data["unlocked_levels"] >= target_level_index
	modulate = Color.WHITE if is_unlocked else Color(0.2, 0.2, 0.2, 0.6)
