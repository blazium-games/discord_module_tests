extends AutoworkTest

func _discord() -> Object:
	if not ClassDB.class_exists("Discord"):
		return null
	return Engine.get_singleton("Discord")

func test_discord_auth_rejects_empty_token() -> void:
	var discord := _discord()
	if discord == null:
		pending("Discord module not compiled into this engine binary")
		return
	var result = discord.call("authenticate_with_server", "http://127.0.0.1:8080/v1/auth/discord", "", 1)
	if result == null:
		assert_true(false, "authenticate_with_server returned null")
		return
	assert_false(result.call("is_success"))
	assert_false(String(result.call("get_error_message")).is_empty())

func test_discord_auth_live_round_trip() -> void:
	if OS.get_environment("DISCORD_LIVE_TESTS") != "1":
		pending("Set DISCORD_LIVE_TESTS=1 and run discord-auth-golang for live auth round-trip")
		return

	var discord := _discord()
	if discord == null:
		pending("Discord module not compiled into this engine binary")
		return
	if not discord.call("is_available"):
		pending("Discord runtime unavailable")
		return

	var auth_url := OS.get_environment("DISCORD_AUTH_URL")
	var client_id := int(OS.get_environment("DISCORD_CLIENT_ID"))
	if auth_url.is_empty() or client_id <= 0:
		pending("Set DISCORD_AUTH_URL and DISCORD_CLIENT_ID for live auth test")
		return

	if discord.call("initialize", client_id) != OK:
		pending("Discord.initialize failed — OAuth may require interactive Discord client")
		return

	var elapsed := 0.0
	while elapsed < 120.0:
		discord.call("run_callbacks")
		if discord.call("get_connection_state") == discord.STATE_READY:
			break
		await wait_process_frames(1)
		elapsed += 0.016

	if discord.call("get_connection_state") != discord.STATE_READY:
		pending("Discord SDK did not reach ready state for live auth test")
		return

	var token: String = discord.call("get_access_token")
	var result = discord.call("authenticate_with_server", auth_url, token, client_id)
	if result == null:
		assert_true(false, "authenticate_with_server returned null")
		return
	assert_true(result.call("is_success"))
	assert_false(String(result.call("get_jwt")).is_empty())
