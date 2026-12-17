extends Node

##This autoload is a way to modify, access and sync
## the variables in SYNCED, which are synced between all peers.

signal game_start
##GAME STAGE VARIABLES:
#Possibilities: "starting", "in play", "game over"
var game_state = "starting"
var turn = 1
#Possibilities: "card purchase", "enemy moving", "ally positioning", "outcome"
var turn_stage = "enemy moving"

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
const SYNCED := ["game_state","turn","turn_stage", "teams", "peer_ids", "money", "connaissance_reg"]

#emit when one of the synced variables has changed
signal state_changed

func get_state() -> Dictionary:
	var s := {}
	for key in SYNCED: s[key] = get(key)
	return s

# Server only: call this after any change
#Don't forget to push state for every meaningful action!
func push_state(to_peer := 0) -> void:
	if not multiplayer.is_server(): return
	if to_peer == 0: _apply_state.rpc(get_state())
	else: _apply_state.rpc_id(to_peer, get_state())

#Applies the state to all other players
@rpc("authority", "call_remote", "reliable")
func _apply_state(s: Dictionary) -> void:
	for key in s:
		if key in SYNCED: set(key, s[key])
	state_changed.emit()

#Call this when wanting to modify a variable in synced. TODO: make it with authority
func request_state_change(var_name:String, new_value) -> void:
	var var_to_modify = get(var_name)
	var_to_modify = new_value

func get_team(peer_id:int):
	return teams.get(peer_id,"")

func is_team_taken(team_id):
	return team_id in teams.values()

#Called when the player clicked on the team buttons, requests a team setup. TODO: make with request_team_change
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
	
	#Maladroit. Modify
	if len(teams.keys()) == len(peer_ids):
		#TODO: modify state accordingly.
		GameStateSynced.game_state = "in_play"
		GameState.setup_enemy()
		GameStateSynced.game_start.emit()
