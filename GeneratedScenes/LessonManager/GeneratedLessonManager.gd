extends Control


@onready var contents_canvas: CanvasLayer = $ContentsCanvas
@onready var next_button: Button = $ButtonsCanvas/ButtonContainer/NextMargin/NextButton

const STORY_SCENE = preload("uid://bakvp2vudvfqy")
const QUIZ_SCENE = preload("uid://7rov3h1r8pnk")
const WORD_SCENE = preload("uid://divch3hk5xww0")

var lessonArray: Array[PackedScene]
var lessonName: StringName

var isSkipEnabled: bool

var index = 0

#change which module is loaded.
func changeContents (new_scene: PackedScene):
	#When there is the canvas isn't empty,
	if contents_canvas != null:
		#remove each node that is a child of the current contents_canvas
		for node in contents_canvas.get_children():
			node.queue_free()
	
	#instantiate the new scene
	var new = new_scene.instantiate()
	new.canContinue.connect(_can_continue)
	#make new scene a child of contents_canvas
	contents_canvas.add_child(new)
	
	#disable next button until canContinue signal is emitted
	next_button.disabled = !(isSkipEnabled)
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

func _can_continue() -> void:
	next_button.disabled = false

func read_json(file_path: String):
	# Check if the file exists
	if not FileAccess.file_exists(file_path):
		push_error("File not found: " + file_path)
		return null

	# Open the file and read its text content
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_text = file.get_as_text()
	file.close()

	# Parse the JSON string into a Dictionary or Array
	var json = JSON.new()
	var error = json.parse(json_text)
	
	if error == OK:
		return json.data # Returns a Dictionary or Array depending on your JSON root
	else:
		push_error("JSON Parse Error: %s at line %d" % [json.get_error_message(), json.get_error_line()])
		return null
