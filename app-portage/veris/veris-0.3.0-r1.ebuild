EAPI=8

DESCRIPTION="Preview-first Portage operations with typed plans and explicit approval"
HOMEPAGE="https://example.invalid/veris"
LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

# The source tarball is supplied locally by the personal build; it is never
# fetched or mirrored automatically.
RESTRICT="fetch mirror"

SRC_URI="veris-0.3.0-2220142c06e867ac.tar.xz"
S="${WORKDIR}/veris-0.3.0"

RDEPEND="
	sys-apps/portage
	app-portage/portage-utils
	app-admin/sudo
	sys-apps/diffutils
"
BDEPEND="dev-lang/go"

src_unpack() {
	tar -xJf "${DISTDIR}/${A}" -C "${WORKDIR}" || die "unpack ${A}"
}

src_compile() {
	export GOROOT="${GOROOT:-/usr/lib/go}"
	GOTOOLCHAIN=local GOPROXY=off GOFLAGS=-mod=vendor \
		go build -trimpath -mod=vendor -o veris ./cmd/veris || die "go build"
}

src_install() {
	dobin veris
	einstalldocs
	insinto /usr/share/applications
	doins "${FILESDIR}/veris.desktop"
	insinto /usr/share/man/man1
	doins "${FILESDIR}/veris.1"
	insinto /usr/share/bash-completion/completions
	newins "${FILESDIR}/completion.bash" veris
	insinto /usr/share/zsh/site-functions
	newins "${FILESDIR}/completion.zsh" _veris
	insinto /usr/share/fish/vendor_completions.d
	newins "${FILESDIR}/completion.fish" veris.fish
	insinto /usr/lib/tmpfiles.d
	newins "${FILESDIR}/veris-tmpfiles.conf" veris.conf
}

pkg_nofetch() {
	einfo "This personal package uses a fetch-restricted source tarball."
	einfo "Place $SRC_URI in $DISTDIR:"
	einfo "  veris-0.3.0-2220142c06e867ac.tar.xz"
	einfo "The manifest pins its SHA256; the rootfs build"
	einfo "--veris-distfile verifies and copies it."
}
