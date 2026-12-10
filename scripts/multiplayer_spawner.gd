extends MultiplayerSpawner
@export var network_player:PackedScene


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.peer_connected.connect(spawn_player)

#Called by every peer on receival of peer_connected. Only the server can spawn the player
func spawn_player(id:int)->void:
	if !multiplayer.is_server(): return
	var player: Node = network_player.instantiate()
	#Set the name of the player as the name of the peer who controls it.
	player.name = str(id)
	
	get_node(spawn_path).call_deferred("add_child",player)
	
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
