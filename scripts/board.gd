extends Node2D

# Where the grid starts and ends inside plateau.png, in image pixels
@export var grid_top_left_px := Vector2(0, 250)
@export var grid_bottom_right_px := Vector2(9922, 6830)

@onready var sprite: Sprite2D = $Sprite2D

# Converts a pixel of the image into a position on screen
func _px_to_world(px: Vector2) -> Vector2:
	return sprite.to_global(px - sprite.texture.get_size() / 2.0)

# Size of one square on screen
func cell_size() -> Vector2:
	return (_px_to_world(grid_bottom_right_px) - _px_to_world(grid_top_left_px)) / Vector2(MapData.GRID_W, MapData.GRID_H)

# Square (column, row) -> screen position of its center
func cell_to_world(cell: Vector2i) -> Vector2:
	return _px_to_world(grid_top_left_px) + (Vector2(cell) + Vector2(0.5, 0.5)) * cell_size()

# Screen position -> square (column, row)
func world_to_cell(pos: Vector2) -> Vector2i:
	return Vector2i(((pos - _px_to_world(grid_top_left_px)) / cell_size()).floor())
