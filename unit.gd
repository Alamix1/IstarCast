extends Node2D

var id: StringName
var display_name: String
var detachment: StringName  # "ecarlate", "vert", "azur"
var deplacement: int
var endurance: int

#-1 pour sous région
var observation:int
var texture: Texture2D

var endurance_left

@export var data: UnitData

func _ready() -> void:
	texture = data.texture
	endurance = data.endurance
	endurance_left = endurance
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
