# MiddleFree

MiddleFree is a lightweight macOS menu bar app that emulates a middle mouse click on MacBooks/trackpads by translating a configurable modifier + left click (e.g. `⌘` + click) into a middle click.

## Build & Run

1. Generate the Xcode project:

   ```bash
   xcodegen generate
   ```

2. Open the project:

   ```bash
   open MiddleFree.xcodeproj
   ```

3. Run the `MiddleFree` target.

## Permissions

MiddleFree uses a global event tap to detect clicks and posts synthetic mouse events.

- Grant **Accessibility** permission when prompted.
- If the app can’t intercept clicks, use the menu item: **MiddleFree → Grant Accessibility Permission…**

## Configuration

Use the menu bar icon:
- **Trigger** → choose `Fn`, `⌘`, `⌥`, `⌃`, or `⇧` + click.
- **Launch at Login** → run MiddleFree persistently.

Notes:
- `Fn` detection depends on hardware/OS and may not work on all setups; `⌘`/`⌥`/`⌃` are the most reliable.
- For **Launch at Login** to work reliably, keep `MiddleFree.app` in `/Applications`.
