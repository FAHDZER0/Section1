extends Node

##############################################
# Godot Score Submission - Direct Integration
# This script posts scores directly to your backend server
# Copy this to your Godot project and customize as needed
##############################################

# ========== CONFIGURATION ==========
# UPDATE THIS WITH YOUR NGROK URL!
const API_URL = "https://your-ngrok-id.ngrok.io/submit_score"

# These will be received from the player.html page
var player_name: String = ""
var player_token: String = ""

# ========== INITIALIZATION ==========
func _ready():
	# For HTML5 builds, listen for player data from JavaScript
	if OS.has_feature("web"):
		setup_javascript_bridge()
	else:
		# For testing in editor, use dummy values
		player_name = "TestPlayer"
		player_token = "GAME2025"
		print("⚠ Running in editor - using test credentials")

# Set up communication with the player.html page
func setup_javascript_bridge():
	# Register callback for receiving player data
	var callback = JavaScriptBridge.create_callback(_on_player_data_received)
	JavaScriptBridge.get_interface("window").godotReceivePlayerData = callback
	
	# Listen for messages from parent page
	JavaScriptBridge.eval("""
		window.addEventListener('message', function(event) {
			if (event.data.type === 'PLAYER_DATA') {
				if (window.godotReceivePlayerData) {
					window.godotReceivePlayerData(
						event.data.name,
						event.data.token
					);
				}
			}
		});
	""")
	
	print("✓ JavaScript bridge initialized")

# Called when player data is received from JavaScript
func _on_player_data_received(args):
	if args.size() >= 2:
		player_name = args[0]
		player_token = args[1]
		print("✓ Player ready: " + player_name + " (token: " + player_token + ")")

# ========== SCORE SUBMISSION ==========

# Call this function when your game ends
# Example: submit_score(final_score)
func submit_score(score: int):
	if player_name == "" or player_token == "":
		push_error("❌ Cannot submit score: Player data not initialized")
		return
	
	print("📤 Submitting score: " + str(score) + " for " + player_name)
	
	# Create HTTP request node
	var http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_score_submitted)
	
	# Prepare request body
	var body = {
		"player": player_name,
		"score": score,
		"token": player_token
	}
	
	var headers = ["Content-Type: application/json"]
	var json_body = JSON.stringify(body)
	
	# Send POST request
	var error = http_request.request(API_URL, headers, HTTPClient.METHOD_POST, json_body)
	
	if error != OK:
		push_error("❌ HTTP request failed: " + str(error))
		_show_error_message("Network error - score not submitted")

# Called when score submission completes
func _on_score_submitted(result, response_code, headers, body):
	var response_text = body.get_string_from_utf8()
	print("📥 Server response (" + str(response_code) + "): " + response_text)
	
	# Parse JSON response
	var json = JSON.new()
	var parse_result = json.parse(response_text)
	
	if parse_result != OK:
		push_error("❌ Failed to parse server response")
		_show_error_message("Invalid server response")
		return
	
	var response = json.get_data()
	
	# Handle response
	if response_code == 200 and response.get("success", false):
		print("✅ Score submitted successfully!")
		_show_success_message("Score submitted: " + str(response.entry.score) + " points")
	else:
		var error_msg = response.get("error", "Unknown error")
		push_error("❌ Score submission failed: " + error_msg)
		_show_error_message("Submission failed: " + error_msg)

# ========== UI FEEDBACK ==========
# Customize these functions based on your game's UI

func _show_success_message(message: String):
	print("💚 " + message)
	# TODO: Show success popup in your game
	# Example: $SuccessPopup.show_message(message)

func _show_error_message(message: String):
	print("💔 " + message)
	# TODO: Show error popup in your game
	# Example: $ErrorPopup.show_message(message)

# ========== EXAMPLE USAGE ==========
# Add this to your game's main script:

# Example: When game ends
func _on_game_over():
	var final_score = calculate_final_score()
	submit_score(final_score)

# Example: Calculate score
func calculate_final_score() -> int:
	# Your scoring logic here
	return 850
