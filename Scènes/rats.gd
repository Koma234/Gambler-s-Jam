
extends CharacterBody2D

signal hit_player

# =====================================
# RÉFÉRENCES
# =====================================

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $HealthBar_ennemie

# =====================================
# CONFIGURATION
# =====================================

@export_category("Movement")
@export var speed: float = 180.0

@export_category("Health")
@export var max_health: int = 20

@export_category("Attack")
@export var contact_damage: int = 5
@export var attack_cooldown: float = 1.0

@export_category("XP Drop")
@export var xp_orb_scene: PackedScene
@export var xp_drop_amount: int = 5

@export_category("CRANK")
@export var crank_reward: float = 0.20

@export_category("Damage Numbers")
@export var damage_number_scene: PackedScene

# =====================================
# VARIABLES
# =====================================

var current_health: float
var player: Node2D

var can_attack: bool = true
var is_attacking: bool = false
var is_dead: bool = false

var current_animation: String = ""


# =====================================
# INITIALISATION
# =====================================

func _ready() -> void:
	if sprite.material:
		sprite.material = sprite.material.duplicate()

	add_to_group("enemies")

	current_health = max_health

	health_bar.max_value = max_health
	health_bar.value = current_health

	player = get_tree().get_first_node_in_group("player") as Node2D

	sprite.play("Idle")


# =====================================
# DÉPLACEMENT
# =====================================

func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation()
		return

	var direction := global_position.direction_to(
		player.global_position
	)

	velocity = direction * speed

	move_and_slide()

	update_animation()
	update_sprite_direction()


# =====================================
# ANIMATIONS
# =====================================

func update_animation() -> void:
	if is_attacking or is_dead:
		return

	var animation_name := "Walk" if velocity.length_squared() > 1.0 else "Idle"

	if current_animation != animation_name:
		current_animation = animation_name
		sprite.play(animation_name)


func update_sprite_direction() -> void:
	if not is_instance_valid(player):
		return

	var direction_x := player.global_position.x - global_position.x

	if direction_x > 1.0:
		sprite.flip_h = true
	elif direction_x < -1.0:
		sprite.flip_h = false


func play_attack_animation() -> void:
	if is_attacking or is_dead:
		return

	is_attacking = true
	current_animation = "Attack"
	sprite.play("Attack")

	await sprite.animation_finished

	if is_instance_valid(self) and not is_dead:
		is_attacking = false


# =====================================
# ATTAQUE AU CONTACT
# =====================================

func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_dead:
		return

	if body.is_in_group("player") and can_attack:
		can_attack = false

		hit_player.emit()
		play_attack_animation()

		if body.has_method("take_damage"):
			body.take_damage(contact_damage)

		await get_tree().create_timer(attack_cooldown).timeout

		if is_instance_valid(self) and not is_dead:
			can_attack = true


# =====================================
# SANTÉ ET DIFFICULTÉ
# =====================================

func apply_crank_difficulty(
	health_multiplier: float,
	speed_multiplier: float
) -> void:
	max_health = maxi(1, roundi(max_health * health_multiplier))
	current_health = max_health

	speed *= speed_multiplier

	health_bar.max_value = max_health
	health_bar.value = current_health


func take_damage(amount: int) -> void:
	$hit.pitch_scale = randf_range(0.9, 1.1)
	$hit.play()
	if is_dead:
		return

	if damage_number_scene:
		var damage_number = damage_number_scene.instantiate()

		get_tree().current_scene.add_child(damage_number)
		damage_number.global_position = global_position
		damage_number.setup(amount, false, false)

	current_health -= amount
	health_bar.value = maxf(current_health, 0.0)

	if current_health <= 0:
		die()


# =====================================
# MORT ET RÉCOMPENSES
# =====================================

func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	# Retirer l'ennemi des groupes
	remove_from_group("enemies")

	# Récompense CRANK
	CrankManager.register_kill(crank_reward)

	# Désactiver les collisions après le traitement physique
	call_deferred("disable_collisions")

	# Supprimer la barre de vie
	health_bar.queue_free()

	if xp_orb_scene:
		spawn_xp_orb.call_deferred()
	else:
		push_warning("Rat : aucune scène XP Orb assignée !")

	# Animation de dissolution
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

func disable_collisions() -> void:
	if not is_inside_tree():
		return

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	$CollisionShape2D.set_deferred("disabled", true)

	$Area2D.set_deferred("monitoring", false)
	$Area2D.set_deferred("monitorable", false)

	for child in $Area2D.get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)

func spawn_xp_orb() -> void:
	if not is_inside_tree():
		return

	var orb = xp_orb_scene.instantiate()

	get_tree().current_scene.add_child(orb)

	orb.global_position = global_position
	orb.xp_amount = CrankManager.get_enemy_xp_amount(xp_drop_amount)
