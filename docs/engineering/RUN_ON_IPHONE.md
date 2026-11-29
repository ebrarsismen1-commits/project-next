# Run the app on a real iPhone

For a personal test install. It isn't the TestFlight or App Store path, which needs F-1. What to test once it runs is in [DEVICE_CHECKLIST_T10.md](DEVICE_CHECKLIST_T10.md).

## 1. Mac setup (once)

- Xcode, Flutter, Docker, `uv`.
- Clone the repo: `git clone https://github.com/ebrarsismen1-commits/project-next.git` (private repo).
- **Xcode → Settings → Accounts → + → Apple ID.** A free Apple ID works for a 7-day install. The paid Developer Program is needed only for TestFlight and the App Store.

## 2. Signing

**If you are a member of the project's team** (invited in App Store Connect with access to Certificates, Identifiers & Profiles):

1. Accept the email invite with your own Apple ID.
2. In Xcode → Settings → Accounts, sign in with that Apple ID. The team "ebrar nur sismen (BD7CG2C5RV)" appears.
3. Open `app/ios/Runner.xcworkspace`. Team BD7CG2C5RV and bundle ID `dev.projectnext.app` are already set, so change nothing.
4. Connect the iPhone by cable the first time. Xcode registers the device to the team and makes the profile.
5. The install doesn't expire after 7 days.

**With any other Apple account** (free or another team):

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
