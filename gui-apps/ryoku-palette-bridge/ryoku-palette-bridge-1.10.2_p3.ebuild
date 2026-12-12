EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryoku wallpaper palette bridge for Spotify, Vesktop, and Zen"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-admin/ryoku-cli
	app-misc/jq
	net-misc/curl
	x11-misc/matugen
"
BDEPEND="dev-lang/go"

src_compile() {
	mkdir -p "${WORKDIR}/ryoku-build"
	ryoku_go_build ryoku/palette-bridge "${WORKDIR}/ryoku-build/ryoku-palette-bridge" .
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryoku-build" ryoku_payload_install ryoku-palette-bridge gentoo
}
