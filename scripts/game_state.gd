extends Node

signal game_start

##GAME STAGE VARIABLES:
#Possibilities: "starting", "in play", "game over"
var game_state = "starting"
var turn = 1
#Possibilities: "card purchase", "enemy moving", "ally positioning", "outcome"
var turn_stage = "enemy moving"

@onready var WINDOW_WIDTH = get_window().size.x
@onready var WINDOW_HEIGHT = get_window().size.y

##TEAM RELATED INFOS
signal team_changed(peer_id:int, team_id:String)
#IMPORTANT: these are not synced apart from the RPC. Peers should therefore not be able
#to choose their roles before every peer has joined the lobby.
var peer_ids = []
var teams: Dictionary = {}#peer_id:team_id

#ALLY-RELATED INFOS
var money = 0
#Idea: connaissance_reg[n-1] = connaissance de la région n
var connaissance_reg = [0,0,0,0,0,0]

#Synced variables
const SYNCED := ["turn_stage", "teams", "peer_ids", "money", "connaissance_reg"]
signal state_changed

func get_state() -> Dictionary:
	var s := {}
	for key in SYNCED: s[key] = get(key)
	return s

@rpc("authority", "call_remote", "reliable")
func _apply_state(s: Dictionary) -> void:
	for key in s:
		if key in SYNCED: set(key, s[key])
	state_changed.emit()

# Server only: call this after any change
#Don't forget to push state for every meaningful action!
func push_state(to_peer := 0) -> void:
	if not multiplayer.is_server(): return
	if to_peer == 0: _apply_state.rpc(get_state())
	else: _apply_state.rpc_id(to_peer, get_state())

func get_team(peer_id:int):
	return teams.get(peer_id,"")

func is_team_taken(team_id):
	return team_id in teams.values()

#Called when the player clicked on the team buttons, requests a team setup
@rpc("any_peer","call_remote","reliable")
func request_team(team_id:String):
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	if is_team_taken(team_id) or teams.has(sender_id):
		return
	teams[sender_id] = team_id
	team_changed.emit(sender_id,team_id)
	push_state()
	if len(teams.keys()) == len(peer_ids):
		game_state = "in_play"
		setup_enemy()
		game_start.emit()


	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass
	
	

##ENEMY-RELATED INFOS
#Private: only the server and the enemy player know them (not in SYNCED,
#otherwise the allies would receive the enemy position).
const ENEMY_GRID_W := 30
const ENEMY_GRID_H := 20
const ENEMY_MOVES_PER_TURN := 8
var enemy_pos := Vector2i(-1, -1)
var enemy_moves_left := 0
signal enemy_state_changed

#Returns the peer id of the enemy player (0 if none)
func get_enemy_peer() -> int:
	for id in teams:
		if teams[id] == "enemy": return id
	return 0

#Server only. Rules: a die roll gives the starting sub-region (1-3 top row, 4-6 bottom row).
#The enemy starts in the middle of that sub-region.
func setup_enemy() -> void:
	var region := randi_range(1, 6)
	enemy_pos = Vector2i(((region - 1) % 3) * 10 + 5, ((region - 1) / 3) * 10 + 5)
	enemy_moves_left = ENEMY_MOVES_PER_TURN
	push_enemy_state()

#Server only: sends the enemy data to the enemy player only
func push_enemy_state() -> void:
	if not multiplayer.is_server(): return
	var id := get_enemy_peer()
	if id != 0: _apply_enemy_state.rpc_id(id, enemy_pos, enemy_moves_left)

@rpc("authority", "call_remote", "reliable")
func _apply_enemy_state(pos: Vector2i, moves: int) -> void:
	enemy_pos = pos
	enemy_moves_left = moves
	enemy_state_changed.emit()

#Called by the enemy player when clicking a square. The server checks the move is legal.
@rpc("any_peer", "call_remote", "reliable")
func request_enemy_move(target: Vector2i) -> void:
	if not multiplayer.is_server(): return
	if multiplayer.get_remote_sender_id() != get_enemy_peer(): return
	if turn_stage != "enemy moving" or enemy_moves_left <= 0: return
	var d := target - enemy_pos
	if absi(d.x) + absi(d.y) != 1: return #only the 4 adjacent squares
	if target.x < 0 or target.y < 0 or target.x >= ENEMY_GRID_W or target.y >= ENEMY_GRID_H: return
	enemy_pos = target
	enemy_moves_left -= 1
	push_enemy_state()
