
extends CharacterBody2D

# =====================================
# RÉFÉRENCES
# =====================================

@onready var body: AnimatedSprite2D = $Body
@onready var gun: Node2D = $Gun


# =====================================
# CONFIGURATION
# =====================================

@export_category("Movement")
@export var speed: float = 300.0

@export_category("Damage Numbers")
@export var damage_number_scene: PackedScene


# =====================================
# VARIABLES
# =====================================

var is_dead: bool = false
var facing_right: bool = true

var original_gun_position: Vector2


# =====================================
# INITIALISATION
# =====================================

func _ready() -> void:
	original_gun_position = gun.position

	gun.aim_direction_changed.connect(
		_on_aim_direction_changed
	)

	body.play("Idle")


# =====================================
# DÉPLACEMENT
# =====================================

func _physics_process(_delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	var direction := Input.get_vector(
		"left",
		"right",
		"up",
		"down"
	)

	velocity = (
		direction
		* speed
		* PlayerStats.move_speed_multiplier
	)

	move_and_slide()

	# Animation de déplacement
	if direction.length_squared() > 0.001:
		if body.animation != "Walk":
			body.play("Walk")
	else:
		if body.animation != "Idle":
			body.play("Idle")

	# Orientation de secours
	if direction.x > 0.01:
		gun.set_facing(Vector2.RIGHT)

	elif direction.x < -0.01:
		gun.set_facing(Vector2.LEFT)


# =====================================
# ORIENTATION DU PERSONNAGE ET DU PISTOLET
# =====================================

func _on_aim_direction_changed(direction: Vector2) -> void:

	if direction.x > 0.20:
		facing_right = true
	elif direction.x < -0.20:
		facing_right = false

	body.flip_h = not facing_right

	var side := 1.0 if facing_right else -1.0

	gun.position.x = absf(original_gun_position.x) * side
	gun.z_index = 1 if facing_right else -1

# =====================================
# SANTÉ
# =====================================

func take_damage(amount: int) -> void:
	CrankManager.register_player_hit()
	
	if is_dead:
		return

	# Afficher les dégâts reçus
	if damage_number_scene:
		var damage_number = damage_number_scene.instantiate()

		get_tree().current_scene.add_child(damage_number)
		damage_number.global_position = global_position
		damage_number.setup(amount, false, true)

	PlayerStats.take_damage(amount)
	$Hit.pitch_scale = randf_range(0.9, 1.1)
	$Hit.play()

	if PlayerStats.current_health <= 0:
		die()


func heal(amount: int) -> void:
	if is_dead:
		return

	PlayerStats.heal(amount)


# =====================================
# MORT
# =====================================

func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	Engine.time_scale = 0.35

	await get_tree().create_timer(
		0.85, true, false, true
	).timeout

	Engine.time_scale = 1.0

	$DeathScreen.visible = true
	get_tree().paused = true


# =====================================
# INPUT
# =====================================

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		heal(10)
