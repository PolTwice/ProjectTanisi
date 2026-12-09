extends Label

@export var float_distance: float = 150.0
@export var duration: float = 1.5

func _ready():
	# Create a tween to animate movement and fading simultaneously
	var tween = create_tween().set_parallel(true)
	
	# Float upward smoothly
	tween.tween_property(self, "position:y", position.y - float_distance, duration)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	var randX = (randf() - 0.5)*100
	tween.tween_property(self, "position:x",position.x + randX, duration)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# Fade out to transparent
	tween.tween_property(self, "modulate:a", 0.0, duration)\
		.set_ease(Tween.EASE_IN)
	
	# Delete the node once the animation finishes so memory stays clean
	tween.chain().tween_callback(queue_free)
