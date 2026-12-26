Melody-1 is a lightweight OLKB keyboard.

On the base layer, the key immediately to the right of Backspace sends F10 when
tapped. Holding it for 130 ms sends F19 and keeps it pressed until the key is
released. This uses ZMK's tap-preferred hold-tap behavior (`&mt F19 F10`).

Extended NKRO reporting is enabled so F13-F24, including F19, can be sent to the
host. Standard ZMK NKRO reporting excludes these keys. This setting is intended
for macOS and is not compatible with Android.

After updating from firmware without extended reporting, refresh the host's HID
descriptor: reconnect USB, or forget and re-pair the keyboard over Bluetooth
(clearing the matching bond on the keyboard as well). See
[ZMK's HID troubleshooting guide](https://zmk.dev/docs/troubleshooting/connection-issues).

## Switching between two MacBooks

Open [melody.html](melody.html) locally to explore all eight layers. Hover over
any key for its firmware binding. The guide shows the layout at this revision.

![Bluetooth keys and recovery steps](bluetooth.png)

1. Flash only the **melody-one** UF2 for nice_nano_v2. Avoid the separate
   settings_reset image, which wipes stored settings.
2. Hold the top-left key, tap 1, then release both. In System Settings →
   Bluetooth on Mac A, connect to Melody One. If macOS displays a code, type it
   on Melody One and press Enter. Repeat with 2 on Mac B. An existing pairing
   can be reused. The numbers refer to slots, not specific Mac identities.
3. Switch with top-left + 1 or 2. These select ZMK slots 0 and 1 and prefer
   Bluetooth even when plugged in. Slots 3–5 work the same way. Top-left + U
   prefers USB and top-left + B prefers Bluetooth without changing the slot.
   If a Mac is unavailable, USB can take over. Check in a blank note first.

### Automatic laptop keyboard control

Install Karabiner-Elements on each Mac and enable Modify events for Melody
One and the built-in keyboard. Run [Install-Melody.command](tools/karabiner/Install-Melody.command)
once on each Mac in the profile you use. It backs up karabiner.json alongside
the original, replaces Melody's permanent disable setting, and preserves other
device settings. To undo, restore that backup before making further edits.

With the new firmware, hold top-left and tap 1 or 2, then release both.
Wait a moment before typing. The keyboard sends F23 to unlock the outgoing Mac,
switches output, then sends F24 to suppress the receiving laptop's keyboard
and media keys. Both Macs can remain connected. The rule only accepts these
signals from Melody One (7504:24926). The trackpad remains available.
The X-layer selectors and B/U output controls use the same signals.

- After startup, pairing, wake or a missed switch, select the slot again
  once both Macs are awake and connected. There is no confirmation from the
  Macs. A sleeping Mac may miss its signal. USB fallback can receive it.
- Top-left + A unlocks the current laptop keyboard. Top-left + S locks it.
  Hold the **laptop's own Escape key for 1.5 seconds** to unlock locally.
  With Melody disconnected the rule stops blocking laptop input.
- Check both directions with a blank note on each Mac. Verify Melody and the
  other laptop's built-in keyboard work, then test the Escape override.

### Recovery

- Top-left + Q disconnects Mac A and top-left + W disconnects Mac B without
  forgetting the pairing. The active Mac may reconnect immediately.
- To replace just one pairing, first select its number. On that Mac, forget
  Melody One. Hold the top-left key, then hold Backspace for two seconds,
  release Backspace and release the top-left key. Connect again on that Mac.
  A short tap does nothing. Only the active slot is cleared.
- The X numpad layer still has its original five profile selectors. Its former
  clear-all shortcut is disabled to protect the other Mac.

See [ZMK Bluetooth](https://zmk.dev/docs/keymaps/behaviors/bluetooth) and
[output selection](https://zmk.dev/docs/keymaps/behaviors/outputs).
