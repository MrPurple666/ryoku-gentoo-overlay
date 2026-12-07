EAPI=8

DESCRIPTION="skwd-paper wallpaper renderer backend for Ryogami"
HOMEPAGE="https://github.com/liixini/skwd-wall"
_TAG=v1.0.0-beta.23
_ASSET=skwd-paper-1.0.0_beta.23-1-x86_64.pkg.tar.zst
SRC_URI="https://github.com/liixini/skwd-wall/releases/download/${_TAG}/${_ASSET} -> ${P}.pkg.tar.zst"
S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip"

RDEPEND="
	x11-libs/libdrm
	x11-libs/libxkbcommon
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/libglvnd
	media-libs/libpulse
	media-libs/libva
	media-libs/libyuv
	media-libs/shaderc
	media-libs/vulkan-loader
	sys-libs/zlib
"
BDEPEND="app-arch/libarchive"

src_unpack() {
	:
}

src_install() {
	bsdtar -xpf "${DISTDIR}/${P}.pkg.tar.zst" -C "${D}" usr
}
