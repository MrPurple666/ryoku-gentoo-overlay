EAPI=8

inherit ryoku-gentoo

TRANSCRIBE_PV="0.4.2"
TRANSCRIBE_SHA256="5455374e18adaa0d79ff48104b13109d15dd6002edda999eda1179a86ea09c5b"
SRC_URI+=" https://github.com/handy-computer/transcribe.cpp/archive/refs/tags/v${TRANSCRIBE_PV}.tar.gz -> transcribe.cpp-${TRANSCRIBE_PV}.tar.gz"

DESCRIPTION="Ryoku voice typing: local speech-to-text with Parakeet and Whisper"
HOMEPAGE="${RYOKU_GENTOO_HOMEPAGE}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	gui-apps/wl-clipboard
	media-libs/vulkan-loader
	media-video/pipewire
	x11-libs/libxkbcommon
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/pkgconf
	dev-util/wayland-scanner
	media-libs/shaderc
	dev-util/spirv-headers
	dev-util/vulkan-headers
	sys-devel/gcc
"

src_compile() {
	local transcribe_sha
	transcribe_sha="$(sha256sum "${DISTDIR}/transcribe.cpp-${TRANSCRIBE_PV}.tar.gz" | cut -d' ' -f1)"
	[[ ${transcribe_sha} == "${TRANSCRIBE_SHA256}" ]] ||
		die "transcribe.cpp archive hash mismatch"
	TRANSCRIBE_SRC="${WORKDIR}/transcribe.cpp-${TRANSCRIBE_PV}" \
	RYOKU_SRC="${S}" RYOKU_BUILD_DIR="${WORKDIR}" \
		"${S}/release/packages/ryoku-dictation/payload.sh" build
}

src_install() {
	RYOKU_SRC="${S}" RYOKU_BUILD_DIR="${WORKDIR}" \
		"${S}/release/packages/ryoku-dictation/payload.sh" install "${D}" systemd
}

pkg_postinst() {
	ryoku_license_notice
}
