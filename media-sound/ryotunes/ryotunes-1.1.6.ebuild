EAPI=8

DESCRIPTION="Native music client and background playback daemon for Ryoku"
HOMEPAGE="https://github.com/ryoku-dev/ryotunes"
SRC_URI="https://github.com/ryoku-dev/ryotunes/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/ryotunes-${PV}"
RESTRICT="network-sandbox"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/libayatana-appindicator
	dev-libs/openssl
	gui-apps/quickshell
	media-video/mpv
	net-libs/webkit-gtk:4.1
	net-misc/yt-dlp
	gnome-base/librsvg
	sys-auth/polkit
	x11-misc/xdg-utils
"
BDEPEND="
	net-libs/nodejs
	dev-lang/rust
	dev-util/desktop-file-utils
"

src_compile() {
	cd "${S}/ui" || die
	npm install --global --prefix "${WORKDIR}/npm-prefix" pnpm || die "pnpm install"
	export PATH="${WORKDIR}/npm-prefix/bin:${PATH}"
	pnpm install --frozen-lockfile || die "ui dependencies"
	pnpm run build || die "ui build"
	cd "${S}" || die
	cargo build --release --locked \
		--package ryotunes --package sync-server \
		--package ryotunesd --package ryotunes-cli || die "rust build"
}

src_install() {
	dobin target/release/ryotunes target/release/ryotunes-sync \
		target/release/ryotunesd target/release/ryotunes-cli
	dobin packaging/linux/ryotunes-qml scripts/diagnostics.sh

	insinto /usr/share/ryotunes/client
	doins -r client/.
	insinto /usr/share/ryotunes/skins
	doins -r skins/.
	insinto /usr/share/ryotunes/matugen
	doins matugen/ryotunes.json

	insinto /usr/lib/systemd/user
	doins packaging/linux/ryotunesd.socket packaging/linux/ryotunesd.service
	insinto /usr/share/applications
	doins packaging/linux/ryotunes.desktop
	insinto /usr/share/metainfo
	doins packaging/linux/dev.ryoku.ryotunes.metainfo.xml

	doicon src-tauri/icons/32x32.png
	doicon src-tauri/icons/64x64.png
	doicon src-tauri/icons/128x128.png
	doicon src-tauri/icons/128x128@2x.png
	doicon src-tauri/icons/icon.png
	dodoc LICENSE README.md UPSTREAM.md
}
