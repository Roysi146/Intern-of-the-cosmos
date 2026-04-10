extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Navigation")
@export var win_popup_path: NodePath # Tarik node VictoryPopup kamu ke sini
@export_file("*.tscn") var next_level: String
@export_file("*.tscn") var main_menu: String

@export_group("Audio")
@export var win_sfx: AudioStream 

@export_group("Level Info")
@export var level_id: int = 1 # Isi di Inspector sesuai levelnya (1, 2, 3...)

var has_won: bool = false

func _ready() -> void:
	if anim:
		if anim.sprite_frames: 
			anim.play("idle")
		else:
			push_error("Gagal: SpriteFrames belum diisi di Inspector!")
	
	# Pastikan popup tersembunyi saat awal game
	var popup = get_node_or_null(win_popup_path)
	if popup:
		popup.hide()
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die") or "is_alive" in body:
		if body.get("is_alive") == true and not has_won:
			win(body)

func win(human: Node2D) -> void:
	has_won = true
	
	# --- LAPOR KE SAVEMANAGER ---
	# Kita panggil fungsi complete_level dari SaveManager (Asumsi SaveManager adalah Autoload)
	if has_node("/root/SaveManager"):
		get_node("/root/SaveManager").complete_level(level_id)
	
	# --- KUNCI KEBAL ---
	if "has_reached_goal" in human:
		human.has_reached_goal = true
	
	human.set_deferred("collision_layer", 0)
	human.set_deferred("collision_mask", 0)
	
	if human is RigidBody2D:
		human.set_deferred("freeze", true)

	_play_win_sound()
	
	if human.has_signal("reached_goal"):
		human.emit_signal("reached_goal")
	
	# 2. Animasi Human menghilang
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(human, "scale", Vector2.ZERO, 0.6).set_trans(Tween.TRANS_BACK)
	tween.tween_property(human, "modulate:a", 0.0, 0.6)
	
	print("Level Clear! Menampilkan Popup...")
	
	await tween.finished
	await get_tree().create_timer(0.3).timeout
	
	var popup = get_node_or_null(win_popup_path)
	if popup:
		get_tree().paused = true 
		popup.show()
	else:
		_change_scene()
## Fungsi ini dipanggil oleh tombol "Next" di dalam popup kamu nanti
func _change_scene() -> void:
	get_tree().paused = false # WAJIB: Unpause sebelum pindah scene
	if next_level != "":
		get_tree().change_scene_to_file(next_level)
	else:
		get_tree().change_scene_to_file(main_menu)

func _play_win_sound() -> void:
	if win_sfx:
		var sfx_player = AudioStreamPlayer.new()
		get_tree().root.add_child(sfx_player)
		sfx_player.stream = win_sfx
		sfx_player.bus = "SFX"
		sfx_player.play()
		sfx_player.finished.connect(sfx_player.queue_free)
