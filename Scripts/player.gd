
extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $Sprite2D

@export var speed: float = 300.0
@export_category("Health")
@export var max_health: int = 100

var current_health: int = 100
var is_dead: bool = false
var last_direction: String = "S"
var damage_multiplier: float = 1.0
var move_speed_multiplier: float = 1.0

signal health_changed(current_health: int, max_health: int)

func _ready() -> void:
	current_health = max_health

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(
		"left",
		"right",
		"up",
		"down"
	)

	velocity = direction * speed * move_speed_multiplier
	move_and_slide()

	update_animation(direction)


func update_animation(direction: Vector2) -> void:

	if direction == Vector2.ZERO:
		play_direction("idle_")
		return

	var angle := rad_to_deg(direction.angle())

	if angle >= -22.5 and angle < 22.5:
		last_direction = "E"

	elif angle >= 22.5 and angle < 67.5:
		last_direction = "SE"

	elif angle >= 67.5 and angle < 112.5:
		last_direction = "S"

	elif angle >= 112.5 and angle < 157.5:
		last_direction = "SE"
		
	elif angle >= 157.5 or angle < -157.5:
		last_direction = "E"

	elif angle >= -157.5 and angle < -112.5:
		last_direction = "NE"

	elif angle >= -112.5 and angle < -67.5:
		last_direction = "N"

	elif angle >= -67.5 and angle < -22.5:
		last_direction = "NE"

	play_direction("walk_")


func play_direction(prefix: String) -> void:
	anim.flip_h = false

	var animation_name := prefix + last_direction

	if last_direction == "E" and Input.is_action_pressed("left"):
		anim.flip_h = true

	elif last_direction == "S" and Input.is_action_pressed("left"):
		anim.flip_h = true

	elif last_direction == "SE" and Input.is_action_pressed("left"):
		anim.flip_h = true

	elif last_direction == "NE" and Input.is_action_pressed("left"):
		anim.flip_h = true

	anim.play(animation_name)

func take_damage(amount: int) -> void:
	if is_dead or amount <= 0:
		return

	current_health = max(0, current_health - amount)
	health_changed.emit(current_health, max_health)

	if current_health <= 0:
		die()


func heal(amount: int) -> void:
	if is_dead or amount <= 0:
		return

	current_health = min(max_health, current_health + amount)
	health_changed.emit(current_health, max_health)


func die() -> void:
	if is_dead:
		return

	is_dead = true
	print("JOUEUR MORT")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		take_damage(10)

	if event.is_action_pressed("ui_cancel"):
		heal(10)


func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"max_hp":
			max_health += 30
			current_health = min(current_health + 30, max_health)

		"max_hp_2":
			max_health += 60
			current_health = min(current_health + 60, max_health)

		"damage":
			damage_multiplier += 0.25

		"damage_2":
			damage_multiplier += 0.50

		"speed":
			move_speed_multiplier += 0.10

	# Actualise immédiatement toute l'interface.
	health_changed.emit(current_health, max_health)

	print("Amélioration obtenue : ", upgrade_id)
	print("PV : ", current_health, " / ", max_health)
