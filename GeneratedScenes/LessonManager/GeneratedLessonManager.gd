extends Control

@export var jsonFile: String

@onready var contents_canvas: CanvasLayer = $ContentsCanvas
@onready var back_button: Button = $ButtonsCanvas/ButtonContainer/BackMargin/BackButton
@onready var next_button: Button = $ButtonsCanvas/ButtonContainer/NextMargin/NextButton
@onready var lesson_complete: CanvasLayer = $LessonComplete

const STORY_SCENE = preload("uid://bakvp2vudvfqy")
const QUIZ_SCENE = preload("uid://7rov3h1r8pnk")
const WORD_SCENE = preload("uid://divch3hk5xww0")

var lessonArray: Array[Node]
var lessonName: StringName

var isSkipEnabled: bool

var index = 0

var lessonJson

#change which module is loaded.
func changeContents (new_scene: Node):
	#When there is the canvas isn't empty,
	if contents_canvas != null:
		#remove each node that is a child of the current contents_canvas
		for node in contents_canvas.get_children():
			node.queue_free()
	
	#instantiate the new scene
	
	new_scene.canContinue.connect(_can_continue)
	#make new scene a child of contents_canvas
	contents_canvas.add_child(new_scene)
	
	#disable next button until canContinue signal is emitted
	#next_button.disabled = !(isSkipEnabled)
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	lessonJson = read_json(jsonFile)
	createLessonArray()
	changeContents(lessonArray[0])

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

#for all the scenes in the json, create a word scene and a story
func createLessonArray():
	var index = 0
	for scene in lessonJson["scenes"]:
		lessonArray.append(createWord(index))
		lessonArray.append(createStory(index))
		index +=1

#instantiate a node for a story
func createStory(sceneNumber: int) -> Node:
	var storyScene = STORY_SCENE.instantiate()
	var sceneContents = lessonJson["scenes"][sceneNumber]
	
	storyScene.StoryText = sceneContents["text"]
	storyScene.EnglishTarget = sceneContents["EnglishWord"]
	storyScene.CreeTarget = sceneContents["CreeWord"]
	
	return storyScene

#instantiate a node for a word scene
func createWord(sceneNumber: int) -> Node:
	var wordScene = WORD_SCENE.instantiate()
	var sceneContents = lessonJson["scenes"][sceneNumber]
	
	wordScene.EnglishButtonText = sceneContents["EnglishWord"]
	wordScene.CreeButtonText = sceneContents["CreeWord"]
	
	return wordScene


func _on_next_button_pressed() -> void:
	index += 1

	if(index >= lessonArray.size()):
		completeLesson()
		next_button.disabled = true
		return
	
	changeContents(lessonArray[index])
	back_button.disabled = false

func _on_back_button_pressed() -> void:
	#deincrement the index
	index -= 1

	#if index is 0 or less, we can't deincrement anymore
	if(index < 1):
		back_button.disabled = true

	changeContents(lessonArray[index])
	next_button.disabled = false
	
func completeLesson():
	lesson_complete.visible = true
	GlobalState.setLessonCompleted(lessonName, true)
	GlobalState.saveData()
	return
