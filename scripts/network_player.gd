extends CharacterBody2D

const SPEED = 300.0

#the peer_id of the player controlling it.
var peer_id


func _enter_tree() -> void:
	#The player has authority on the synchronizer only: it cant control anything else
	peer_id = name.to_int()
	GameState.peer_ids.append(peer_id)
	$InputSynchronizer.set_multiplayer_authority(peer_id)
	

func _ready():
	#Setup role choice
	$Label.text = name
	
func _physics_process(_delta:float)->void:
	#Can only move if its the server moving them. The server gets input info 
	#through the InputSynchroniser
	if !is_multiplayer_authority():return
	
	#Retrieves position from the InputSynchronizer.
	#This is only called if it's the player instance running on the server
	velocity = $InputSynchronizer.input_direction*SPEED
	move_and_slide()

	
