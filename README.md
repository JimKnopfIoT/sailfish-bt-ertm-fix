# sailfish-bt-ertm-fix

<img src="app/icons/bt-ertm-fix-256.png" width="128" alt="BT Car Fix app icon">

Workaround for car radios that connect to the Jolla Phone and then go silent: the radio shows "connected", but there is no music and no call audio in the car.

> **Status:** confirmed by the owner of one affected car: music, calls and phone book work after installing it and restarting the phone. Reports about other radios are welcome.

## Is this your problem?

It may help if all of this applies:

* Jolla Phone with Sailfish OS 5.2 and kernel 6.12.38 (`uname -r`)
* the radio connects and stays connected
* music plays on the phone only, and the first call has no audio at all

It does not help with other Bluetooth problems, and it does not fix crashes of PulseAudio or bluetoothd.

## What goes wrong

Many radios open the AVRCP browsing channel to read the list of media players. That channel uses L2CAP *Enhanced Retransmission Mode* (ERTM). Kernels with commit `ce60b9231b66` send *LE Flow Control Credit* packets (code 0x16) on such channels, although these are not valid on classic Bluetooth links. In the captures, the radio stopped answering about 3 ms later while the link stayed up.

Linux fixed this in [f39f905e55f5](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=f39f905e55f529b036321220af1ba4f4085564a5), contained in 6.12.80. The real solution is that commit in the phone's kernel. This is requested in the [bug report on the Sailfish OS forum](https://forum.sailfishos.org/t/38503).

## Why some cars are not affected

The bug needs a radio that opens the browsing channel. A Mercedes E-Class tested with the same phone model, Sailfish OS version and kernel does not have the problem: in three captures its radio opened only the normal AVRCP control channel (PSM 23) for play, pause and track titles, never the browsing channel (PSM 27). Without that channel there is no ERTM, and the kernel sent no 0x16 packet. Such a car does not need this package.

## What the package does

It sets the kernel's own switch `/sys/module/bluetooth/parameters/disable_ertm` to `Y`, so the phone no longer offers ERTM.

Setting the switch by hand has a catch: if bluetoothd starts while it is `Y`, the phone book and file transfer services are not registered. So a small service waits until the phone book service is there and only then sets `Y`. Before each start of bluetoothd, also after a crash, it goes back to `N`.

The service reacts to D-Bus signals and does not poll. It replaces no system files. On 6.12.80 and later 6.12 kernels it does nothing.

## Install

1. Download the RPM from the releases page and install it. Untrusted software must be allowed in the settings.
2. Restart the phone and unlock it.
3. Connect to the car. If the phone book is still refused, remove the pairing on both sides and pair again.

The app *BT Car Fix* shows whether the workaround is active. You do not need to keep it open. The same in a terminal, with `bt-ertm-fix status`:

```
Kernel:                    6.12.38-4k
Workaround (disable_ertm): Y
Phone book service:        registered
Watcher:                   active
```

## Limits

* Browsing the phone's media library from the radio is not available. Play, pause and track titles still work.
* Sending and receiving files over Bluetooth is untested with the workaround and may fail with some devices.
* The workaround is active only while obexd, which provides the phone book service, is running.

## Remove

Press and hold the *BT Car Fix* icon and tap the cross, like with any other app. This also removes the background service and sets the switch back to `N`. Then switch Bluetooth off and on once.

Without the icon: `devel-su pkcon remove bt-ertm-fix`

## When Jolla fixes the bug

With kernel 6.12.80 or a later 6.12 kernel, the workaround turns itself off and the app says that it is no longer needed. It cannot recognise a fix that comes without a new version number, or a newer kernel series. After a system update, uninstall the app and try the car: if music and calls work, you do not need it any more.

## Build

`rpm/build-rpm.sh` needs only `rpmbuild`. The package ends up in `release-<version>/`.

## Licence

GPL-3.0-or-later. No warranty.

LLM assisted development
