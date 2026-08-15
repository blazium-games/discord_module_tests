extends AutoworkTest

func _discord() -> Object:
	if not ClassDB.class_exists("Discord"):
		return null
	return Engine.get_singleton("Discord")

func test_discord_class_registered() -> void:
	if not ClassDB.class_exists("Discord"):
		pending("Discord module not compiled into this engine binary (module_discord_module_enabled=yes)")
		return
	assert_true(ClassDB.class_exists("DiscordAuthResult"))

func test_discord_availability() -> void:
	var discord := _discord()
	if discord == null:
		pending("Discord module not compiled into this engine binary")
		return
	if not discord.call("is_available"):
		pending("Discord Partner SDK runtime not available — copy discord_partner_sdk.dll next to the Blazium binary")
		return
	assert_true(discord.call("is_available"))

func test_discord_version_dict() -> void:
	var discord := _discord()
	if discord == null:
		pending("Discord module not compiled into this engine binary")
		return
	var version: Dictionary = discord.call("get_version")
	assert_true(version.has("runtime_library"))
	assert_true(version.has("runtime_present"))

func test_discord_initialize_without_live_e2e() -> void:
	var discord := _discord()
	if discord == null:
		pending("Discord module not compiled into this engine binary")
		return
	if not discord.call("is_available"):
		pending("Discord runtime unavailable")
		return
	if OS.get_environment("DISCORD_LIVE_TESTS") != "1":
		pending("Set DISCORD_LIVE_TESTS=1 to run live Discord initialization (main.gd e2e covers full flow)")
		return
	var client_id := 0
	if not OS.get_environment("DISCORD_CLIENT_ID").is_empty():
		client_id = int(OS.get_environment("DISCORD_CLIENT_ID"))
	assert_gt(client_id, 0)
	assert_eq(discord.call("initialize", client_id), OK)
