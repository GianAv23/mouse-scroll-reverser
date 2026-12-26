# Mouse Scroll Reverser

A small macOS menu bar app that reverses scrolling for a wheel mouse and leaves the trackpad unchanged.

## Requirements

- macOS 12 or later
- Apple's Command Line Tools (`xcode-select --install`)

It has only been run on an Apple Silicon Mac. `build.sh` builds for the Mac it runs on.

## Install

1. Build the app:

   ```sh
   ./build.sh
   ```

2. Move `build/Mouse Scroll Reverser.app` to `/Applications` and open it.
3. Allow it in System Settings > Privacy & Security > Accessibility.
4. For a natural trackpad and a traditional mouse wheel, turn on Natural scrolling in System Settings > Trackpad.

To start it at login, add it in System Settings > General > Login Items & Extensions.

To stop it, click the mouse icon in the menu bar and choose Quit.

## How it works

The app listens for scroll events with a `CGEventTap`. Trackpads send continuous scroll events and notched wheels do not, so it reverses only the non-continuous ones, both vertically and horizontally.

## Limits

- A Magic Mouse sends continuous events, so it is not reversed. The same can apply to a wheel mouse whose driver adds smooth scrolling.
- The app is signed for local use only. After a rebuild, macOS may require you to remove it from the Accessibility list and add it again.
