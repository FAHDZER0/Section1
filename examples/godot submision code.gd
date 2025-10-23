extends Control

enum GameState { IDLE, START_GAME, ROLLING, GAME_OVER, BETWEEN_ROLLS }

@onready var sushi_sprite = $SushiSprite
@onready var sequence_container = $SequenceContainer
@onready var message_label = $MessageLabel
@onready var score_label = $ScoreLabel 
@onready var qte_timer = $QTETimer 
@onready var start_button = $StartButton
@onready var game_timer = $GameTimer
@onready var game_time_label = $GameTimeLabel

# إضافة متغيرات الأزرار
@onready var up_button = $UpButton
@onready var down_button = $DownButton
@onready var left_button = $LeftButton
@onready var right_button = $RightButton

var current_state = GameState.IDLE
var current_sequence = []
var player_input_index = 0
var score = 0
var combo_count = 0
var roll_time = 3.0

# متغير لتخزين أفضل نتيجة يتم تحميلها من الملف
var high_score = 0
# مسار ملف حفظ النتيجة (يتم الحفظ في مجلد بيانات المستخدم)
const HIGH_SCORE_FILE = "user://sushi_game_high_score.sav"

const GAME_DURATION = 15.0
const INPUT_ACTIONS = ["ui_up", "ui_down", "ui_left", "ui_right"]

# ===============================================
# Backend Integration Variables
# ===============================================
var score_submitted = false

const ARROW_WIDTH = 17
const ARROW_HEIGHT = 16
const ARROW_SHEETS = {
	"ui_up": preload("res://assets/ARROWUP.png"),
	"ui_down": preload("res://assets/ARROWDOWN.png"),
	"ui_left": preload("res://assets/ARROWLEFT.png"),
	"ui_right": preload("res://assets/ARROWRIGHT.png")
}
const IDLE_RECT = Rect2(0, 0, ARROW_WIDTH, ARROW_HEIGHT)
const PRESSED_RECT = Rect2(ARROW_WIDTH, 0, ARROW_WIDTH, ARROW_HEIGHT)

# دوال الحفظ والتحميل الجديدة
func load_high_score():
	if FileAccess.file_exists(HIGH_SCORE_FILE):
		var file = FileAccess.open(HIGH_SCORE_FILE, FileAccess.READ)
		if file and not file.eof_reached():
			# قراءة أول سطر وتحويله إلى عدد صحيح
			var content = file.get_line()
			high_score = content.to_int()
		if file:
			file.close()

func save_high_score():
	var file = FileAccess.open(HIGH_SCORE_FILE, FileAccess.WRITE)
	if file:
		# تخزين أفضل نتيجة في سطر واحد
		file.store_line(str(high_score))
		file.close()


func _ready():
	# تحميل النتيجة القياسية عند تشغيل اللعبة
	load_high_score()
	
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)
	if qte_timer:
		qte_timer.timeout.connect(_on_qte_timer_timeout)
	if game_timer:
		game_timer.timeout.connect(_on_game_timer_timeout)
	
	update_game_state(GameState.IDLE)


func _process(_delta):
	if current_state == GameState.ROLLING or current_state == GameState.START_GAME:
		if game_time_label:
			if game_timer:
				game_time_label.text = "الوقت: %.1f" % game_timer.time_left


func _input(event):
	var pressed_action = ""
	
	if event.is_action_pressed("ui_up"):
		pressed_action = "ui_up"
	elif event.is_action_pressed("ui_down"):
		pressed_action = "ui_down"
	elif event.is_action_pressed("ui_left"):
		pressed_action = "ui_left"
	elif event.is_action_pressed("ui_right"):
		pressed_action = "ui_right"

	if pressed_action != "":
		process_action_press(pressed_action)


func update_game_state(new_state):
	current_state = new_state
	
	# التحكم في إظهار وإخفاء أزرار الـ QTE
	var show_qte_buttons = current_state == GameState.ROLLING or current_state == GameState.START_GAME
	
	if up_button: up_button.visible = show_qte_buttons
	if down_button: down_button.visible = show_qte_buttons
	if left_button: left_button.visible = show_qte_buttons
	if right_button: right_button.visible = show_qte_buttons
	
	match current_state:
		GameState.IDLE:
			score = 0; combo_count = 0
			score_submitted = false  # Reset submission flag
			if score_label:
				score_label.text = "النتيجة: %d" % score
			if start_button:
				start_button.text = "ابدأ اللعبة!"; start_button.visible = true
			if game_time_label:
				game_time_label.visible = false
			if message_label:
				# عرض أفضل نتيجة مخزنة 
				message_label.text = "اضغط ابدأ! (أفضل نتيجة: %d)" % high_score
			if sequence_container:
				for child in sequence_container.get_children(): child.queue_free()

		GameState.START_GAME:
			if start_button:
				start_button.visible = false
			if game_time_label:
				game_time_label.visible = true
			if game_timer:
				game_timer.start(GAME_DURATION)
			score = 0; combo_count = 0
			score_submitted = false  # Reset submission flag
			if score_label:
				score_label.text = "النتيجة: %d" % score
			start_new_roll()

		GameState.ROLLING:
			pass 

		GameState.GAME_OVER:
			if qte_timer:
				qte_timer.stop()
			
			# Submit score to backend (only once)
			if not score_submitted:
				submit_score_to_backend(score)
				score_submitted = true
			
			# منطق تخزين النتيجة القياسية
			var final_message = "خلصنا لعب,(for now) نتيجة حضرتك! : %d" % score
			if score > high_score:
				high_score = score
				save_high_score() # حفظ النتيجة الجديدة
				final_message += "\nرقم قياسي جديد! 🎉"
			
			if start_button:
				start_button.text = "تلعب تاني؟"; start_button.visible = true
			if game_time_label:
				game_time_label.visible = false
			if message_label:
				message_label.text = final_message # عرض رسالة النهاية
			if sequence_container:
				for child in sequence_container.get_children(): child.queue_free()
		
		GameState.BETWEEN_ROLLS:
			pass


func start_new_roll():
	if current_state == GameState.GAME_OVER: return
	current_state = GameState.ROLLING
	if message_label:
		message_label.text = "يتم الطبخ !"
	generate_new_sequence(4); display_sequence()
	player_input_index = 0
	
	if qte_timer:
		qte_timer.wait_time = roll_time
		qte_timer.start()
	if sushi_sprite:
		sushi_sprite.texture = load("res://assets/sushi_idle.png")


func generate_new_sequence(length):
	current_sequence.clear()
	for i in range(length): current_sequence.append(INPUT_ACTIONS.pick_random())

func display_sequence():
	if not sequence_container: return
	for child in sequence_container.get_children(): child.queue_free()
	for action in current_sequence:
		var atlas_tex = AtlasTexture.new()
		if ARROW_SHEETS.has(action):
			atlas_tex.atlas = ARROW_SHEETS[action]; atlas_tex.region = IDLE_RECT 
			var arrow_image = TextureRect.new()
			arrow_image.texture = atlas_tex
			arrow_image.custom_minimum_size = Vector2(ARROW_WIDTH, ARROW_HEIGHT)
			arrow_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			arrow_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sequence_container.add_child(arrow_image)


func handle_success():
	score += 10; combo_count += 1
	var combo_bonus = (combo_count - 1) * 5
	score += combo_bonus
	
	if score_label: 
		score_label.text = "النتيجة: %d" % score
	
	if message_label: 
		if combo_bonus > 0: message_label.text = "طرش الطرش! +10 (بونص +%d)" % combo_bonus
		else: message_label.text = "طرش! +10"
	
	if sushi_sprite: 
		sushi_sprite.texture = load("res://assets/sushi_success.png")
	
	current_state = GameState.BETWEEN_ROLLS
	if qte_timer:
		qte_timer.wait_time = 0.5
		qte_timer.start()


func handle_fail(is_timeout = false):
	score -= 5; combo_count = 0
	
	if score_label: 
		score_label.text = "الاسكور : %d" % score
	
	if message_label: 
		if is_timeout: message_label.text = "هنام ولا اية ! -5"
		else: message_label.text = "غلط يصحبي ! -5"
	
	if sushi_sprite: 
		sushi_sprite.texture = load("res://assets/sushi_fail.png")

	current_state = GameState.BETWEEN_ROLLS
	if qte_timer:
		qte_timer.wait_time = 0.5
		qte_timer.start()


func process_action_press(action_name):
	if current_state != GameState.ROLLING:
		return
	
	if player_input_index >= current_sequence.size():
		return 

	var expected_action = current_sequence[player_input_index]
	
	if action_name == expected_action:
		if sequence_container and player_input_index < sequence_container.get_child_count():
			var arrow_node = sequence_container.get_child(player_input_index) as TextureRect
			var atlas_tex = arrow_node.texture as AtlasTexture 
			atlas_tex.region = PRESSED_RECT
			player_input_index += 1
			if player_input_index == current_sequence.size():
				handle_success()
		else:
			handle_fail()
	else:
		handle_fail()


func _on_start_button_pressed():
	update_game_state(GameState.START_GAME)


func _on_qte_timer_timeout():
	if current_state == GameState.ROLLING:
		handle_fail(true) 
	
	elif current_state == GameState.BETWEEN_ROLLS:
		if game_timer and game_timer.time_left > 0:
			start_new_roll() 
		else:
			if current_state != GameState.GAME_OVER:
				update_game_state(GameState.GAME_OVER)


func _on_game_timer_timeout():
	if current_state != GameState.GAME_OVER:
		update_game_state(GameState.GAME_OVER)

func _on_UpButton_pressed():
	process_action_press("ui_up")

func _on_DownButton_pressed():
	process_action_press("ui_down")

func _on_LeftButton_pressed():
	process_action_press("ui_left")

func _on_RightButton_pressed():
	process_action_press("ui_right")


# ===============================================
# BACKEND SCORE SUBMISSION
# ===============================================

# Submit score to backend using JavaScript bridge
# This works when the game is embedded in player.html
func submit_score_to_backend(final_score: int):
	print("📤 Submitting score to backend: " + str(final_score))
	
	# Check if running in web browser
	if OS.has_feature("web"):
		# Send message to parent window (player.html)
		# The game runs in an iframe, so we need to use postMessage
		JavaScriptBridge.eval("""
			if (window.parent && window.parent.submitScore) {
				// Try calling parent's submitScore function directly
				window.parent.submitScore(""" + str(final_score) + """);
				console.log('✅ Score submitted to parent via function call: """ + str(final_score) + """');
			} else if (window.parent) {
				// Fallback: use postMessage
				window.parent.postMessage({
					type: 'SUBMIT_SCORE',
					score: """ + str(final_score) + """
				}, '*');
				console.log('✅ Score sent to parent via postMessage: """ + str(final_score) + """');
			} else {
				console.warn('⚠ Parent window not found - make sure game is embedded in player.html');
			}
		""")
		
		print("✅ Score submission call sent to player.html")
	else:
		print("⚠ Not running in web browser - score not submitted to backend")
		push_warning("Game must be running in web browser to submit scores")
