extends Node2D

@export var ally_scene_abs:PackedScene
@export var enemy_scene_abs:PackedScene
@export var board_scene:PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameStateSynced.game_start.connect(_on_game_start_recieved)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

#Changes the scene based on 
func _on_game_start_recieved():
	if not multiplayer.is_server():
		return
	start_game_ui.rpc()
	

@rpc("authority","call_local","reliable")
func start_game_ui():
	$HighLevelUI.queue_free()
	var board = board_scene.instantiate()
	add_child(board)
	
	#team is the team associated to the player that the peer owns.
	var team = GameStateSynced.get_team(multiplayer.get_unique_id())
	if team == "ally":
		var scene = ally_scene_abs.instantiate()
		add_child(scene)
	elif team == "enemy":
		var scene = enemy_scene_abs.instantiate()
		add_child(scene)
	
