extends Node

var selected_by_peer: Dictionary = {}

const HEROES := [
	{"name":"先鋒","subtitle":"衝鋒與恢復","color":Color("3fa8ff")},
	{"name":"槍手","subtitle":"爆發火力","color":Color("ff8c38")},
	{"name":"遊俠","subtitle":"疾速射擊","color":Color("59e68c")},
	{"name":"守護者","subtitle":"護盾重甲","color":Color("a67dff")},
	{"name":"風暴使","subtitle":"範圍打擊","color":Color("ffd247")},
	{"name":"醫療兵","subtitle":"團隊治療","color":Color("ff70a6")}
]

func build_hero_menu(parent: Control, game: Node) -> void:
	if parent.get_node_or_null("HeroMenuBuilt"):
		return
	var panel := PanelContainer.new()
	panel.name = "HeroMenuBuilt"
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top = -118.0
	panel.offset_left = 20.0
	panel.offset_right = -20.0
	panel.offset_bottom = -18.0
	parent.add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 10)
	panel.add_child(hbox)

	for i in range(HEROES.size()):
		var hero = HEROES[i]
		var button := Button.new()
		button.custom_minimum_size = Vector2(145, 82)
		button.text = hero.name + "\n" + hero.subtitle
		button.tooltip_text = hero.name
		button.pressed.connect(func():
			select_hero(game, i)
		)
		hbox.add_child(button)

func select_hero(game: Node, hero_index: int) -> void:
	selected_by_peer[multiplayer.get_unique_id()] = hero_index
	for node in game.get_children():
		if node is CharacterBody2D and node.name == "Player_%d" % multiplayer.get_unique_id():
			node.hero_index = hero_index
			node.configure_hero()
			return
	game.hero_for_next_peer = hero_index

func get_selected(peer_id: int) -> int:
	return int(selected_by_peer.get(peer_id, peer_id % HEROES.size()))
