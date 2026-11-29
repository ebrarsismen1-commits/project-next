# Run the app on a real iPhone

For a personal test install. It isn't the TestFlight or App Store path, which needs F-1. What to test once it runs is in [DEVICE_CHECKLIST_T10.md](DEVICE_CHECKLIST_T10.md).

## 1. Mac setup (once)

- Xcode, Flutter, Docker, `uv`.
- Clone the repo: `git clone https://github.com/ebrarsismen1-commits/project-next.git` (private repo).
- **Xcode → Settings → Accounts → + → Apple ID.** A free Apple ID works for a 7-day install. The paid Developer Program is needed only for TestFlight and the App Store.

## 2. Signing with your own Apple account

1. Open `app/ios/Runner.xcworkspace` in Xcode.
2. Go to **Runner target → Signing & Capabilities**.
3. Set **Team** to your account.
4. Change the **Bundle Identifier** if Xcode says it's taken, e.g. `dev.projectnext.app.<yourname>`. Keep the HealthKit capability.
5. Don't commit the team or bundle ID change. The committed values belong to the governance Mac.

## 3. Backend reachable from the phone

```bash
make db-up migrate
cd services/api && uv run uvicorn --factory project_next_api.main:create_app --host <MAC_LAN_IP> --port 8001
```

- To find the Mac's LAN address, run `ipconfig getifaddr en0`.
- Bind to that address only, not `0.0.0.0`. DEV sign-in is on in this mode.
- The phone and the Mac must be on the same network.

## 4. Build and install

Create a config file outside the repo:

```json
{ "FLAVOR": "dev", "API_BASE_URL": "http://<MAC_LAN_IP>:8001/api/v1", "DEV_AUTH": true }
```

Then build and install:

```bash
cd app && flutter run --profile -d <iPhone id from `flutter devices`> --dart-define-from-file=<that file>
```

- `--profile` keeps DEV sign-in (release removes it) and lets the app open from the Home Screen.
- First launch:
  - **Settings → General → VPN & Device Management**: trust the developer.
  - Allow local network access when asked.
  - If asked, turn on **Developer Mode** (Settings → Privacy & Security).
- A free-account install stops opening after 7 days. Run step 4 again.
