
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

var can_attack: bool = true

var is_dead: bool = false
var entered: bool = false
var direction: Vector2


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


func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	if not is_instance_valid(player):
		return

	# Poursuivre le joueur après l'entrée
	if entered:
		direction = (player.global_position - global_position).normalized()

	velocity = direction * speed
	move_and_slide()


func take_damage(amount: int) -> void:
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
		orb.xp_amount = xp_drop_amount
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
			body.take_damage(contact_damage)
			can_attack = false

			await get_tree().create_timer(attack_cooldown).timeout

			can_attack = true
