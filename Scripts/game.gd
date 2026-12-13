extends Node2D

var max_enemies : int

func _ready() -> void:
	max_enemies = 10
	$Player/DeathScreen.visible = false
	$Player/Camera2D/Music.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_ennemy_spawner_hit_p() -> void:
	pass
