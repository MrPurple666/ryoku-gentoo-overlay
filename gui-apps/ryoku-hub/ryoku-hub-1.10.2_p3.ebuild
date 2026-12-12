EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryoku Hub backend: keybind legend and configuration service"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND=""
BDEPEND="dev-lang/go"

src_compile() {
	mkdir -p "${WORKDIR}/ryoku-build"
	ryoku_go_build ryoku/hub/backend "${WORKDIR}/ryoku-build/ryoku-hub" .
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryoku-build" ryoku_payload_install ryoku-hub gentoo
}

pkg_postinst() {
	ryoku_license_notice
}
