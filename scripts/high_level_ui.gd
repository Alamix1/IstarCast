extends Control

func _ready():
	GameStateSynced.team_changed.connect(_on_team_changed)

func _on_server_pressed() -> void:
	HighLevelNetworkHandler.start_server()


func _on_client_pressed() -> void:
	HighLevelNetworkHandler.start_client()


func _on_choose_enemy_pressed() -> void:
	if !multiplayer.is_server():
		$VBoxContainer/Client/ChooseAlly.disabled = true
		GameStateSynced.request_team.rpc_id(1,"enemy")
func _on_choose_ally_pressed() -> void:
	if !multiplayer.is_server():
		$VBoxContainer/Client/ChooseEnemy.disabled = true
		GameStateSynced.request_team.rpc_id(1,"ally")


func _on_team_changed(peer_id:int, team_id:String):
	disable_selected_team_button.rpc(team_id)

@rpc("authority","call_local","reliable")
func disable_selected_team_button(team_id):
	if team_id == "enemy":
		$VBoxContainer/Client/ChooseEnemy.disabled = true
	elif team_id == "ally":
		$VBoxContainer/Client/ChooseAlly.disabled = true



func _on_print_players_pressed() -> void:
	transfer_print_players_pressed.rpc_id(1)
@rpc("any_peer","call_remote","reliable")
func transfer_print_players_pressed():
	if not is_multiplayer_authority():
		return
	print(GameStateSynced.peer_ids)
func _on_team_debug_pressed() -> void:
	transfer_team_debug_pressed.rpc_id(1)
@rpc("any_peer","call_remote","reliable")
func transfer_team_debug_pressed():
	if not is_multiplayer_authority():
		return
	print(GameStateSynced.teams)
