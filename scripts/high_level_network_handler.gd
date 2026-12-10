extends Node

const IP_ADRESS: String = "127.0.0.1"
const PORT:int = 64321
var peer: ENetMultiplayerPeer


func start_server() ->void:
	peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	print("server started")
	get_window().title = "SERVER"
	
func start_client() ->void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADRESS,PORT)
	multiplayer.multiplayer_peer = peer
	print("client started")
	get_window().title = "CLIENT %d" % multiplayer.get_unique_id()
	
