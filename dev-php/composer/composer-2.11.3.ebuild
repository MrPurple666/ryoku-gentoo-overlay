EAPI=8

DESCRIPTION="Dependency manager for PHP"
HOMEPAGE="https://getcomposer.org/"
SRC_URI="https://getcomposer.org/download/${PV}/composer.phar -> ${P}.phar"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND="dev-lang/php"

S="${WORKDIR}"

src_install() {
	newbin "${DISTDIR}/${P}.phar" composer
}
