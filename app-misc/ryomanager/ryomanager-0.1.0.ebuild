EAPI=8

DESCRIPTION="System monitor and process manager for Ryoku"
HOMEPAGE="https://github.com/Ryoku-dev/ryomanager"
_COMMIT=459c6714e31276f73025369e722cf4ab48eccbc3
SRC_URI="https://github.com/Ryoku-dev/ryomanager/archive/${_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/ryomanager-${_COMMIT}"
RESTRICT="network-sandbox"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	net-libs/webkit-gtk:4.1
	x11-libs/gtk+:3
"
BDEPEND="
	dev-lang/go
	net-libs/nodejs
	dev-util/pkgconf
"

src_compile() {
	cd "${S}/frontend" || die
	npm ci || die "frontend dependencies"
	npm run build || die "frontend build"
	cd "${S}" || die
	CGO_ENABLED=1 go build -trimpath -tags 'desktop,production,webkit2_41' \
		-ldflags '-s -w' -o "${WORKDIR}/ryomanager" . || die "ryomanager build"
}

src_install() {
	dobin "${WORKDIR}/ryomanager"
	domenu "${S}/release/packages/ryomanager/ryomanager.desktop"
	doicon -s 64 "${S}/build/appicon.png"
	dodoc "${S}/LICENSE"
}
