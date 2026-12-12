EAPI=8

inherit ryoku-gentoo

# Ryostore is a separate upstream repository, but it is part of the desktop
# payload. Fetch the pinned archive through Portage and carry the Go vendor
# tree in the ebuild so the sandboxed build never needs the network.
RYOSTORE_REVISION="668f654e7b9522bb403a72e598911e964018d688"
RYOSTORE_SRC="ryostore-app-${RYOSTORE_REVISION}.tar.gz"
SRC_URI+=" https://github.com/Ryoku-dev/ryostore-app/archive/${RYOSTORE_REVISION}.tar.gz -> ${RYOSTORE_SRC}"

DESCRIPTION="Ryoku desktop: base configuration, helpers, and runtime"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+ AGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	=app-admin/ryoku-cli-${PV}
	=gui-apps/ryoku-blobs-${PV}
	=gui-apps/ryoku-hub-${PV}
	=gui-apps/ryoku-palette-bridge-${PV}
	=gui-apps/ryoku-shell-${PV}
	gui-apps/ryogami
	gui-apps/ryoku-dictation
	app-admin/sudo
	app-eselect/eselect-repository
	app-portage/gentoolkit
	app-arch/unzip
	app-misc/jq
	app-shells/bash
	app-shells/fish
	app-shells/starship
	app-shells/zsh
	dev-libs/glib
	dev-qt/qtbase:6
	dev-qt/qtdeclarative:6
	dev-qt/qtimageformats:6
	dev-qt/qtmultimedia:6[qml]
	dev-qt/qtquick3d:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	dev-qt/qt5compat:6[qml]
	gui-apps/quickshell
	sys-apps/xdg-desktop-portal-gtk
	media-gfx/imagemagick
	media-libs/libcanberra
	media-libs/mesa
	media-sound/playerctl
	media-libs/alsa-lib
	media-sound/alsa-utils
	media-plugins/alsa-plugins
	app-crypt/libsecret
	app-misc/brightnessctl
	app-misc/ddcutil
	app-text/tesseract
	media-gfx/zbar
	media-video/gpu-screen-recorder
	dev-python/uv
	gui-apps/wtype
	kde-frameworks/syntax-highlighting
	media-libs/vulkan-loader
	media-video/ffmpeg
	net-firewall/nftables
	net-wireless/bluez
	sys-auth/pam_u2f
	sys-auth/rtkit
	sys-power/power-profiles-daemon
	sys-apps/bubblewrap
	x11-base/xwayland
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libxkbcommon
	x11-themes/adw-gtk3
	sys-kernel/linux-firmware
	media-video/pipewire
	media-video/wireplumber
	net-misc/networkmanager
	net-misc/socat
	sys-apps/dbus
	sys-apps/flatpak
	sys-apps/systemd
	sys-apps/lm-sensors
	sys-apps/xdg-desktop-portal
	sys-auth/polkit
	sys-fs/inotify-tools
	sys-power/upower
	virtual/ryoku-desktop-compositor
	x11-libs/gtk+:3
	x11-libs/libnotify
	gnome-extra/zenity
	x11-terms/kitty
	x11-misc/xdg-user-dirs
	x11-misc/xdg-utils
	x11-themes/adw-gtk3
	x11-themes/adwaita-icon-theme
	x11-themes/gnome-themes-standard
	x11-themes/papirus-icon-theme
	media-fonts/noto
	media-fonts/noto-emoji
	media-fonts/noto-cjk
	media-fonts/inter
	media-fonts/material-symbols
	media-fonts/jetbrains-mono
	media-fonts/nerdfonts[jetbrainsmono]
	media-fonts/symbols-nerd-font
	x11-themes/bibata-xcursors
	x11-themes/ryoku-cursor-material
	media-libs/lsp-plugins
	media-sound/cava
	media-video/mpv
	net-misc/yt-dlp
	sci-libs/libqalculate
	app-misc/fastfetch
	app-misc/yazi
	app-editors/neovim
	app-shells/fzf
	app-shells/zoxide
	dev-vcs/git
	sys-process/btop
	sys-apps/bat
	sys-apps/eza
	sys-apps/fd
	sys-apps/ripgrep
	gui-apps/grim
	gui-apps/slurp
	gui-apps/wl-clipboard
	gui-apps/wl-clip-persist
	gui-apps/wtype
	net-wireless/iw
	media-sound/pavucontrol
	net-libs/webkit-gtk:4.1
"
BDEPEND="
	dev-lang/go
	dev-lang/python
	dev-build/cmake
	dev-build/ninja
	dev-libs/libffi
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-qt/qtbase:6
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	dev-qt/qt5compat:6
	dev-util/vulkan-headers
	dev-util/wayland-scanner
	media-libs/mesa
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libxcb
	x11-libs/libxkbcommon
"

src_compile() {
	local out="${WORKDIR}/prebuilt" build="${WORKDIR}/desktop-build" source_sha
	mkdir -p "${out}" "${build}"
	source_sha="$(sha256sum "${DISTDIR}/${RYOSTORE_SRC}" | cut -d' ' -f1)"
	ryoku_go_build ryoku/apps/ryostore/backend "${out}/ryostore" .
	RYOKU_SRC="${S}" RYOKU_BUILD_DIR="${build}" RYOKU_PKGVER="${PV}" \
	RYOSTORE_SOURCE_ARCHIVE="${DISTDIR}/${RYOSTORE_SRC}" \
	RYOSTORE_SOURCE_ARCHIVE_SHA256="${source_sha}" \
	RYOSTORE_VENDOR_ARCHIVE="${FILESDIR}/ryostore-vendor-${RYOSTORE_REVISION}.tar.gz" \
		"${S}/release/packages/ryoku-desktop/payload.sh" build
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/desktop-build" \
		ryoku_payload_install ryoku-desktop gentoo
	install -Dm755 "${WORKDIR}/prebuilt/ryostore" "${D}/usr/bin/ryostore"

	# The shared payload normally installs these, but the Gentoo libdir is
	# lib64 and the Hyperion payload also needs Lithic and FrameBars. Install
	# the compiled modules explicitly so the rootfs validator and Qt imports
	# never depend on the payload build directory being left behind.
	local qml_root qml_build source_dir
	qml_root="$(ryoku_qml_dir)" || die "cannot resolve the Qt QML directory"
	qml_build="${WORKDIR}/desktop-build/qml"
	for module in Ryoku/Ui Lithic; do
		[[ -d "${qml_build}/${module}" ]] ||
			die "missing compiled QML module ${module}"
		install -d "${D}${qml_root}/${module}"
		cp -a "${qml_build}/${module}/." "${D}${qml_root}/${module}/"
		chmod -R u=rwX,go=rX "${D}${qml_root}/${module}"
	done
	for module in Ryoku/PluginKit Ryoku/FrameBars; do
		case "${module}" in
		Ryoku/PluginKit) source_dir="${S}/ryoku/shell/quickshell/plugins/kit" ;;
		Ryoku/FrameBars) source_dir="${S}/ryoku/shell/framebars" ;;
		esac
		install -d "${D}${qml_root}/${module}"
		cp -a "${source_dir}/." "${D}${qml_root}/${module}/"
		rm -f "${D}${qml_root}/${module}/install.sh"
		find "${D}${qml_root}/${module}" -maxdepth 1 -name '*.test.mjs' -delete
		chmod -R u=rwX,go=rX "${D}${qml_root}/${module}"
	done

	exeinto /usr/bin
	newexe "${FILESDIR}/ryoku-gentoo-store-defaults" ryoku-gentoo-store-defaults
	insinto /usr/lib/systemd/user
	newins "${FILESDIR}/ryoku-gentoo-store-defaults.service" ryoku-gentoo-store-defaults.service
	install -d "${D}/usr/lib/systemd/user/default.target.wants"
	ln -sfn ../ryoku-gentoo-store-defaults.service \
		"${D}/usr/lib/systemd/user/default.target.wants/ryoku-gentoo-store-defaults.service"
	local unit
	for unit in pipewire.socket pipewire-pulse.socket wireplumber.service; do
		[[ -e "${D}/usr/lib/systemd/user/${unit}" ]] || continue
		ln -sfn "../${unit}" "${D}/usr/lib/systemd/user/default.target.wants/${unit}"
	done
}

pkg_postinst() {
	ryoku_license_notice
	elog "Ryoku's base configuration is under /usr/share/ryoku/config."
	elog "Each user runs 'ryoku materialize' at first login to lay it into ~/.config."
}
