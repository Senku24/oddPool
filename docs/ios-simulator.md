# iOS Simulator setup for OddPool

**Date:** 2026-12-21
**Status:** set up and checked on the owner's Mac

## 1 / Current state (checked 2026-12-21)

| Item | Value |
| ---- | ----- |
| Xcode | 27.2 (27B52) at `/Applications/Xcode.app` |
| Active developer directory | `/Applications/Xcode.app/Contents/Developer` |
| Simulator runtime | iOS 27.2 |
| Simulators | iPhone 18 Pro, iPhone 18 Pro Max, iPhone 17, iPhone 17e, iPhone Air, iPhone SE (3rd generation) |
| Check | iPhone 18 Pro booted to the Home Screen, with the Dynamic Island, in Claude Desktop's iOS Simulator panel |
| Free disk | about 31 GB. Each runtime takes several GB, so keep at least 20 GB free |

Which simulator to use for what:
- **iPhone SE (3rd generation):** the 375 pt small-phone layouts. It has no Dynamic Island, so the Live Activity shows on the Lock Screen only.
- **iPhone 17 / iPhone 18 Pro:** the standard size and the Dynamic Island.
- **iPhone 18 Pro Max:** the large-phone layouts.

---

## 2 / Set it up from scratch (new Mac, or after a reset)

Do the steps in order. Each step ends with a check.

### Step 1: Install Xcode

1. Install **Xcode** from the Mac App Store. It is large, so allow time.
2. Open Xcode once. Accept the licence, and let it install its extra components when it asks.
3. Check in Terminal:
   ```bash
   xcodebuild -version
   ```
   It should print `Xcode 27.x` or later.

### Step 2: Point the command-line tools at Xcode

If you have ever installed the standalone Command Line Tools, Terminal may use those instead of Xcode.

```bash
xcode-select -p
```

- If it prints `/Applications/Xcode.app/Contents/Developer`, skip to step 3.
- If not, run the two commands below. They ask for your Mac password; type it yourself.

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

```bash
sudo xcodebuild -runFirstLaunch
```

### Step 3: Download the iOS simulator runtime

Either way works.

- **In Xcode:** **Xcode › Settings… › Components** (called **Platforms** in older Xcode). Under Platform Support, find **iOS** and click **Get**. Wait for the download to finish.
- **In Terminal:**
  ```bash
  xcodebuild -downloadPlatform iOS
  ```

Check:

```bash
xcrun simctl list runtimes
```

It should list a line like `iOS 27.2 (…) - com.apple.CoreSimulator.SimRuntime.iOS-27-2`.

If it lists nothing, the download did not finish. Open the Components pane again and check for an error or a lack of disk space.

### Step 4: Create the simulators OddPool needs

Xcode creates a few iPhones automatically. Add the SE for the 375 pt layouts:

```bash
xcrun simctl create "iPhone SE (3rd generation)" com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation com.apple.CoreSimulator.SimRuntime.iOS-27-2
```

If your runtime version differs, change the last part to match `xcrun simctl list runtimes`.

Check:

```bash
xcrun simctl list devices available
```

### Step 5: Connect it to Claude Desktop

1. In Claude Desktop, open the **iOS Simulator** panel in a Code session.
2. If the panel says setup is needed, follow its prompts. It uses the same runtime as step 3.
3. When asked, allow the session to use the simulator.
4. Ask Claude to "attach the simulator". It boots one and shows its screen in the panel.

Check: the panel shows an iPhone Home Screen.

### Step 6 (optional): an iOS 17 runtime

OddPool's deployment target is iOS 17 (plan.md P2-03). To check the oldest supported version as well:

1. Open **Xcode › Settings… › Components**.
2. Click **+**, then choose an iOS 17.x simulator runtime.
3. Create one iPhone on it with step 4, using the matching `SimRuntime.iOS-17-x` name.

This is not needed until Phase 9 (QA).

---

## 3 / Everyday commands

| What | Command |
| ---- | ------- |
| List simulators | `xcrun simctl list devices available` |
| Boot one | `xcrun simctl boot "iPhone 18 Pro"` |
| Open the Simulator app | `open -a Simulator` |
| Shut all down | `xcrun simctl shutdown all` |
| Reset one to factory state | `xcrun simctl erase "iPhone 18 Pro"` (deletes that simulator's apps and data) |
| Dark mode | `xcrun simctl ui "iPhone 18 Pro" appearance dark` |
| Large text | `xcrun simctl ui "iPhone 18 Pro" content_size accessibility-extra-large` |

From Phase 2 on, the project builds and tests with (plan.md P2-08, P2-09):

```bash
xcodebuild test -scheme OddPool -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

`scripts/test-app.sh` wraps this. Phase 2 checked it on 2026-12-21: 5 tests pass on iPhone 18 Pro.

**For agents:** MobileBuildMCP resolves a relative `projectPath` against the main checkout, not a worktree. In a worktree, set an absolute `projectPath` and do not persist the defaults (persisting writes `.mobilebuildmcp/` into the main checkout).

---

## 4 / Troubleshooting

| Problem | Fix |
| ------- | --- |
| "No iOS simulator is installed" | Step 3: no runtime is installed. |
| `xcrun: error: unable to find utility "simctl"` | Step 2: Terminal is using the Command Line Tools, not Xcode. |
| Download stalls or fails | Free disk space (20 GB or more), then retry in the Components pane. |
| A simulator won't boot | `xcrun simctl shutdown all`, then boot again. If it still fails, `xcrun simctl erase <name>`. |
| Panel shows a black screen | The simulator is still starting. Wait a minute, then ask for a new screenshot. |

---

## 5 / What the Simulator cannot prove

Per agents.md §7, never claim device validation from the Simulator. These need a physical iPhone (P7-07, Phase 9):

- Haptics, real touch timing and screen brightness or contrast outdoors.
- Live Activity behaviour on the Lock Screen of a locked device, on Apple Watch, in CarPlay and on the Mac.
- Widget refresh timing and App Group access with real signing.
- Performance on older hardware.
