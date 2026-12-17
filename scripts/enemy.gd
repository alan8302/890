extends CharacterBody2D

var max_health: float = 55.0
var health: float = 55.0
var speed: float = 50.0
var damage: float = 10.0
var attack_timer: float = 0.0

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 11

	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 17.0
	collision.shape = shape
	add_child(collision)

	var sprite := Polygon2D.new()
	sprite.color = Color(0.95,0.25,0.30)
	sprite.polygon = PackedVector2Array([Vector2(-17,-17),Vector2(17,-17),Vector2(17,17),Vector2(-17,17)])
	add_child(sprite)

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		move_and_slide()
		return

	var target: CharacterBody2D = null
	var nearest := INF
	for player in get_tree().get_nodes_in_group("players"):
		var distance := global_position.distance_to(player.global_position)
		if distance < nearest:
			target = player
			nearest = distance

	if target:
		velocity = global_position.direction_to(target.global_position) * speed
		move_and_slide()
		attack_timer -= delta
		if nearest < 34.0 and attack_timer <= 0.0:
			attack_timer = 0.7
			target.take_damage.rpc(damage)

@rpc("authority", "call_local", "reliable")
func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		queue_free()
