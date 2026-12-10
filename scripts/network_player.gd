extends CharacterBody2D

const SPEED = 300.0

#the id of the multiplayer. controlling it.
var owner_id


func _enter_tree() -> void:
	#The player has authority on the synchronizer only: it cant control anything else
	owner_id = name.to_int()
	GameState.peer_ids.append(owner_id)
	$InputSynchronizer.set_multiplayer_authority(owner_id)
	

func _ready():
	pass
	#Setup role choice
	
func _physics_process(_delta:float)->void:
	pass
	
