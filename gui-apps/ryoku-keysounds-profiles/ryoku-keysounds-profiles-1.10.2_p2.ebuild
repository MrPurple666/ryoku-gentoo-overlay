EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Key-sound sample profiles and the Mechvibes importer"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-lang/python
	media-video/ffmpeg
"
BDEPEND="
	dev-lang/python
	dev-vcs/git
	media-video/ffmpeg
"

src_compile() {
	RYOKU_SRC="${S}" RYOKU_PKGVER="${PV}" \
		RYOKU_BUILD_DIR="${WORKDIR}/keysounds-profiles-build" \
		"${S}/release/packages/ryoku-keysounds-profiles/payload.sh" build
}

src_install() {
	RYOKU_SRC="${S}" RYOKU_PKGVER="${PV}" \
		RYOKU_BUILD_DIR="${WORKDIR}/keysounds-profiles-build" \
		"${S}/release/packages/ryoku-keysounds-profiles/payload.sh" install "${D}"
}

pkg_postinst() {
	ryoku_license_notice
}
