EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryoku desktop on niri: provider, config tree, portal, and X11 bridge"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	=gui-apps/ryoku-desktop-${PV}
	gui-apps/xwayland-satellite
	gui-apps/wlsunset
	sys-apps/xdg-desktop-portal-gnome
	gui-wm/niri
"
BDEPEND="dev-lang/go"

src_compile() {
	mkdir -p "${WORKDIR}/ryoku-build"
	ryoku_go_build ryoku/wm/niri "${WORKDIR}/ryoku-build/ryoku-wm-niri" .
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryoku-build" ryoku_payload_install ryoku-desktop-niri gentoo
}

pkg_postinst() {
	ryoku_license_notice
	elog "Select the niri session from greetd. The Ryoku session target runs"
	elog "ryoku-bootstrap before the compositor reads its config."
}
