EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryoku shell IPC daemon and the bundled live-wallpaper renderer"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-crypt/libsecret
	app-misc/brightnessctl
	app-misc/ddcutil
	app-misc/jq
	dev-lang/python
	dev-libs/wayland
	dev-python/pygobject
	dev-python/uv
	dev-qt/qtmultimedia:6[qml]
	dev-qt/qt5compat:6[qml]
	gui-apps/quickshell
	gui-apps/wl-clipboard
	gui-apps/wtype
	media-gfx/qrencode
	media-libs/libcanberra
	media-plugins/calf
	media-libs/lsp-plugins
	media-sound/easyeffects
	media-video/ffmpeg
	net-misc/curl
	net-misc/networkmanager
	net-misc/socat
	net-wireless/bluez
	sys-apps/bubblewrap
	sys-auth/rtkit
	sys-fs/inotify-tools
	sys-power/power-profiles-daemon
	sys-power/upower
	x11-libs/libnotify
	gnome-extra/zenity
"
BDEPEND="
	dev-lang/go
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	media-video/ffmpeg
"

src_compile() {
	mkdir -p "${WORKDIR}/ryoku-build"
	ryoku_go_build ryoku/shell/ipc "${WORKDIR}/ryoku-build/ryoku-shell" .
	"${S}/ryoku/shell/livewall/build.sh" "${WORKDIR}/ryoku-build/ryoku-livewall"
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryoku-build" ryoku_payload_install ryoku-shell gentoo
}

pkg_postinst() {
	ryoku_license_notice
}
