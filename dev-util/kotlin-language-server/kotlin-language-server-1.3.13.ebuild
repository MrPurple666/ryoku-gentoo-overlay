EAPI=8

inherit wrapper

DESCRIPTION="Kotlin language server for editors"
HOMEPAGE="https://github.com/fwcd/kotlin-language-server"
SRC_URI="https://github.com/fwcd/kotlin-language-server/releases/download/${PV}/server.zip -> ${P}.zip"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND=">=dev-java/openjdk-21:21"
BDEPEND="app-arch/unzip"

S="${WORKDIR}"

src_install() {
	insinto /usr/share/kotlin-language-server
	doins -r server/lib
	doins server/licenseReport.html
	exeinto /usr/share/kotlin-language-server/bin
	doexe server/bin/kotlin-language-server
	make_wrapper kotlin-language-server \
		/usr/share/kotlin-language-server/bin/kotlin-language-server
}
