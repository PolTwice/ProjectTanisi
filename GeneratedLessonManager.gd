extends Control


const STORY_SCENE = preload("uid://bakvp2vudvfqy")
const QUIZ_SCENE = preload("uid://7rov3h1r8pnk")
const WORD_SCENE = preload("uid://divch3hk5xww0")
@onready var contents_canvas: CanvasLayer = $ContentsCanvas

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	var word = WORD_SCENE.instantiate()
	word.EnglishButtonText = "George"
	word.CreeButtonText = "Castanza"
	
	contents_canvas.add_child(word)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
