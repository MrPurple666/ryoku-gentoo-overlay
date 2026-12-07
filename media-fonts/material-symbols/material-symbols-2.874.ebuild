EAPI=8

DESCRIPTION="Google Material Symbols variable fonts"
HOMEPAGE="https://github.com/google/material-design-icons"
_COMMIT=bb04090f930e272697f2a1f0d7b352d92dfeee43

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

SRC_URI="
	https://raw.githubusercontent.com/google/material-design-icons/${_COMMIT}/variablefont/MaterialSymbolsOutlined%5BFILL,GRAD,opsz,wght%5D.ttf -> MaterialSymbolsOutlined.ttf
	https://raw.githubusercontent.com/google/material-design-icons/${_COMMIT}/variablefont/MaterialSymbolsRounded%5BFILL,GRAD,opsz,wght%5D.ttf -> MaterialSymbolsRounded.ttf
	https://raw.githubusercontent.com/google/material-design-icons/${_COMMIT}/variablefont/MaterialSymbolsSharp%5BFILL,GRAD,opsz,wght%5D.ttf -> MaterialSymbolsSharp.ttf
	https://raw.githubusercontent.com/google/material-design-icons/${_COMMIT}/LICENSE -> LICENSE
"

S="${WORKDIR}"

src_unpack() {
	:
}

src_install() {
	insinto /usr/share/fonts/material-symbols
	doins "${DISTDIR}"/MaterialSymbols*.ttf
	dodoc "${DISTDIR}/LICENSE"
}
