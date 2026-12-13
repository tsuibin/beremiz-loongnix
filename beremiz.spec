Name:           beremiz
Version:        1.6.2
Release:        1.lns23
Summary:        Beremiz IEC 61131-3 PLC IDE and runtime (LoongArch64 build)
License:        GPLv2+ and LGPLv2+ and GPLv3+
URL:            https://github.com/beremiz/beremiz
Source0:        beremiz-payload-1.6.2.tar.gz
BuildArch:      loongarch64

Requires:       python3
Requires:       gtk3
Requires:       libsecret
Requires:       gstreamer1
Requires:       python3-twisted
Requires:       python3-pyOpenSSL
Requires:       python3-cryptography
Requires:       python3-lxml
Requires:       python3-service-identity

%description
Beremiz is a free, open-source IEC 61131-3 automation IDE (GPLv2+) with a
Python PLC runtime (LGPLv2+) and a C++ runtime (GPLv3+). This package is a
native LoongArch64 build for Loongnix Server 23.3 and includes:

  * Beremiz IDE (Beremiz.py) and CLI (Beremiz_cli.py)
  * Headless PLC runtime service (Beremiz_service.py)
  * MatIEC IEC 61131-3 to C compiler (iec2c / iec2iec)
  * wxPython 4.2.4 and wxWidgets 3.2.8 built from source for LoongArch64

The IDE requires an X display (use Xvfb on a headless server); the runtime
service can be pointed at by the IDE via ERPC:// URI.

%prep
%setup -q -c -n beremiz-payload

%build
# Prebuilt native LoongArch64 artifacts; no compilation at RPM build time.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}
cp -a . %{buildroot}/

%clean
rm -rf %{buildroot}

%files
/usr/bin/beremiz
/usr/bin/beremiz-cli
/usr/bin/beremiz-service
/usr/bin/iec2c
/usr/bin/iec2iec
/usr/lib64/libwx*
/usr/lib64/python3.11/site-packages/*
/usr/share/beremiz
/usr/share/matiec

%changelog
* Mon Dec 14 2026 Local build <local@host>
- Native LoongArch64 build of Beremiz 1.6.2 with wxPython 4.2.4, MatiEC 1.6.2
- Runtime deps from Loongnix Server 23.3 repos; git deps (erpc/nevow/sslpsk/wxGlade) vendored
