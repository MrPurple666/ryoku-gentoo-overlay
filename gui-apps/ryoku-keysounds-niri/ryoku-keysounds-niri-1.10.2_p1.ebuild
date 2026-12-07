EAPI=8

inherit ryoku-gentoo

DESCRIPTION="niri key-press sounds: an evdev and libcanberra engine"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	media-libs/libcanberra
	=gui-apps/ryoku-keysounds-profiles-${PV}
"
BDEPEND="
	dev-lang/rust
	media-libs/libcanberra
"

src_compile() {
	RYOKU_SRC="${S}" RYOKU_PKGVER="${PV}" \
		RYOKU_BUILD_DIR="${WORKDIR}/keysounds-niri-build" \
		"${S}/release/packages/ryoku-keysounds-niri/payload.sh" build
}

src_install() {
	RYOKU_SRC="${S}" RYOKU_PKGVER="${PV}" \
		RYOKU_BUILD_DIR="${WORKDIR}/keysounds-niri-build" \
		"${S}/release/packages/ryoku-keysounds-niri/payload.sh" install "${D}"
}

pkg_postinst() {
	ryoku_license_notice
}
