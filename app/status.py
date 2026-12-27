# SPDX-License-Identifier: GPL-3.0-or-later
"""Read-only status for the app, taken from `bt-ertm-fix status`. Needs no root."""
import subprocess


def status():
    out = subprocess.run(["/usr/sbin/bt-ertm-fix", "status"], stdout=subprocess.PIPE,
                         stderr=subprocess.DEVNULL, timeout=15).stdout.decode()
    v = dict((k.strip(), w.strip()) for k, _, w in (line.partition(":") for line in out.splitlines()))
    kernel = v.get("Kernel", "?")
    return {
        "kernel": kernel.split(" ")[0],
        "fixed": "bug fixed" in kernel,
        "on": v.get("Workaround (disable_ertm)") == "Y",
        "phonebook": v.get("Phone book service") == "registered",
        "watcher": v.get("Watcher") == "active",
    }
