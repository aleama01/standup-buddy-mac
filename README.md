# StandUp Buddy

A small macOS menu-bar app that reminds you to alternate sitting and standing at a standing desk, and walks you through a short, gentle stretch before you stand up.

- **Menu bar:** shows the current position and the minutes left (🪑 `24m` or 🧍 `8m`).
- **Buddy:** when it's time to switch, a small character pops up in the bottom-right corner. Choose *Let's go*, *Snooze 5 min* or *Skip*. It disappears again when you're done, or by itself after 2 minutes without a click (it comes back 5 minutes later).
- **Choose your buddy:** under *Settings… → Buddy*, pick Pixel Pip, Pixel Robot, Pixel Cat, Pixel Frog, Pixel Panda, Pixel Astronaut or the Classic stick figure. With Pip selected, you can customise skin tone, hair style and colour, shirt, trousers, shoes and glasses, or press *Randomise*.
- **Appearance:** under *Settings… → Appearance*, choose how the buddy panel looks: *Liquid Glass* (default), *Clear Glass* or the older *Frosted* look, with an optional glass tint and a live preview. Liquid Glass needs macOS 26; on macOS 15 the panel uses *Frosted*.
- **Guided stretches:** before you stand, it shows step cards with a countdown ring, rotating through the stretch list.
- **Smart pausing:**
  - The timer pauses when you're idle (5 min by default), when the screen locks, and when the Mac sleeps. If you were away for 5 min or more, it starts a fresh sitting block.
  - While the camera or microphone is in use (a call), reminders wait until the call ends.
- **Stats:** today's sitting and standing time and stretches are shown in the menu. A 7-day chart is under *Settings… → Activity*.

Default rhythm: 30 min sitting, 15 min standing. You can change it in Settings.

## Build & run

Requires macOS 15+ and Xcode. The app runs on both Apple Silicon and Intel Macs.

```sh
./scripts/build-app.sh
open StandUpBuddy.app
```

The script also makes `StandUpBuddy-mac.zip` for sharing and prints its SHA-256 fingerprint.

To keep it around, drag `StandUpBuddy.app` into `/Applications`. To start it automatically, add it under System Settings → General → Login Items.

## Installing (for colleagues)

1. Download `StandUpBuddy-mac.zip` (from the latest GitHub release or wherever it was shared) and double-click it to unzip.
2. Drag **StandUp Buddy** into **Applications** and open it.
3. macOS says it can't verify the app, because it isn't signed with a paid Apple certificate. Click **Done**, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. You only do this once.
4. A chair icon with the minutes left appears in the menu bar. To start it at login: **System Settings → General → Login Items → +**.

The Windows version is a separate project.

### Test mode

`STANDUP_FAST=1` turns every minute into a second, so a full cycle takes under a minute:

```sh
STANDUP_FAST=1 ./StandUpBuddy.app/Contents/MacOS/StandUpBuddy
```

## Editing the stretches

Choose **Edit Stretch List…** from the menu. This opens
`~/Library/Application Support/StandUpBuddy/stretches.json`. Each entry looks like this:

```json
{
  "id": "figure4",
  "name": "Standing figure-4",
  "emoji": "🪑",
  "instructions": "Hold the desk. Cross one ankle over the opposite knee and sit back slightly…",
  "seconds": 30,
  "bothSides": true
}
```

An optional `"animation"` field picks which demo the buddy acts out. It defaults to the `id`. The built-in demos are `hamstring`, `figure4`, `nerve-glide`, `back-extension`, `hip-flexor`, `calf-raises`, `quad-stretch`, `chest-opener`, `side-bend`, `calf-stretch`, `knee-hug`, `neck-release` and `reach`. Any other name shows `reach`.

Changes apply at the next stretch break. To restore the defaults, delete the file. When an update adds new built-in stretches, they are appended to your list once; ones you delete stay deleted.

> The starter stretches are gentle, common choices for sciatica, but they aren't medical advice. Ask your physio which ones suit you, and stop if pain shoots down your leg.
