extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 720.0
var damage: float = 24.0
var owner_peer_id: int = 1
var lifetime: float = 1.5

var collision_shape: CollisionShape2D
var body_sprite: Polygon2D

func _ready() -> void:
	collision_layer = 8
	collision_mask = 4

	collision_shape = CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.0
	collision_shape.shape = shape
	add_child(collision_shape)

	body_sprite = Polygon2D.new()
	body_sprite.color = Color(1.0, 0.85, 0.35)
	body_sprite.polygon = PackedVector2Array([Vector2(-5,-5), Vector2(5,-5), Vector2(5,5), Vector2(-5,5)])
	add_child(body_sprite)

	body_entered.connect(_on_body_entered)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage.rpc(damage)
		queue_free()
