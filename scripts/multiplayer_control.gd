extends Control

@export var address = "127.0.0.1"
@export var port = 2137
var peer

func _ready() -> void:
	multiplayer.peer_connected.connect(peer_connected)
	multiplayer.peer_disconnected.connect(peer_disconnected)
	multiplayer.connected_to_server.connect(connected_to_server)
	multiplayer.connection_failed.connect(connection_failed)

func peer_connected(id):
	print("player connected ", id)
func peer_disconnected(id):
	print("player disconnected ", id)
func connected_to_server():
	send_player_info.rpc_id(1, multiplayer.get_unique_id(), $name_entry.text, $ColorPicker.color)
	print("connected to server")
func connection_failed():
	print("connection failed")

@rpc("any_peer")
func send_player_info(id, name, color):
	if !GameManager.players.has(id):
		GameManager.players[id] = {
			"name": name,
			"color": color,
		}
	if multiplayer.is_server(): # this is weird, check it out later
		for i in GameManager.players:
			send_player_info.rpc(i, GameManager.players[i].name, GameManager.players[i].color)

func _on_host_button_down() -> void:
	peer = ENetMultiplayerPeer.new()
	var server_creation = peer.create_server(port, 8)
	if server_creation != OK:
		print("hosting error ", server_creation)
		return
	peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.set_multiplayer_peer(peer)
	print("server created")
	send_player_info(multiplayer.get_unique_id(), $name_entry.text, $ColorPicker.color)

func _on_join_button_down() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(address, port)
	peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.set_multiplayer_peer(peer)

@rpc("any_peer","call_local")
func start_game():
	var scene = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(scene)
	self.hide()

func _on_play_button_down() -> void:
	start_game.rpc()
