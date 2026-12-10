extends Control

func _on_ready():
	$Label.set_text(multiplayer.name)

func _on_server_pressed() -> void:
	HighLevelNetworkHandler.start_server()


func _on_client_pressed() -> void:
	HighLevelNetworkHandler.start_client()


func _on_choose_enemy_pressed() -> void:
	if !multiplayer.is_server():
		$VBoxContainer/Client/ChooseAlly.disabled = true
		transfer_team_button_pressed.rpc_id(1,"enemy")
func _on_choose_ally_pressed() -> void:
	if !multiplayer.is_server():
		$VBoxContainer/Client/ChooseEnemy.disabled = true
		transfer_team_button_pressed.rpc_id(1,"ally")

#Any peer can transfer, but only the server can act and call set_team().
@rpc("any_peer","call_local","reliable")
func transfer_team_button_pressed(team_id:String):
	if not is_multiplayer_authority():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	set_team.rpc(team_id,sender_id)
	
@rpc("authority","call_local","reliable")
func set_team(team_id,sender_id):
	#Changes the team_id of the player who clicked.
	#TODO: use signals
	get_node("/root/Main/Players/"+str(sender_id)).team_id = team_id
	disable_team_button.rpc_id(1,team_id)
	
	
	
	
	
@rpc("authority","call_remote","reliable")
func disable_team_button(team_id:String):
	if team_id == "enemy":
		$VBoxContainer/Client/ChooseEnemy.disabled = true
	elif team_id == "ally":
		$VBoxContainer/Client/ChooseAlly.disabled = true
		
		
		
		
		

#func _on_print_players_pressed() -> void:
	#transfer_print_players_pressed.rpc_id(1)
#
#@rpc("any_peer","call_remote","reliable")
#func transfer_print_players_pressed():
	#if not is_multiplayer_authority():
		#return
	#print(get_node("/root/Main/Players").get_children())
#
#
#
##func _on_team_debug_pressed() -> void:
	##transfer_team_debug_pressed.rpc_id(1)
	#
##@rpc("any_peer","call_remote","reliable")
##func transfer_team_debug_pressed():
	##if not is_multiplayer_authority():
		##return
	##for player in get_node("/root/Main/Players").get_children():
		##print(get_node("/root/Main/Players/"+player.name).team_id, player.name)
