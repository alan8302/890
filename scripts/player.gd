extends CharacterBody2D

signal health_changed(current: float, maximum: float)

const BulletScript = preload("res://scripts/bullet.gd")

var owner_peer_id: int = 1
var hero_index: int = 0
var hero_name: String = ""
var max_health: float = 100.0
var health: float = 100.0
var move_speed: float = 180.0
var bullet_damage: float = 22.0
var fire_cooldown: float = 0.22
var skill_cooldown: float = 8.0
var fire_timer: float = 0.0
var skill_timer: float = 0.0
var passive_timer: float = 0.0
var damage_reduction: float = 0.0

var body_sprite: Polygon2D
var gun_sprite: Polygon2D
var name_label: Label
var collision_shape: CollisionShape2D

func _ready() -> void:
	add_to_group("players")
	_build_visuals()
	configure_hero()

func _build_visuals() -> void:
	collision_shape = CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 18.0
	collision_shape.shape = shape
	add_child(collision_shape)

	body_sprite = Polygon2D.new()
	body_sprite.polygon = PackedVector2Array([Vector2(-18,-18), Vector2(18,-18), Vector2(18,18), Vector2(-18,18)])
	add_child(body_sprite)
	gun_sprite = Polygon2D.new()
	gun_sprite.polygon = PackedVector2Array([Vector2(10,-5), Vector2(38,-5), Vector2(38,5), Vector2(10,5)])
	gun_sprite.color = Color(0.82,0.88,1.0)
	add_child(gun_sprite)
	name_label = Label.new()
	name_label.position = Vector2(-45,-42)
	name_label.size = Vector2(90,24)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(name_label)

func configure_hero() -> void:
	var heroes := {
		0: ["先鋒", Color(0.25,0.65,1), 120.0,165.0,24.0,0.24,8.0],
		1: ["槍手", Color(1,0.55,0.22),90.0,190.0,18.0,0.12,6.0],
		2: ["遊俠", Color(0.35,0.90,0.55),85.0,205.0,28.0,0.30,9.0],
		3: ["守護者", Color(0.65,0.48,1),160.0,145.0,20.0,0.28,10.0],
		4: ["風暴使", Color(1,0.82,0.28),95.0,185.0,22.0,0.18,7.0],
		5: ["醫療兵", Color(1,0.42,0.65),110.0,175.0,16.0,0.20,11.0]
	}
	var data = heroes[hero_index]
	hero_name = data[0]; body_sprite.color = data[1]
	max_health = data[2]; health = max_health
	move_speed = data[3]; bullet_damage = data[4]
	fire_cooldown = data[5]; skill_cooldown = data[6]
	name_label.text = hero_name

func _physics_process(delta: float) -> void:
	if multiplayer.multiplayer_peer == null: return
	if multiplayer.get_unique_id() != owner_peer_id:
		move_and_slide(); return

	var move_direction := get_parent().virtual_move
	if move_direction == Vector2.ZERO:
		move_direction = Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = move_direction * move_speed
	move_and_slide()

	var target_position := get_global_mouse_position()
	var nearest: Node2D = null
	var nearest_distance := 520.0
	if get_parent().get_meta("shooting", false) or Input.is_action_pressed("shoot"):
		for enemy in get_tree().get_nodes_in_group("enemies"):
			var distance := global_position.distance_to(enemy.global_position)
			if distance < nearest_distance:
				nearest = enemy
				nearest_distance = distance
		if nearest: target_position = nearest.global_position

	gun_sprite.look_at(target_position)
	fire_timer -= delta
	skill_timer -= delta
	var wants_shoot := get_parent().get_meta("shooting", false) or Input.is_action_pressed("shoot")
	if wants_shoot and fire_timer <= 0.0:
		fire_timer = fire_cooldown
		shoot.rpc(global_position, target_position)
	var wants_skill := get_parent().get_meta("skill_pressed", false) or Input.is_action_pressed("skill")
	if wants_skill:
		get_parent().set_meta("skill_pressed", false)
		if skill_timer <= 0.0:
			skill_timer = skill_cooldown
			use_skill.rpc()

	apply_passive(delta)

func apply_passive(delta: float) -> void:
	passive_timer -= delta
	if passive_timer > 0.0: return
	passive_timer = 1.0
	match hero_index:
		0: health = min(max_health, health + 2.0) # 先鋒：戰場恢復
		1: bullet_damage = 18.0 if health / max_health < 0.5 else 24.0 # 憤怒
		2: move_speed = 220.0 if is_moving() else 205.0 # 疾行
		3: damage_reduction = 0.20 # 重甲
		4: pass # 風暴：縮短技能冷卻稍後由技能處理
		5: for player in get_tree().get_nodes_in_group("players"):
			if global_position.distance_to(player.global_position) < 230.0:
				player.health = min(player.max_health, player.health + 1.0)

func is_moving() -> bool:
	return velocity.length() > 10.0

@rpc("any_peer", "call_local", "reliable")
func shoot(origin: Vector2, target: Vector2) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if sender != 0 and sender != owner_peer_id: return
	var bullet := Area2D.new()
	bullet.set_script(BulletScript)
	bullet.position = origin
	bullet.direction = (target-origin).normalized()
	bullet.damage = bullet_damage
	bullet.owner_peer_id = owner_peer_id
	get_parent().add_child(bullet, true)

@rpc("any_peer", "call_local", "reliable")
func use_skill() -> void:
	match hero_index:
		0:
			move_speed += 90.0
			await get_tree().create_timer(2.5).timeout
			move_speed -= 90.0
		1:
			bullet_damage += 12.0
			await get_tree().create_timer(3.0).timeout
			bullet_damage -= 12.0
		2:
			fire_cooldown *= 0.45
			await get_tree().create_timer(3.5).timeout
			fire_cooldown /= 0.45
		3:
			damage_reduction = 0.55
			health = min(max_health, health + 45.0)
			await get_tree().create_timer(4.0).timeout
			damage_reduction = 0.20
		4:
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if global_position.distance_to(enemy.global_position) < 260.0:
					enemy.take_damage.rpc(40.0)
				# 風暴被動：擊殺或擊中會縮短技能冷卻
		5:
			for player in get_tree().get_nodes_in_group("players"):
				player.health = min(player.max_health, player.health + 28.0)

@rpc("authority", "call_local", "reliable")
func take_damage(amount: float) -> void:
	health -= amount * (1.0 - damage_reduction)
	health_changed.emit(health,max_health)
	if health <= 0.0: respawn.rpc()

@rpc("authority", "call_local", "reliable")
func respawn() -> void:
	health = max_health
	position = Vector2(220,360)
