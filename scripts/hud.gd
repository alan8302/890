extends Control

var bars: Dictionary = {}
var status_label: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	status_label = Label.new()
	status_label.anchor_left = 0.5
	status_label.anchor_right = 0.5
	status_label.offset_left = -220
	status_label.offset_right = 220
	status_label.offset_top = 12
	status_label.offset_bottom = 52
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 20)
	add_child(status_label)

func set_status(text: String) -> void:
	status_label.text = text

func add_player(player: Node) -> void:
	if bars.has(player.name):
		return
	var wrapper := Control.new()
	wrapper.name = "HUD_" + str(player.name)
	wrapper.position = Vector2(player.position.x - 34, player.position.y - 48)
	wrapper.size = Vector2(68, 12)
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wrapper)

	var background := ColorRect.new()
	background.size = Vector2(68, 7)
	background.color = Color(0.08, 0.08, 0.10, 0.82)
	wrapper.add_child(background)

	var fill := ColorRect.new()
	fill.name = "Fill"
	fill.size = Vector2(68, 7)
	fill.color = Color(0.32, 0.88, 0.55)
	wrapper.add_child(fill)

	bars[player.name] = {"wrapper": wrapper, "fill": fill, "player": player}

func remove_player(player_name: String) -> void:
	if bars.has(player_name):
		bars[player_name].wrapper.queue_free()
		bars.erase(player_name)

func _process(_delta: float) -> void:
	for key in bars.keys():
		var entry = bars[key]
		var player = entry.player
		if not is_instance_valid(player):
			continue
		entry.wrapper.position = player.position - Vector2(34, 48)
		var ratio := 0.0
		if player.max_health > 0:
			ratio = clamp(player.health / player.max_health, 0.0, 1.0)
		entry.fill.size.x = 68.0 * ratio
