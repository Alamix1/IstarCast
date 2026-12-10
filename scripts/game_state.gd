extends Node

signal game_start
var game_state = "starting"

#players/team related infos
signal team_changed(peer_id:int, team_id:String)
#IMPORTANT: these are not synced apart from the RPC. Peers should therefore not be able
#to choose their roles before every peer has joined the lobby.
var peer_ids = []
var teams: Dictionary = {}#peer_id:team_id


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
	_apply_team.rpc(sender_id,team_id)

#Only the server can call this
@rpc("authority", "call_local", "reliable")
func _apply_team(peer_id: int, team_id: String):
	teams[peer_id] = team_id
	team_changed.emit(peer_id, team_id)
	if len(teams.keys()) == len(peer_ids):
		game_state = "in_play"
		game_start.emit()
		
	
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
