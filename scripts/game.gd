extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const HeroMenuScript = preload("res://scripts/hero_menu.gd")
const HUDScript = preload("res://scripts/hud.gd")

var peers: Array[int] = []
var wave: int = 1
var enemies_remaining: int = 0
var spawn_timer: float = 0.0
var virtual_move: Vector2 = Vector2.ZERO
var hero_menu: Node
var game_hud: Control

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

	game_hud = Control.new()
	game_hud.set_script(HUDScript)
	game_hud.name = "GameHUD"
	game_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$UI.add_child(game_hud)

	hero_menu = Node.new()
	hero_menu.set_script(HeroMenuScript)
	hero_menu.name = "HeroMenuNode"
	add_child(hero_menu)
	_build_mobile_controls()

func _build_mobile_controls() -> void:
	if not (OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()):
		return
	var canvas := CanvasLayer.new()
	canvas.name = "MobileControls"
	add_child(canvas)

	var joystick := Control.new()
	joystick.name = "Joystick"
	joystick.position = Vector2(35, 500)
	joystick.size = Vector2(180, 180)
	canvas.add_child(joystick)

	var base := ColorRect.new()
	base.position = Vector2(20, 20)
	base.size = Vector2(140, 140)
	base.color = Color(0.20, 0.24, 0.32, 0.70)
	joystick.add_child(base)

	var shoot := Button.new()
	shoot.text = "射擊"
	shoot.position = Vector2(1080, 530)
	shoot.size = Vector2(150, 150)
	canvas.add_child(shoot)

	var skill := Button.new()
	skill.text = "技能"
	skill.position = Vector2(920, 560)
	skill.size = Vector2(120, 120)
	canvas.add_child(skill)

	joystick.gui_input.connect(func(event: InputEvent):
		if event is InputEventScreenTouch:
			if event.pressed:
				_update_virtual_move(event.position - joystick.position - Vector2(90, 90))
			else:
				virtual_move = Vector2.ZERO
		elif event is InputEventScreenDrag:
			_update_virtual_move(event.position - joystick.position - Vector2(90, 90)))
	shoot.button_down.connect(func(): set_meta("shooting", true))
	shoot.button_up.connect(func(): set_meta("shooting", false))
	skill.pressed.connect(func(): set_meta("skill_pressed", true))
	set_meta("shooting", false)
	set_meta("skill_pressed", false)

func _update_virtual_move(offset: Vector2) -> void:
	if offset.length() > 72.0:
		offset = offset.normalized() * 72.0
	virtual_move = offset / 72.0

func host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(7777, 3) != OK:
		status.text = "無法建立房間"
		return
	multiplayer.multiplayer_peer = peer
	peers = [1]
	lobby.hide()
	hud.show()
	_show_hero_menu()
	_spawn_player(1)
	_start_wave()

func join_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var host := address.text.strip_edges()
	if host.is_empty(): host = "127.0.0.1"
	if peer.create_client(host, 7777) != OK:
		status.text = "無法連線"
		return
	multiplayer.multiplayer_peer = peer
	lobby.hide()
	hud.show()
	status.text = "正在連線…"

func _show_hero_menu() -> void:
	if hero_menu:
		hero_menu.build_hero_menu($UI/HUD, self)

func _connected() -> void:
	status.text = "已加入房間"
	_show_hero_menu()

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
		if not peers.has(id): peers.append(id)
		_spawn_player(id)

func _peer_disconnected(id: int) -> void:
	peers.erase(id)
	var player_name := "Player_%d" % id
	var player := get_node_or_null(player_name)
	if player:
		player.queue_free()
	game_hud.remove_player(player_name)

func _spawn_player(id: int) -> void:
	if get_node_or_null("Player_%d" % id): return
	var player := CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.name = "Player_%d" % id
	player.owner_peer_id = id
	player.hero_index = hero_menu.get_selected(id) if hero_menu else peers.size() % 6
	player.position = $Map/SpawnA.position + Vector2(peers.size() * 35, peers.size() % 2 * 28)
	player.set_multiplayer_authority(id)
	add_child(player, true)
	game_hud.call_deferred("add_player", player)

func _start_wave() -> void:
	if not multiplayer.is_server(): return
	enemies_remaining = 6 + wave * 3
	spawn_timer = 0.0
	var text := "第 %d 波 · 剩餘 %d" % [wave, enemies_remaining]
	status.text = text
	game_hud.set_status(text)

func _process(delta: float) -> void:
	if not multiplayer.is_server(): return
	if enemies_remaining > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			spawn_timer = max(0.28, 1.0 - wave * 0.05)
			_spawn_enemy()
			enemies_remaining -= 1
	elif get_tree().get_nodes_in_group("enemies").is_empty():
		wave += 1
		_start_wave()

func _spawn_enemy() -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(EnemyScript)
	enemy.name = "Enemy_%d" % randi()
	enemy.max_health = 55.0 + wave * 13.0
	enemy.health = enemy.max_health
	enemy.speed = 48.0 + wave * 3.5
	match randi_range(0, 3):
		0: enemy.position = Vector2(randf_range(20,1260), -35)
		1: enemy.position = Vector2(randf_range(20,1260), 755)
		2: enemy.position = Vector2(-35, randf_range(20,700))
		3: enemy.position = Vector2(1315, randf_range(20,700))
	add_child(enemy, true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if multiplayer.multiplayer_peer:
			multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
		lobby.show()
		hud.hide()
