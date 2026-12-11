EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryoku control CLI and the ryoku-host operating-system seam"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-admin/sudo
	app-misc/jq
	net-misc/curl
	sys-apps/portage
	sys-apps/systemd
	sys-apps/util-linux
"
BDEPEND="dev-lang/go"

src_compile() {
	mkdir -p "${WORKDIR}/ryoku-build"
	ryoku_go_build ryoku/cli "${WORKDIR}/ryoku-build/ryoku" .
	ryoku_go_build ryoku/cli "${WORKDIR}/ryoku-build/ryoku-host" ./cmd/ryoku-host
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryoku-build" ryoku_payload_install ryoku gentoo
}

pkg_postinst() {
	ryoku_license_notice
}
