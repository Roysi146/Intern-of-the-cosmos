extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Navigation")
@export_file("*.tscn") var next_level: String # Level selanjutnya
@export_file("*.tscn") var main_menu: String  # Scene menu utama (fallback)

var has_won: bool = false

func _ready() -> void:
	if anim:
		# Pastikan resource SpriteFrames-nya ada
		if anim.sprite_frames: 
			anim.play("idle")
			print("Memainkan animasi: ", anim.animation) # Cek di Output console
		else:
			push_error("Gagal: SpriteFrames belum diisi di Inspector!")
	
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Cek apakah yang masuk adalah si Human (dan masih hidup)
	if body is Human and body.is_alive and not has_won:
		win(body)

func win(human: Human) -> void:
	has_won = true
	
	# Emit signal di human
	human.reached_goal.emit()
	
	# Efek Visual: Manusia mengecil dan menghilang (tersedot portal)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(human, "scale", Vector2.ZERO, 0.6).set_trans(Tween.TRANS_BACK)
	tween.tween_property(human, "modulate:a", 0.0, 0.6)
	
	print("Level Clear!")
	
	# Tunggu animasi selesai
	await tween.finished
	await get_tree().create_timer(0.5).timeout
	
	# Navigasi
	if next_level != "":
		get_tree().change_scene_to_file(next_level)
	elif main_menu != "":
		get_tree().change_scene_to_file(main_menu)
	else:
		push_error("Portal Error: Next Level dan Main Menu belum di-assign di Inspector!")
