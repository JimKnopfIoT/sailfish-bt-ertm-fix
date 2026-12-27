# sailfish-bt-ertm-fix

Workaround for car radios that connect to the Jolla Phone and then go silent: the radio shows "connected", but there is no music and no call audio in the car.

> **Status: early.** The setting it applies made music and calls work with one affected radio, in one test session. Reports are welcome.

## Is this your problem?

It may help if all of this applies:

* Jolla Phone with Sailfish OS 5.2 and kernel 6.12.38 (`uname -r`)
* the radio connects and stays connected
* music plays on the phone only, and the first call has no audio at all

It does not help with other Bluetooth problems, and it does not fix crashes of PulseAudio or bluetoothd.

## What goes wrong

Many radios open the AVRCP browsing channel to read the list of media players. That channel uses L2CAP *Enhanced Retransmission Mode* (ERTM). Kernels with commit `ce60b9231b66` send *LE Flow Control Credit* packets (code 0x16) on such channels, although these are not valid on classic Bluetooth links. In the captures, the radio stopped answering about 3 ms later while the link stayed up.

Linux fixed this in [f39f905e55f5](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=f39f905e55f529b036321220af1ba4f4085564a5), contained in 6.12.80. The real solution is that commit in the phone's kernel.

## What the package does

It sets the kernel's own switch `/sys/module/bluetooth/parameters/disable_ertm` to `Y`, so the phone no longer offers ERTM.

Setting the switch by hand has a catch: if bluetoothd starts while it is `Y`, the phone book and file transfer services are not registered. So a small service waits until the phone book service is there and only then sets `Y`. Before each start of bluetoothd, also after a crash, it goes back to `N`.

The service reacts to D-Bus signals and does not poll. It replaces no system files. On 6.12.80 and later 6.12 kernels it does nothing.

## Install

1. Download the RPM from the releases page and install it. Untrusted software must be allowed in the settings.
2. Restart the phone and unlock it.
3. Connect to the car. If the phone book is still refused, remove the pairing on both sides and pair again.

Check as root with `bt-ertm-fix status`:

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
* If your kernel gets the fix without a new version number, the package cannot detect that. Remove it then.

## Remove

Uninstall the package `bt-ertm-fix`. The switch goes back to `N`.

## Build

`rpm/build-rpm.sh` needs only `rpmbuild`. The package ends up in `release-<version>/`.

## Licence

GPL-3.0-or-later. No warranty.

LLM assisted development
