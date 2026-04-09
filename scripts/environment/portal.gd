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
	# Cek apakah body punya properti 'is_alive' (ciri khas Human)
	if body.has_method("die") or "is_alive" in body:
		if body.get("is_alive") == true and not has_won:
			win(body)

func win(human: Node2D) -> void:
	has_won = true
	
	# Cara paling aman emit signal jika class_name bermasalah
	if human.has_signal("reached_goal"):
		human.emit_signal("reached_goal")
	
	# Efek Visual (Tween) tetap sama
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(human, "scale", Vector2.ZERO, 0.6).set_trans(Tween.TRANS_BACK)
	tween.tween_property(human, "modulate:a", 0.0, 0.6)
	
	print("Level Clear!")
	
	await tween.finished
	await get_tree().create_timer(0.5).timeout
	
	if next_level != "":
		get_tree().change_scene_to_file(next_level)
	else:
		get_tree().change_scene_to_file(main_menu)
