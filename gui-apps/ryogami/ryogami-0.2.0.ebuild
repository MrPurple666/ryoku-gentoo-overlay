EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Ryogami: the Ryoku wallpaper daemon and Qt Quick picker"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtdeclarative:6
	dev-qt/qtimageformats:6
	dev-qt/qtmultimedia:6[qml]
	gui-apps/quickshell
	media-gfx/imagemagick
	media-video/ffmpeg
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-lang/go
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-qt/qtbase:6
	dev-qt/qtshadertools:6
	dev-qt/qtmultimedia:6
	dev-util/vulkan-headers
"

src_compile() {
	RYOKU_SRC="${S}" RYOKU_BUILD_DIR="${WORKDIR}/ryogami-build" \
		"${S}/release/packages/ryogami/payload.sh" build
}

src_install() {
	RYOKU_BUILD_DIR="${WORKDIR}/ryogami-build" ryoku_payload_install ryogami gentoo
}

pkg_postinst() {
	ryoku_license_notice
}
