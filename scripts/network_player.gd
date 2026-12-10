extends CharacterBody2D

const SPEED = 300.0

@export
var team_id:String

func _enter_tree() -> void:
	#The player has authority on the synchronizer only: it cant control anything else
	$InputSynchronizer.set_multiplayer_authority(name.to_int())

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

	
