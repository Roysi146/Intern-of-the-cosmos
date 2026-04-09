extends Control

@export var hover_distance: float = 5.0  # Jarak floating
@export var duration: float = 1.5       # Durasi
@export var use_scale: bool = true      # Efek napas (scale)

var tween: Tween

func _ready() -> void:
	# Penting: Supaya scale membesar dari tengah, bukan pojok kiri atas
	pivot_offset = size / 2
	start_hover_animation()

func start_hover_animation():
	if tween:
		tween.kill()
	
	tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	# Daripada gerakin 'position' (yang ngerusak VBox), 
	# kita gerakin 'position' tapi lewat property 'position:y' 
	# ATAU lebih aman pakai 'scale' saja kalau di dalam Container.
	
	if use_scale:
		# Efek bernapas: mengecil-membesar (nggak ngerusak layout Container)
		tween.tween_property(self, "scale", Vector2(1.05, 1.05), duration)
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), duration)
	else:
		# Jika tetap mau gerak atas bawah, kita pakai 'position' 
		# tapi pastikan 'Custom Minimum Size' di Inspector sudah diisi 
		# supaya VBox nggak narik ukurannya jadi nol.
		var target_pos = position.y
		tween.tween_property(self, "position:y", target_pos + hover_distance, duration)
		tween.tween_property(self, "position:y", target_pos, duration)
