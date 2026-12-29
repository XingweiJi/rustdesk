# the packages with the dependency lines of the change
B=https://github.com/rustdesk/rustdesk/releases/download/nightly; mkdir -p pkg; cd pkg
curl -fsSLo nightly.deb $B/rustdesk-1.5.5-x86_64.deb; curl -fsSLo nightly.pkg.tar.zst $B/rustdesk-1.5.5-0-x86_64.pkg.tar.zst
dpkg-deb -R nightly.deb d; sed -i '/^Depends:/{s/libgstreamer-plugins-base1.0-0/libpulse0, &/;s/gstreamer1.0-pipewire/&, pipewire/}' d/DEBIAN/control; grep ^Depends d/DEBIAN/control; dpkg-deb --root-owner-group -b d changed.deb | tail -1
mkdir a; sudo tar -C a --zstd -xf nightly.pkg.tar.zst; sudo sed -i 's/^depend = alsa-lib$/&\ndepend = libpulse/' a/.PKGINFO; grep ^depend a/.PKGINFO | tr '\n' ' '; echo; (cd a; sudo tar --zstd -cf ../changed.pkg.tar.zst .PKGINFO .INSTALL .MTREE usr 2>/dev/null || sudo tar --zstd -cf ../changed.pkg.tar.zst .PKGINFO .INSTALL usr); ls -l; cd ..
