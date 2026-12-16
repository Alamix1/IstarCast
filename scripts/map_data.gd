extends Node
#Map rules shared by every team: grid size and roads.

#Board size in squares
const GRID_W := 30
const GRID_H := 20
const ROADS_FILE := "res://data/roads.json"

#For each road dot (a square), the list of dots it is linked to by a road
var road_links := {}

func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(ROADS_FILE))
	if data == null:
		push_error("Could not read " + ROADS_FILE)
		return
	var dots := []
	for n in data["nodes"]:
		var cell := Vector2i(int(n[0]), int(n[1]))
		dots.append(cell)
		road_links[cell] = []
	for e in data["edges"]:
		var a: Vector2i = dots[int(e[0])]
		var b: Vector2i = dots[int(e[1])]
		road_links[a].append(b)
		road_links[b].append(a)
	print("MapData: ", dots.size(), " road dots loaded")

func in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_W and cell.y < GRID_H

func is_road_dot(cell: Vector2i) -> bool:
	return road_links.has(cell)

#Can a unit go from one square to another for 1 movement point?
#Yes if the square is next to it (4 directions), or if both are road dots linked by a road.
func can_move(from: Vector2i, to: Vector2i) -> bool:
	if not in_grid(to): return false
	var d := to - from
	if absi(d.x) + absi(d.y) == 1: return true
	return to in road_links.get(from, [])
