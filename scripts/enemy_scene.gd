extends Control

#The board is added by main.gd just before this scene, as a sibling named "Board"
@onready var board = get_parent().get_node("Board")

func _ready() -> void:
	#Let clicks go through this scene to reach _unhandled_input
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	#Make the pawn exactly the size of one square
	$Pawn.scale = board.cell_size() / $Pawn.texture.get_size()
	#Redraw whenever the server sends new enemy data
	GameState.enemy_state_changed.connect(_refresh)
	_refresh()

#Updates the label and the pawn position from GameState
func _refresh() -> void:
	$MovesLabel.text = "Déplacements : %d" % GameState.enemy_moves_left
	$Pawn.visible = MapData.in_grid(GameState.enemy_pos)
	$Pawn.global_position = board.cell_to_world(GameState.enemy_pos)

#Left click on a square: ask the server to move there
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell: Vector2i = board.world_to_cell(get_global_mouse_position())
		GameState.request_enemy_move.rpc_id(1, cell)
