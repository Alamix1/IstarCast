extends MultiplayerSynchronizer

#Serves as the communication node between the server and the clients.
@export
var input_direction:Vector2 = Vector2.ZERO
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#print("name=", get_parent().name, " owner=", get_multiplayer_authority(), " me=", multiplayer.get_unique_id(), "dir", input_direction)
	if not is_multiplayer_authority():
		
		return
	#This is only run by the player as to prevent server override.
	input_direction = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	
