extends Button

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Audio")
@export var click_sfx: AudioStream
@export var hover_sfx: AudioStream

@export_group("Navigation Logic")
@export var is_resume_button: bool = false # Centang jika ini tombol Resume
@export var is_retry_button: bool = false  # Centang jika ini tombol Retry
@export_file("*.tscn") var target_scene: String # Isi jika ini tombol pindah scene (Menu)

func _ready() -> void:
	# WAJIB: Agar tombol tetap bisa diklik saat game beku (pause)
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_button_pressed)
	
	if anim: anim.play("idle")

func _on_mouse_entered() -> void:
	if anim and anim.sprite_frames.has_animation("hover"):
		anim.play("hover")
	if hover_sfx:
		_play_ui_sfx(hover_sfx, -10.0) 

func _on_mouse_exited() -> void:
	if anim and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")

func _on_button_pressed() -> void:
	# 1. Mainkan suara klik
	if click_sfx:
		_play_ui_sfx(click_sfx, -5.0)
	
	# 2. Jalankan logika berdasarkan pilihan di Inspector
	if is_resume_button:
		# --- LOGIKA RESUME ---
		get_tree().paused = false # Jalankan game lagi
		if owner:
			owner.hide() # Sembunyikan popup pause
		else:
			get_parent().hide()
			
	elif is_retry_button:
			print("Mencoba Retry...")
			get_tree().paused = false
			var result = get_tree().reload_current_scene()
			if result != OK:
				print("Gagal reload! Error code: ", result)
			else:
				print("Reload berhasil dipanggil")
		
	elif target_scene != "":
		# --- LOGIKA PINDAH SCENE ---
		get_tree().paused = false
		get_tree().change_scene_to_file(target_scene)

## Fungsi SFX agar suara tidak terpotong saat ganti scene/reload
func _play_ui_sfx(stream: AudioStream, volume: float) -> void:
	if stream == null: return
	var sfx_player = AudioStreamPlayer.new()
	get_tree().root.add_child(sfx_player) 
	sfx_player.stream = stream
	sfx_player.volume_db = volume
	sfx_player.bus = "SFX"
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)
