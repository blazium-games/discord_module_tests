extends Node

const READY_TIMEOUT_SEC := 120.0

var _auth_url := ""
var _client_id := 0


func _ready() -> void:
	_load_env()

	if not ClassDB.class_exists("Discord"):
		push_error("Discord module not compiled into this engine binary (module_discord_module_enabled=yes)")
		get_tree().quit(1)
		return

	if not Discord.is_available():
		push_error("Discord is not available — copy discord_partner_sdk.dll next to the executable.")
		get_tree().quit(1)
		return

	Discord.set_debug_logging(true)
	if Discord.initialize(_client_id) != OK:
		push_error("Discord.initialize(%d) failed: %s" % [_client_id, Discord.get_last_error()])
		get_tree().quit(1)
		return

	await _run_e2e()
	get_tree().quit(0)


func _load_env() -> void:
	var env_path := ProjectSettings.globalize_path("res://.env")
	if not FileAccess.file_exists(env_path):
		push_error("Missing .env at %s" % env_path)
		get_tree().quit(1)
		return

	var file := FileAccess.open(env_path, FileAccess.READ)
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		var eq := line.find("=")
		if eq <= 0:
			continue
		var key := line.substr(0, eq).strip_edges()
		var value := line.substr(eq + 1).strip_edges()
		match key:
			"DISCORD_AUTH_URL":
				_auth_url = value
			"DISCORD_CLIENT_ID":
				_client_id = int(value)
	file.close()

	if _auth_url.is_empty():
		push_error("DISCORD_AUTH_URL not set in .env")
		get_tree().quit(1)
		return
	if _client_id <= 0:
		push_error("DISCORD_CLIENT_ID not set in .env")
		get_tree().quit(1)
		return

	print("[e2e] client_id=%d auth_url=%s" % [_client_id, _auth_url])


func _run_e2e() -> void:
	print("[e2e] === waiting for Discord SDK ready ===")
	var elapsed := 0.0
	while elapsed < READY_TIMEOUT_SEC:
		Discord.run_callbacks()
		if Discord.get_connection_state() == Discord.STATE_READY:
			break
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1

	if Discord.get_connection_state() != Discord.STATE_READY:
		push_error("Timed out waiting for Discord SDK ready: %s" % Discord.get_last_error())
		get_tree().quit(1)
		return

	var token := Discord.get_access_token()
	if token.is_empty():
		push_error("Discord access token is empty after ready")
		get_tree().quit(1)
		return

	print("[e2e] Discord user=%s id=%d" % [Discord.get_username(), Discord.get_user_id()])

	print("[e2e] === backend auth ===")
	var auth := Discord.authenticate_with_server(_auth_url, token, _client_id)
	if auth == null or not auth.is_success():
		var err := "null result"
		if auth != null:
			err = auth.get_error_message()
		push_error("authenticate_with_server failed: %s" % err)
		get_tree().quit(1)
		return

	if auth.get_jwt().is_empty():
		push_error("auth result missing jwt")
		get_tree().quit(1)
		return

	print("[e2e] auth OK username=%s discord_id=%s" % [auth.get_username(), auth.get_discord_id()])
	print("[e2e] all steps passed")
