extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Navigation")
@export var win_popup_path: NodePath
@export_file("*.tscn") var next_level: String
@export_file("*.tscn") var main_menu: String

@export_group("Audio")
@export var portal_sfx: AudioStream    # Suara "Zing!" atau Portal Jump
@export var victory_music: AudioStream # Musik Fanfare/Kemenangan saat popup muncul

@export_group("Level Info")
@export var level_id: int = 1

var has_won: bool = false

func _ready() -> void:
	if anim and anim.sprite_frames:
		anim.play("idle")
	
	var popup = get_node_or_null(win_popup_path)
	if popup: popup.hide()
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die") or "is_alive" in body:
		if body.get("is_alive") == true and not has_won:
			win(body)

func win(human: Node2D) -> void:
	has_won = true
	
	# 1. Simpan Progres ke SaveManager
	if has_node("/root/SaveManager"):
		get_node("/root/SaveManager").complete_level(level_id)
	
	# 2. Kunci Kebal si Human
	if "has_reached_goal" in human:
		human.has_reached_goal = true
	
	human.set_deferred("collision_layer", 0)
	human.set_deferred("collision_mask", 0)
	if human is RigidBody2D:
		human.set_deferred("freeze", true)

	# --- 3. SFX PORTAL (Suara Jump/Zing) ---
	# Pakai fungsi lokal agar suara portal tidak memutus musik background
	_play_portal_sfx(portal_sfx)
	
	if human.has_signal("reached_goal"):
		human.emit_signal("reached_goal")
	
	# 4. Animasi Human mengecil
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(human, "scale", Vector2.ZERO, 0.6).set_trans(Tween.TRANS_BACK)
	tween.tween_property(human, "modulate:a", 0.0, 0.6)
	
	await tween.finished
	await get_tree().create_timer(0.3).timeout
	
	# 5. Tampilkan Popup & Mainkan Music Victory
	var popup = get_node_or_null(win_popup_path)
	if popup:
		# --- 6. MUSIC VICTORY (Pakai MusicPlayer Autoload) ---
		if victory_music and has_node("/root/MusicPlayer"):
			get_node("/root/MusicPlayer").play_music(victory_music, -5.0)
		
		get_tree().paused = true 
		popup.show()
		
# Fungsi khusus SFX Portal (One-shot)
func _play_portal_sfx(stream: AudioStream) -> void:
	if stream == null: return
	var sfx_player = AudioStreamPlayer.new()
	get_tree().root.add_child(sfx_player)
	sfx_player.stream = stream
	sfx_player.bus = "SFX"
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)

# Fungsi Global Audio agar fleksibel (Bisa untuk SFX atau Music)
func _play_audio_global(stream: AudioStream, bus_name: String) -> void:
	if stream == null: return
	var audio_player = AudioStreamPlayer.new()
	get_tree().root.add_child(audio_player)
	audio_player.stream = stream
	audio_player.bus = bus_name
	audio_player.play()
	# Jika bus adalah "Music", mungkin jangan langsung di-free agar musik tetap jalan
	# Tapi karena ini popup satu arah, kita biarkan saja dia bebas saat selesai
	audio_player.finished.connect(audio_player.queue_free)
