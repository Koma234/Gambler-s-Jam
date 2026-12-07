
extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $Sprite2D

@export var speed: float = 300.0
@export_category("Health")

var is_dead: bool = false
var last_direction: String = "S"

func _ready() -> void:
	pass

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

	velocity = direction * speed * PlayerStats.move_speed_multiplier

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
	if is_dead:
		return

	PlayerStats.take_damage(amount)

	if PlayerStats.current_health <= 0:
		die()


func heal(amount: int) -> void:
	if is_dead:
		return

	PlayerStats.heal(amount)


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	
	$DeathScreen.visible = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		pass
		#take_damage(10)

	if event.is_action_pressed("ui_cancel"):
		heal(10)
