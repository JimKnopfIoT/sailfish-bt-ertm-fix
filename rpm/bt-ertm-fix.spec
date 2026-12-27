%define _buildhost reproducible-builder
Name:       bt-ertm-fix
Version:    1.0.1
Release:    1
Summary:    Work around car radios going silent after connecting (Bluetooth ERTM)
License:    GPL-3.0-or-later
URL:        https://github.com/JimKnopfIoT/sailfish-bt-ertm-fix
Vendor:     sailfish-bt-ertm-fix contributors
Packager:   sailfish-bt-ertm-fix contributors
BuildArch:  noarch
Source0:    %{name}-%{version}.tar.gz
Requires:   glib2
Requires:   systemd
Requires:   bluez5

%description
Kernel 6.12.38 sends an L2CAP packet that is not allowed on ERTM channels of
classic Bluetooth links. Some car radios stop answering after it: no music, no
call audio. This service sets bluetooth.disable_ertm=Y once the phone book
service is registered. Remove it when the kernel contains Linux commit
f39f905e55f5. Status: bt-ertm-fix status

%prep
%setup -q
%build
%install
install -D -m 755 bt-ertm-fix %{buildroot}/usr/sbin/bt-ertm-fix
install -D -m 644 systemd/bt-ertm-fix.service %{buildroot}/usr/lib/systemd/system/bt-ertm-fix.service
install -D -m 644 systemd/bt-ertm-reset.service %{buildroot}/usr/lib/systemd/system/bt-ertm-reset.service
install -D -m 644 systemd/50-bt-ertm-fix.conf %{buildroot}/usr/lib/systemd/system/bluetooth.service.d/50-bt-ertm-fix.conf

%post
systemctl daemon-reload || :
systemctl enable bt-ertm-fix.service || :
systemctl restart bt-ertm-fix.service || :

%preun
if [ "$1" -eq 0 ]; then
    systemctl disable --now bt-ertm-fix.service || :
    echo N > /sys/module/bluetooth/parameters/disable_ertm || :
fi

%postun
systemctl daemon-reload || :

%files
%license LICENSE
/usr/sbin/bt-ertm-fix
/usr/lib/systemd/system/bt-ertm-fix.service
/usr/lib/systemd/system/bt-ertm-reset.service
/usr/lib/systemd/system/bluetooth.service.d/50-bt-ertm-fix.conf

%changelog
* Sun Dec 27 2026 sailfish-bt-ertm-fix contributors 1.0.1-1
- First public release
