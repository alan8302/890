extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const BulletScript = preload("res://scripts/bullet.gd")

var peers: Array[int] = []
var wave: int = 1
var enemies_remaining: int = 0
var spawn_timer: float = 0.0
var hero_for_next_peer: int = 0

@onready var lobby: Control = $UI/Lobby
@onready var hud: Control = $UI/HUD
@onready var status: Label = $UI/HUD/Status
@onready var address: LineEdit = $UI/Lobby/Panel/VBox/Address

func _ready() -> void:
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_failed)
	multiplayer.server_disconnected.connect(_disconnected)
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)

func host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(7777, 3) != OK:
		status.text = "無法建立房間"
		return
	multiplayer.multiplayer_peer = peer
	peers = [1]
	lobby.hide()
	hud.show()
	_spawn_player(1)
	_start_wave()

func join_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var host: String = address.text.strip_edges()
	if host.is_empty():
		host = "127.0.0.1"
	if peer.create_client(host, 7777) != OK:
		status.text = "無法連線"
		return
	multiplayer.multiplayer_peer = peer
	lobby.hide()
	hud.show()
	status.text = "正在連線…"

func _connected() -> void:
	status.text = "已加入房間 · 選擇英雄"

func _failed() -> void:
	status.text = "連線失敗"
	lobby.show()
	hud.hide()

func _disconnected() -> void:
	status.text = "伺服器已斷線"
	lobby.show()
	hud.hide()

func _peer_connected(id: int) -> void:
	if multiplayer.is_server():
		peers.append(id)
		_spawn_player(id)

func _peer_disconnected(id: int) -> void:
	peers.erase(id)
	var player := get_node_or_null("Player_%d" % id)
	if player:
		player.queue_free()

func _spawn_player(id: int) -> void:
	if get_node_or_null("Player_%d" % id):
		return
	var player := CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.name = "Player_%d" % id
	player.owner_peer_id = id
	player.hero_index = hero_for_next_peer % 6
	hero_for_next_peer += 1
	player.position = $Map/SpawnA.position + Vector2(peers.size() * 35, (peers.size() % 2) * 28)
	player.set_multiplayer_authority(id)
	add_child(player, true)

func _start_wave() -> void:
	if not multiplayer.is_server():
		return
	enemies_remaining = 6 + wave * 3
	spawn_timer = 0.0
	status.text = "第 %d 波 · 剩餘 %d" % [wave, enemies_remaining]

func _process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	if enemies_remaining > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			spawn_timer = max(0.28, 1.0 - wave * 0.05)
			_spawn_enemy()
			enemies_remaining -= 1
			status.text = "第 %d 波 · 剩餘 %d" % [wave, enemies_remaining]
	elif get_tree().get_nodes_in_group("enemies").is_empty():
		wave += 1
		await get_tree().create_timer(3.0).timeout
		_start_wave()

func _spawn_enemy() -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(EnemyScript)
	enemy.name = "Enemy_%d" % randi()
	enemy.max_health = 55.0 + wave * 13.0
	enemy.health = enemy.max_health
	enemy.speed = 48.0 + wave * 3.5
	var side := randi_range(0, 3)
	match side:
		0: enemy.position = Vector2(randf_range(20, 1260), -35)
		1: enemy.position = Vector2(randf_range(20, 1260), 755)
		2: enemy.position = Vector2(-35, randf_range(20, 700))
		3: enemy.position = Vector2(1315, randf_range(20, 700))
	add_child(enemy, true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if multiplayer.multiplayer_peer:
			multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
		lobby.show()
		hud.hide()
