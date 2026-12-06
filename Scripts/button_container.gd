extends VBoxContainer

signal spawned

func _ready():
	spawn()

func spawn():
	modulate.a = 0.0 # invisible
	pivot_offset.y = size.y # pivot at bottom (for scaling)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	
	tween.tween_property(self, "modulate:a", 1.0, 0.3)
	tween.parallel().tween_property(self, "scale:x", 1.0, 0.3).from(-0.5)
	
	# optional, emits the spawned signal once the whole tween is done
	tween.tween_callback(spawned.emit)
