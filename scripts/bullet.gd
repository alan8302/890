extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 720.0
var damage: float = 24.0
var owner_peer_id: int = 1
var lifetime: float = 1.5

@onready var collision: CollisionShape2D = $CollisionShape
@onready var sprite: Polygon2D = $Sprite

func _ready() -> void:
	collision.shape = CircleShape2D.new()
	collision.shape.radius = 5
	collision_mask = 4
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
