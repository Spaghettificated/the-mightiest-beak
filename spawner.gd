extends Node

#var pigeon_scene = preload("res://pigeon.tscn")
@export var pigeon_scene: PackedScene
#var pigeon_scene = preload("res://true_pigeon.tscn")

func spawn_player(spawnpoint_id, player_id):
	print("spawning player ", player_id, " as ", spawnpoint_id, " with name ", GameManager.players[player_id]["name"], " and color ", GameManager.players[player_id]["color"])
	var pos = (get_child(spawnpoint_id) as Node3D).global_position
	var player = pigeon_scene.instantiate()
	player.name = str(player_id)
	player.position = pos
	player.set_player_name(GameManager.players[player_id]["name"])
	player.set_player_color(GameManager.players[player_id]["color"])
	add_sibling(player)
	
func spawn_all():
	var idx = 0
	for i in GameManager.players:
		print(multiplayer.get_unique_id(), ": spawn player ", i, " as ", idx, " with name ", GameManager.players[i]["name"], " and color ", GameManager.players[i]["color"])
		spawn_player(idx, i)
		idx+=1
