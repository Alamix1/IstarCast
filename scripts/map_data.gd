extends Node
#Map rules shared by every team: grid size and roads.

#Grid width and height in number of squares
const GRID_W := 30
const GRID_H := 20
#One road per line: the squares it crosses, in order, from one dot to the next dot.
#Square name = "sub-region-column+row", e.g. "5-J3". First and last squares are the dots.
const ROADS_FILE := "res://data/roads.json"

#Every road dot (a square)
var road_dots := {}
#Every road, as the ordered list of squares it passes through (dot to dot)
var road_paths := []
#For each square that a road passes through: the numbers of the roads (in road_paths) that use it
var roads_at := {}

func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(ROADS_FILE))
	if data == null:
		push_error("Could not read " + ROADS_FILE)
		return
	for names in data["roads"]:
		var path := []
		for square_name in names:
			path.append(cell_from_name(square_name))
		var road_number := road_paths.size()
		road_paths.append(path)
		road_dots[path[0]] = true
		road_dots[path[-1]] = true
		for cell in path:
			if not roads_at.has(cell): roads_at[cell] = []
			roads_at[cell].append(road_number)
	print("MapData: ", road_dots.size(), " road dots, ", road_paths.size(), " roads loaded")

#"5-J3" -> Vector2i(column, row) on the 30x20 grid
func cell_from_name(square_name: String) -> Vector2i:
	var region := int(square_name[0]) - 1          #0..5
	var column := "ABCDEFGHIJ".find(square_name[2]) #0..9
	var row := int(square_name.substr(3)) - 1       #0..9
	return Vector2i((region % 3) * 10 + column, (region / 3) * 10 + row)

func in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_W and cell.y < GRID_H

func is_road_dot(cell: Vector2i) -> bool:
	return road_dots.has(cell)

#Can a unit go from one square to another for 1 movement point?
#- yes if the square is next to it (4 directions)
#- yes if it starts on a dot and the target is on a road leaving that dot
#  (it can stop anywhere on the road, but never goes past the next dot)
func can_move(from: Vector2i, to: Vector2i) -> bool:
	if not in_grid(to): return false
	var d := to - from
	if absi(d.x) + absi(d.y) == 1: return true
	if not is_road_dot(from): return false #roads can only be taken from a dot
	for road_number in roads_at.get(from, []):
		if to in road_paths[road_number]: return true
	return false
