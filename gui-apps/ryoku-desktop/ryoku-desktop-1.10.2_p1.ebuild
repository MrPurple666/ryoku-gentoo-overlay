EAPI=8

inherit ryoku-gentoo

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
	dev-build/cmake
	dev-build/ninja
"

src_compile() {
	local out="${WORKDIR}/prebuilt"
	mkdir -p "${out}" "${WORKDIR}/desktop-build"
	ryoku_go_build ryoku/apps/ryostore/backend "${out}/ryostore" .
	ryoku_go_build ryoku/apps/ryovm/fetch "${out}/ryovm-fetch" .
	ryoku_go_build ryoku/apps/ryovm/mon "${out}/ryovm-mon" .
	ryoku_go_build ryoku/apps/ryovm/remote "${out}/ryossh" .
}

src_install() {
	RYOKU_PREBUILT_DIR="${WORKDIR}/prebuilt" \
	RYOKU_BUILD_DIR="${WORKDIR}/desktop-build" \
		ryoku_payload_install ryoku-desktop gentoo
	install -d "${D}/usr/lib/systemd/user/default.target.wants"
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
