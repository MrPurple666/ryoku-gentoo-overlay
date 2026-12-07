EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryoku.Blobs and Ryoku.Spatial3D QML plugins for the shell frame"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtquick3d:6
"
BDEPEND="
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtquick3d:6
	dev-qt/qtshadertools:6
	dev-build/cmake
	dev-build/ninja
"

src_compile() {
	mkdir -p "${WORKDIR}/ryoku-build"
	RYOKU_BLOBS_BUILD="${WORKDIR}/ryoku-build/cmake" \
		"${S}/ryoku/shell/plugin/build.sh" "${WORKDIR}/ryoku-build/qml"
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryoku-build" ryoku_payload_install ryoku-blobs gentoo
}

pkg_postinst() {
	ryoku_license_notice
}
