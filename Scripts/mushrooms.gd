
extends CharacterBody2D

signal hit_player

@onready var player: Node2D = get_node("/root/Game/Player")
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var health: int = 6
@export var speed: float = 100.0

@export_category("XP Drop")
@export var xp_orb_scene: PackedScene
@export var xp_drop_amount: int = 5

@export_category("Damage Numbers")
@export var damage_number_scene: PackedScene

@export_category("Attack")
@export var contact_damage: int = 10
@export var attack_cooldown: float = 1.0

@export_category("CRANK")
@export var crank_reward: float = 0.20

var base_health: int
var base_speed: float
var is_attacking: bool = false

var can_attack: bool = true

var is_dead: bool = false
var entered: bool = false
var direction: Vector2

var current_animation: String = ""

enum EnemyBehavior {
	HUNTER,
	FLANKER,
	CHARGER
}

enum ChargeState {
	APPROACH,
	PREPARING,
	DASHING,
	RECOVERING
}

var behavior: EnemyBehavior = EnemyBehavior.HUNTER
var charge_state: ChargeState = ChargeState.APPROACH

var orbit_angle: float = 0.0
var orbit_direction: float = 1.0

var charge_direction: Vector2 = Vector2.ZERO
var behavior_timer: float = 0.0

var charge_speed_multiplier: float = 3.2
var orbit_radius: float = 150.0
var orbit_speed: float = 1.4


func _ready() -> void:
	# Dupliquer le matériau pour éviter de modifier les autres ennemis
	if sprite.material:
		sprite.material = sprite.material.duplicate()

	# Ajouter l'ennemi au groupe
	add_to_group("enemies")

	# Déterminer la direction initiale vers le centre de l'écran
	var screen_rect = get_viewport_rect()
	var dist = screen_rect.get_center() - position

	if abs(dist.x) > abs(dist.y):
		direction = Vector2(sign(dist.x), 0)
	else:
		direction = Vector2(0, sign(dist.y))
	
	base_health = health
	base_speed = speed
	
	choose_behavior()

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_instance_valid(player):
		return

	if not entered:
		velocity = direction * speed
		move_and_slide()
		update_animation()
		update_sprite_direction()
		return

	match behavior:
		EnemyBehavior.HUNTER:
			update_hunter()

		EnemyBehavior.FLANKER:
			update_flanker(delta)

		EnemyBehavior.CHARGER:
			update_charger(delta)

	move_and_slide()
	
	update_animation()
	update_sprite_direction()


func take_damage(amount: int) -> void:
	$hit.pitch_scale = randf_range(0.9, 1.1)
	$hit.play()
	if is_dead:
		return

	# Afficher les dégâts
	if damage_number_scene:
		var damage_number = damage_number_scene.instantiate()

		get_tree().current_scene.add_child(damage_number)

		damage_number.global_position = global_position

		damage_number.setup(amount)

	# Retirer les points de vie
	health -= amount
	$HealthBar_ennemie.value = health

	# Déclencher la mort
	if health <= 0:
		is_dead = true
		call_deferred("_finish_death")

func _finish_death() -> void:
	# Arrêter les déplacements et traitements
	set_process(false)
	set_physics_process(false)

	# Retirer l'ennemi du groupe
	remove_from_group("enemies")
	
	CrankManager.register_kill(crank_reward)

	# Désactiver les collisions
	$CollisionShape2D.set_deferred("disabled", true)

	$Area2D.set_deferred("monitoring", false)
	$Area2D.set_deferred("monitorable", false)

	for child in $Area2D.get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)

	# Supprimer la barre de vie
	$HealthBar_ennemie.queue_free()

	# Faire apparaître l'orbe d'XP
	if xp_orb_scene:
		var orb = xp_orb_scene.instantiate()
		get_tree().current_scene.add_child(orb)
		orb.global_position = global_position
		orb.xp_amount = CrankManager.get_enemy_xp_amount(xp_drop_amount)
	else:
		push_warning("Aucune scène XP Orb assignée à cet ennemi !")

	# Animation de disparition
	var shader_material := sprite.material as ShaderMaterial

	if shader_material:
		shader_material.set_shader_parameter("progress", 0.0)

		var tween := create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)

		tween.tween_property(
			shader_material,
			"shader_parameter/progress",
			1.0,
			4.0
		)

		tween.tween_callback(queue_free)
	else:
		queue_free()


func _on_entrance_timer_timeout() -> void:
	entered = true


func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_dead:
		return

	if body == player:
		hit_player.emit()

	if body.is_in_group("player"):
		if can_attack:
			can_attack = false

			# Lancer l'animation d'attaque
			play_attack_animation()

			body.take_damage(contact_damage)

			await get_tree().create_timer(attack_cooldown).timeout

			if is_instance_valid(self) and not is_dead:
				can_attack = true

func apply_crank_difficulty(health_multiplier: float, speed_multiplier: float) -> void:
	health = maxi(1, roundi(base_health * health_multiplier))
	speed = base_speed * speed_multiplier

	var health_bar = get_node_or_null("HealthBar_ennemie")

	if health_bar:
		health_bar.max_value = health
		health_bar.value = health

func choose_behavior() -> void:
	var difficulty: float = CrankManager.get_difficulty()
	var roll: float = randf()

	if difficulty < 4.0:
		behavior = EnemyBehavior.HUNTER

	elif difficulty < 8.0:
		if roll < 0.35:
			behavior = EnemyBehavior.FLANKER
		else:
			behavior = EnemyBehavior.HUNTER

	else:
		if roll < 0.30:
			behavior = EnemyBehavior.CHARGER
		elif roll < 0.65:
			behavior = EnemyBehavior.FLANKER
		else:
			behavior = EnemyBehavior.HUNTER

	orbit_angle = global_position.angle_to_point(player.global_position)
	orbit_direction = -1.0 if randf() < 0.5 else 1.0

func update_hunter() -> void:
	direction = (
		player.global_position - global_position
	).normalized()

	velocity = direction * speed

func update_flanker(delta: float) -> void:
	orbit_angle += delta * orbit_speed * orbit_direction

	var orbit_position: Vector2 = player.global_position + Vector2.RIGHT.rotated(orbit_angle) * orbit_radius

	direction = (
		orbit_position - global_position
	).normalized()

	velocity = direction * speed

func update_charger(delta: float) -> void:
	behavior_timer -= delta

	match charge_state:

		ChargeState.APPROACH:
			direction = (
				player.global_position - global_position
			).normalized()

			velocity = direction * speed

			if global_position.distance_to(player.global_position) < 260.0:
				charge_state = ChargeState.PREPARING
				behavior_timer = 0.7
				velocity = Vector2.ZERO

		ChargeState.PREPARING:
			velocity = Vector2.ZERO

			if behavior_timer <= 0.0:
				charge_direction = (
					player.global_position - global_position
				).normalized()

				charge_state = ChargeState.DASHING
				behavior_timer = 0.55

		ChargeState.DASHING:
			direction = charge_direction
			velocity = charge_direction * speed * charge_speed_multiplier

			if behavior_timer <= 0.0:
				charge_state = ChargeState.RECOVERING
				behavior_timer = 0.9
				velocity = Vector2.ZERO

		ChargeState.RECOVERING:
			velocity = Vector2.ZERO

			if behavior_timer <= 0.0:
				charge_state = ChargeState.APPROACH

func update_animation() -> void:
	if is_dead or is_attacking:
		return

	var animation_name := "Walk" if velocity.length_squared() > 1.0 else "Idle"

	if current_animation != animation_name:
		current_animation = animation_name
		sprite.play(animation_name)

func update_sprite_direction() -> void:
	if not is_instance_valid(player):
		return

	var horizontal_direction := player.global_position.x - global_position.x

	if behavior == EnemyBehavior.CHARGER and charge_state == ChargeState.DASHING:
		horizontal_direction = charge_direction.x

	if horizontal_direction > 1.0:
		sprite.flip_h = true
	elif horizontal_direction < -1.0:
		sprite.flip_h = false

func play_attack_animation() -> void:
	if is_dead or is_attacking:
		return

	is_attacking = true
	current_animation = "Attack"

	sprite.play("Attack")

	await sprite.animation_finished

	if is_instance_valid(self) and not is_dead:
		is_attacking = false
