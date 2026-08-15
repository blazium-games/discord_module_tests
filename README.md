# discord_module_tests

Autowork integration tests for the native Blazium [`discord_module`](https://github.com/blazium-games/blazium/tree/blazium-dev/modules/discord_module).

Live Discord Partner SDK scenarios are gated on environment variables so CI and local clones can run smoke tests without credentials or a Discord client.

## Requirements

- Blazium editor build with:
  - `module_discord_module_enabled=yes`
  - `module_autowork_enabled=yes`
- Discord Partner SDK runtime (`discord_partner_sdk.dll` / `.so`) beside the Blazium binary — see [`discord-social-sdk`](https://github.com/blazium-games/discord-social-sdk)

Build Blazium from the [`blazium-dev`](https://github.com/blazium-games/blazium/tree/blazium-dev) branch:

```powershell
cd path\to\blazium
python -m SCons module_discord_module_enabled=yes module_autowork_enabled=yes platform=windows target=editor tests=yes windows_subsystem=console -j8
```

## Setup

```powershell
git clone https://github.com/blazium-games/discord_module_tests.git
# sibling to blazium/
```

For interactive e2e (`main.tscn`), copy `.env.example` to `.env` and fill in:

- `DISCORD_AUTH_URL` — JWT auth endpoint (default: local `discord-auth-golang`)
- `DISCORD_CLIENT_ID` — Discord application client ID

## Running tests

From the project root:

```powershell
..\blazium\bin\blazium.windows.editor.tests.x86_64.exe --headless -s run_tests.gd
```

### Test tiers

| Tier | Env vars | Description |
|------|----------|-------------|
| Smoke | *(none)* | Class registration, availability, version — no Discord client |
| Live | `DISCORD_LIVE_TESTS=1` | Initialize Partner SDK; optional auth round-trip |

```powershell
$env:DISCORD_LIVE_TESTS = "1"
..\blazium\bin\blazium.windows.editor.tests.x86_64.exe --headless -s run_tests.gd
```

Live auth also needs a running auth backend (e.g. local `discord-auth-golang`) and `.env` values above. Missing module/SDK credentials report as Autowork `pending`, not hard failures.

Exit code equals the Autowork failure count (`0` = success).

## Project layout

```
discord_module_tests/
├── .autoworkconfig.json   # Autowork discovery (tests/test_*.gd)
├── .env.example           # Template for live e2e
├── run_tests.gd           # Headless entry point
├── main.gd / main.tscn    # Interactive e2e harness
├── project.godot
└── tests/
    ├── test_discord_smoke.gd
    └── test_discord_auth.gd
```

## License

MIT — see [LICENSE](LICENSE).
