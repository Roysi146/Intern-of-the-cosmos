class_name Alien
extends RigidBody2D

@export var move_force: float = 150.0
@export var shoot_range: float = 200.0
@export var shoot_cooldown: float = 2.0
@export var bullet_scene: PackedScene
@export var gravity_threshold: float = 300.0  # jarak minimum sebelum kena gravitasi
@export var fire_point: float = 50.0
@onready var shoot_range_area: Area2D = $ShootRange

var human: Human = null
var can_shoot: bool = true

func _ready() -> void:
	gravity_scale = 0
	linear_damp = 1.0
	shoot_range_area.body_entered.connect(_on_shoot_range_body_entered)
	shoot_range_area.body_exited.connect(_on_shoot_range_body_exited)

func _physics_process(_delta: float) -> void:
	_apply_cosmic_gravity()
	
	if human == null or not human.is_alive:
		return
	
	_move_toward_human()

func _apply_cosmic_gravity() -> void:
	var total_force := Vector2.ZERO
	for obj in get_tree().get_nodes_in_group("cosmic_objects"):
		if obj is CosmicObject:
			var distance := global_position.distance_to(obj.global_position)
			if distance < gravity_threshold:
				total_force += obj.get_gravity_force(global_position)
	apply_central_force(total_force)

func _move_toward_human() -> void:
	if human == null:
		return
	var direction := (human.global_position - global_position).normalized()
	apply_central_force(direction * move_force)
	rotation = direction.angle()

func _on_shoot_range_body_entered(body: Node2D) -> void:
	if body is Human:
		human = body
		_try_shoot()

func _on_shoot_range_body_exited(body: Node2D) -> void:
	if body is Human:
		human = null

func _try_shoot() -> void:
	if not can_shoot or human == null:
		return
	can_shoot = false
	_spawn_bullet()
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true
	if human != null and human.is_alive:
		_try_shoot()

func _spawn_bullet() -> void:
	if bullet_scene == null or human == null:
		return
	var bullet: Bullet = bullet_scene.instantiate()
	var dir := (human.global_position - global_position).normalized()
	bullet.global_position = global_position + dir * fire_point
	bullet.direction = dir
	get_tree().current_scene.add_child(bullet)

## --- VFX SETTINGS ---
@export var explosion_scene: PackedScene ## Tarik scene ledakan (.tscn) ke sini

func die() -> void:
	# 1. Cek apakah scene ledakan sudah di-assign
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		# 2. Atur posisi ledakan di lokasi alien saat ini
		explosion.global_position = global_position
		# 3. Spawn ke scene utama (pakai get_parent atau root agar tidak ikut terhapus)
		get_parent().add_child(explosion)
	
	# 4. Baru hapus Alien-nya
	queue_free()
