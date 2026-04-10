class_name CosmicObject
extends AnimatableBody2D

## --- SETTINGS ---
@export var gravity_strength: float = 300.0
@export var impact_sfx: AudioStream

## --- STATE ---
var is_active: bool = true
var can_play_impact: bool = true # Untuk cooldown suara

func _ready() -> void:
	sync_to_physics = true
	add_to_group("draggable")
	add_to_group("cosmic_objects")
	
	# Memastikan AnimatedSprite2D langsung jalan
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play()
	
	# Hubungkan sinyal tabrakan dari Area2D
	if has_node("ImpactArea"):
		$ImpactArea.body_entered.connect(_on_impact_area_body_entered)

func get_gravity_force(target_pos: Vector2) -> Vector2:
	if not is_active:
		return Vector2.ZERO
		
	var direction := global_position - target_pos
	var distance := direction.length()
	
	if distance < 1.0:
		return Vector2.ZERO
	
	# Formula gravitasi standar
	var magnitude := gravity_strength / (distance * distance) * 10000
	return direction.normalized() * magnitude

## --- SISTEM TABRAKAN (SFX) ---
func _on_impact_area_body_entered(body: Node2D) -> void:
	# Kita cek: apakah aktif, bukan dirinya sendiri, dan cooldown selesai
	if is_active and body != self and can_play_impact:
		# Kita hanya bunyikan jika yang menabrak adalah Human atau Alien
		if body is RigidBody2D: 
			_play_impact_sfx()

func _play_impact_sfx() -> void:
	if impact_sfx == null: return
	
	can_play_impact = false
	
	# Buat player suara secara dinamis
	var sfx_player = AudioStreamPlayer2D.new()
	add_child(sfx_player)
	sfx_player.stream = impact_sfx
	sfx_player.bus = "SFX" # Pastikan kamu punya Bus bernama SFX di Audio Mixer
	sfx_player.play()
	sfx_player.volume_db = 10.0 # Coba naikkan ke 5 atau 10 kalau masih kekecilan
	
	# Efek Visual Kecil (Juice it!)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.05)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.05)
	
	# Hapus player suara setelah selesai
	sfx_player.finished.connect(sfx_player.queue_free)
	
	# Cooldown 0.2 detik agar tidak spam suara saat bergesekan
	await get_tree().create_timer(0.2).timeout
	can_play_impact = true

## --- KONTROL AKTIF/NONAKTIF ---
func set_active(active: bool) -> void:
	is_active = active
	visible = active
	
	set_physics_process(active)
	
	# Matikan/Hidupkan Collider utama
	if has_node("CollisionShape2D"):
		$CollisionShape2D.call_deferred("set_disabled", !active)
	
	# Matikan/Hidupkan deteksi tabrakan SFX
	if has_node("ImpactArea/CollisionShape2D"):
		$ImpactArea/CollisionShape2D.call_deferred("set_disabled", !active)
	
	if active:
		add_to_group("cosmic_objects")
		add_to_group("draggable")
		if has_node("AnimatedSprite2D"):
			$AnimatedSprite2D.play()
	else:
		remove_from_group("cosmic_objects")
		remove_from_group("draggable")
