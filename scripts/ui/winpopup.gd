extends Button

# Gunakan get_node_or_null agar tidak error jika node "AnimatedSprite2D" belum dibuat
@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

@export_group("Audio")
@export var click_sfx: AudioStream
@export var hover_sfx: AudioStream

@export_group("Navigation Logic")
@export var is_next_level: bool = false
@export var is_retry: bool = false
@export var is_back_to_menu: bool = false

@export_file("*.tscn") var level_scene: String
@export_file("*.tscn") var menu_scene: String

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_button_pressed)
	
	# Hanya putar jika animasinya memang ada
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")

func _on_mouse_entered() -> void:
	# Efek visual sederhana sebagai pengganti animasi (opsional)
	# Tombol akan sedikit membesar saat di-hover
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)
	
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("hover"):
		anim.play("hover")
	
	if hover_sfx:
		_play_ui_sfx(hover_sfx, -10.0) 

func _on_mouse_exited() -> void:
	# Kembalikan ukuran ke normal
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
	
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")

func _on_button_pressed() -> void:
	if click_sfx:
		_play_ui_sfx(click_sfx, -5.0)
	
	get_tree().paused = false
	
	if is_next_level and level_scene != "":
		get_tree().change_scene_to_file(level_scene)
	elif is_retry:
		var current_path = get_tree().current_scene.scene_file_path
		get_tree().change_scene_to_file(current_path)
	elif is_back_to_menu and menu_scene != "":
		get_tree().change_scene_to_file(menu_scene)

func _play_ui_sfx(stream: AudioStream, volume: float) -> void:
	if stream == null: return
	var sfx_player = AudioStreamPlayer.new()
	get_tree().root.add_child(sfx_player) 
	sfx_player.stream = stream
	sfx_player.volume_db = volume
	sfx_player.bus = "SFX"
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)
