extends Control

@onready var background = $Background
@onready var level_label = $LevelLabel
@onready var lives_label = $LivesLabel
@onready var board_grid = $BoardGrid
@onready var number_buttons = $NumberButtons
@onready var action_buttons = $ActionButtons

# Real AdMob Ad Unit IDs
var banner_id = "ca-app-pub-3620129121552586/5927942966"
var rewarded_id = "ca-app-pub-3620129121552586/3935158260"

var ad_view = null
var rewarded_ad = null

var bg_colors = [
	Color("#1A1A2E"),
	Color("#2D142C"),
	Color("#0F3460"),
	Color("#1B4332"),
	Color("#3C1642"),
	Color("#2B2D42")
]
var color_index = 0

var current_level = 1
var score = 0
var best_score = 0
var player_name = "Player"
var lives = 3
var selected_cell: Button = null
var grid_size = 9
var solution = []
var puzzle = []
var card_style: StyleBoxFlat
var alt_card_style: StyleBoxFlat

var menu_overlay: ColorRect
var leaderboard_overlay: ColorRect
var leaderboard_text: Label
var name_input: LineEdit
var score_label: Label
var best_label: Label

func _ready():
	load_player_data()
	card_style = StyleBoxFlat.new()
	card_style.bg_color = Color("#2A2D43")
	card_style.set_corner_radius_all(8)
	alt_card_style = StyleBoxFlat.new()
	alt_card_style.bg_color = Color("#1F2235")
	alt_card_style.set_corner_radius_all(8)
	lives_label.position = Vector2(40, 35)
	score_label = Label.new()
	score_label.position = Vector2(270, 37)
	score_label.add_theme_font_size_override("font_size", 32)
	score_label.modulate = Color("#FFD369")
	add_child(score_label)
	
	board_grid.position = Vector2(55, 130)
	board_grid.add_theme_constant_override("h_separation", 6)
	board_grid.add_theme_constant_override("v_separation", 6)
	number_buttons.position = Vector2(45, 760)
	number_buttons.add_theme_constant_override("separation", 6)
	action_buttons.position = Vector2(130, 865)
	create_action_buttons()
	create_main_menu()
	create_leaderboard_popup()
	start_level(current_level)
	if OS.get_name() == "Android":
		await get_tree().create_timer(1.5).timeout
		setup_ads()
func create_main_menu():
	menu_overlay = ColorRect.new()
	menu_overlay.color = Color("#121324")
	menu_overlay.size = Vector2(720, 1280)
	add_child(menu_overlay)
	var title = Label.new()
	title.text = "NUMBER MASTER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(60, 140)
	title.custom_minimum_size = Vector2(600, 90)
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color("#4ECCA3"))
	menu_overlay.add_child(title)
	best_label = Label.new()
	best_label.text = "BEST SCORE: " + str(best_score)
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best_label.position = Vector2(110, 240)
	best_label.custom_minimum_size = Vector2(500, 50)
	best_label.add_theme_font_size_override("font_size", 34)
	best_label.add_theme_color_override("font_color", Color("#FFD369"))
	menu_overlay.add_child(best_label)
	name_input = LineEdit.new()
	name_input.text = player_name
	name_input.placeholder_text = "Enter Your Name"
	name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_input.position = Vector2(160, 320)
	name_input.custom_minimum_size = Vector2(400, 70)
	name_input.add_theme_font_size_override("font_size", 30)
	name_input.text_changed.connect(_on_name_changed)
	menu_overlay.add_child(name_input)
	var play_btn = Button.new()
	play_btn.text = "PLAY"
	play_btn.position = Vector2(160, 420)
	play_btn.custom_minimum_size = Vector2(400, 100)
	var play_style = StyleBoxFlat.new()
	play_style.bg_color = Color("#00ADB5")
	play_style.set_corner_radius_all(20)
	play_btn.add_theme_stylebox_override("normal", play_style)
	play_btn.add_theme_stylebox_override("hover", play_style)
	play_btn.add_theme_font_size_override("font_size", 44)
	play_btn.add_theme_color_override("font_color", Color.WHITE)
	play_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	play_btn.pressed.connect(_on_play_pressed)
	menu_overlay.add_child(play_btn)
	var rank_btn = Button.new()
	rank_btn.text = "LEADERBOARD"
	rank_btn.position = Vector2(160, 545)
	rank_btn.custom_minimum_size = Vector2(400, 85)
	rank_btn.add_theme_stylebox_override("normal", card_style)
	rank_btn.add_theme_font_size_override("font_size", 32)
	rank_btn.add_theme_color_override("font_color", Color("#FFD369"))
	rank_btn.pressed.connect(_on_open_leaderboard)
	menu_overlay.add_child(rank_btn)
	var theme_btn = Button.new()
	theme_btn.text = "THEME"
	theme_btn.position = Vector2(160, 650)
	theme_btn.custom_minimum_size = Vector2(400, 85)
	theme_btn.add_theme_stylebox_override("normal", card_style)
	theme_btn.add_theme_font_size_override("font_size", 32)
	theme_btn.add_theme_color_override("font_color", Color.WHITE)
	theme_btn.pressed.connect(_on_change_bg_pressed)
	menu_overlay.add_child(theme_btn)

func create_leaderboard_popup():
	leaderboard_overlay = ColorRect.new()
	leaderboard_overlay.color = Color("#121324")
	leaderboard_overlay.size = Vector2(720, 1280)
	leaderboard_overlay.visible = false
	add_child(leaderboard_overlay)
	var header = Label.new()
	header.text = "TOP PLAYERS"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.position = Vector2(60, 80)
	header.custom_minimum_size = Vector2(600, 70)
	header.add_theme_font_size_override("font_size", 44)
	header.add_theme_color_override("font_color", Color("#FFD369"))
	leaderboard_overlay.add_child(header)
	leaderboard_text = Label.new()
	leaderboard_text.text = ""
	leaderboard_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leaderboard_text.position = Vector2(60, 180)
	leaderboard_text.custom_minimum_size = Vector2(600, 600)
	leaderboard_text.add_theme_font_size_override("font_size", 32)
	leaderboard_overlay.add_child(leaderboard_text)
	var close_btn = Button.new()
	close_btn.text = "CLOSE"
	close_btn.position = Vector2(210, 810)
	close_btn.custom_minimum_size = Vector2(300, 80)
	close_btn.add_theme_stylebox_override("normal", card_style)
	close_btn.add_theme_font_size_override("font_size", 32)
	close_btn.pressed.connect(func(): leaderboard_overlay.visible = false)
	leaderboard_overlay.add_child(close_btn)

func _on_open_leaderboard():
	leaderboard_overlay.visible = true
	leaderboard_text.text = "1. " + player_name + "  -  " + str(best_score)

func _on_name_changed(new_text: String):
	player_name = new_text.strip_edges()
	if player_name == "":
		player_name = "Player"
	save_player_data()

func _on_play_pressed():
	var tween = create_tween()
	tween.tween_property(menu_overlay, "modulate:a", 0.0, 0.3)
	await tween.finished
	menu_overlay.visible = false

func create_action_buttons():
	for child in action_buttons.get_children():
		child.queue_free()
	var hint_btn = Button.new()
	hint_btn.text = "HINT"
	hint_btn.custom_minimum_size = Vector2(180, 75)
	hint_btn.add_theme_stylebox_override("normal", card_style)
	hint_btn.add_theme_font_size_override("font_size", 26)
	hint_btn.add_theme_color_override("font_color", Color.WHITE)
	hint_btn.pressed.connect(_on_hint_pressed)
	action_buttons.add_child(hint_btn)
	var color_btn = Button.new()
	color_btn.text = "THEME"
	color_btn.custom_minimum_size = Vector2(180, 75)
	color_btn.add_theme_stylebox_override("normal", card_style)
	color_btn.add_theme_font_size_override("font_size", 26)
	color_btn.add_theme_color_override("font_color", Color.WHITE)
	color_btn.pressed.connect(_on_change_bg_pressed)
	action_buttons.add_child(color_btn)
	var home_btn = Button.new()
	home_btn.text = "HOME"
	home_btn.custom_minimum_size = Vector2(110, 75)
	home_btn.add_theme_stylebox_override("normal", card_style)
	home_btn.add_theme_font_size_override("font_size", 24)
	home_btn.pressed.connect(_on_home_pressed)
	action_buttons.add_child(home_btn)

func _on_home_pressed():
	best_label.text = "BEST SCORE: " + str(best_score)
	menu_overlay.visible = true
	menu_overlay.modulate.a = 1.0

func _on_change_bg_pressed():
	color_index = (color_index + 1) % bg_colors.size()
	background.color = bg_colors[color_index]
	menu_overlay.color = bg_colors[color_index].darkened(0.2)
func start_level(lvl: int):
	lives = 3
	update_lives_ui()
	update_score_ui()
	color_index = (lvl - 1) % bg_colors.size()
	var tween = create_tween()
	tween.tween_property(background, "color", bg_colors[color_index], 0.8)
	level_label.text = "LVL: " + str(lvl)
	grid_size = 9
	board_grid.columns = 9
	generate_valid_sudoku(lvl)
	draw_board()
	draw_number_pad()

func update_lives_ui():
	lives_label.text = "LIVES: " + str(lives)

func update_score_ui():
	score_label.text = "SCORE: " + str(score)

func generate_valid_sudoku(lvl: int):
	solution.clear()
	puzzle.clear()
	var nums = [1, 2, 3, 4, 5, 6, 7, 8, 9]
	nums.shuffle()
	var grid = []
	for r in range(9):
		var row = []
		for c in range(9):
			var idx = (r * 3 + int(r / 3) + c) % 9
			row.append(nums[idx])
		grid.append(row)
	for band in range(3):
		var r1 = band * 3 + (randi() % 3)
		var r2 = band * 3 + (randi() % 3)
		var temp = grid[r1]
		grid[r1] = grid[r2]
		grid[r2] = temp
	for stack in range(3):
		var c1 = stack * 3 + (randi() % 3)
		var c2 = stack * 3 + (randi() % 3)
		for r in range(9):
			var temp = grid[r][c1]
			grid[r][c1] = grid[r][c2]
			grid[r][c2] = temp
	for r in range(9):
		solution.append(grid[r].duplicate())
		puzzle.append(grid[r].duplicate())
	var empty_cells = clamp(10 + (lvl * 3), 12, 52)
	var hidden = 0
	while hidden < empty_cells:
		var r = randi() % 9
		var c = randi() % 9
		if puzzle[r][c] != 0:
			puzzle[r][c] = 0
			hidden += 1

func draw_board():
	for child in board_grid.get_children():
		child.queue_free()
	for r in range(9):
		for c in range(9):
			var btn = Button.new()
			btn.custom_minimum_size = Vector2(62, 62)
			var box_index = int(r / 3) + int(c / 3)
			var style_to_use = card_style if box_index % 2 == 0 else alt_card_style
			btn.add_theme_stylebox_override("normal", style_to_use)
			btn.add_theme_font_size_override("font_size", 28)
			var val = puzzle[r][c]
			if val != 0:
				btn.text = str(val)
				btn.modulate = Color("#4ECCA3")
				btn.disabled = true
			else:
				btn.text = ""
				btn.set_meta("row", r)
				btn.set_meta("col", c)
				btn.pressed.connect(_on_cell_pressed.bind(btn))
			board_grid.add_child(btn)

func draw_number_pad():
	for child in number_buttons.get_children():
		child.queue_free()
	for num in range(1, 10):
		var btn = Button.new()
		btn.text = str(num)
		btn.custom_minimum_size = Vector2(64, 78)
		btn.add_theme_stylebox_override("normal", card_style)
		btn.add_theme_font_size_override("font_size", 32)
		btn.pressed.connect(_on_number_pressed.bind(num))
		number_buttons.add_child(btn)

func _on_cell_pressed(cell: Button):
	if selected_cell:
		selected_cell.modulate = Color.WHITE
	selected_cell = cell
	selected_cell.modulate = Color("#FFD369")

func _on_number_pressed(num: int):
	if selected_cell == null:
		return
	var r = selected_cell.get_meta("row")
	var c = selected_cell.get_meta("col")
	if solution[r][c] == num:
		selected_cell.text = str(num)
		selected_cell.modulate = Color("#FFD369")
		selected_cell.disabled = true
		puzzle[r][c] = num
		selected_cell = null
		score += 10 * current_level
		if score > best_score:
			best_score = score
			save_player_data()
		update_score_ui()
		check_win()
	else:
		lives -= 1
		update_lives_ui()
		var tween = create_tween()
		selected_cell.modulate = Color("#FF4C4C")
		tween.tween_property(selected_cell, "modulate", Color("#FFD369"), 0.4)
		if lives <= 0:
			await get_tree().create_timer(0.5).timeout
			score = 0
			start_level(current_level)

func _on_hint_pressed():
	if OS.get_name() == "Android" and rewarded_ad != null:
		var reward_callback = OnUserEarnedRewardListener.new()
		reward_callback.on_user_earned_reward = func(_reward):
			give_free_hint()
		rewarded_ad.show(reward_callback)
		load_rewarded_ad()
	else:
		give_free_hint()

func give_free_hint():
	for child in board_grid.get_children():
		if child is Button and not child.disabled:
			var r = child.get_meta("row")
			var c = child.get_meta("col")
			var correct_num = solution[r][c]
			child.text = str(correct_num)
			child.modulate = Color("#00ADB5")
			child.disabled = true
			puzzle[r][c] = correct_num
			if selected_cell == child:
				selected_cell = null
			check_win()
			return

func setup_ads():
	var on_init := OnInitializationCompleteListener.new()
	on_init.on_initialization_complete = func(_status):
		var ad_size = AdSize.BANNER
		var ad_pos = AdPosition.Values.BOTTOM
		ad_view = AdView.new(banner_id, ad_size, ad_pos)
		ad_view.load_ad(AdRequest.new())
		ad_view.show()
		load_rewarded_ad()
	MobileAds.initialize(on_init)


func load_rewarded_ad():
	var callback = RewardedAdLoadCallback.new()
	callback.on_ad_loaded = func(ad): rewarded_ad = ad
	callback.on_ad_failed_to_load = func(_err): rewarded_ad = null
	RewardedAdLoader.new().load(rewarded_id, AdRequest.new(), callback)


func check_win():
	for r in range(9):
		for c in range(9):
			if puzzle[r][c] == 0:
				return
	await get_tree().create_timer(0.6).timeout
	current_level += 1
	start_level(current_level)

func save_player_data():
	var config = ConfigFile.new()
	config.set_value("Player", "best_score", best_score)
	config.set_value("Player", "name", player_name)
	config.save("user://savegame.cfg")

func load_player_data():
	var config = ConfigFile.new()
	if config.load("user://savegame.cfg") == OK:
		best_score = config.get_value("Player", "best_score", 0)
		player_name = config.get_value("Player", "name", "Player")
