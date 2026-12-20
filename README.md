# discord_module_tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="Discord Social SDK module tests for Blazium Engine"></p>

**Discord Social SDK:** Discord's Social SDK in the engine: sign-in, rich presence, friends, invites and lobbies.

Main classes: `Discord`, `DiscordAuthResult`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-discord-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The Discord Social SDK tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **6 tests, 5 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-discord-walkthrough.mp4) (27 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

Read more: [Discord Social SDK on the Blazium blog](https://blazium.app/news/discord-social-sdk-module).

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
