EAPI=8

DESCRIPTION="Oh My Zsh framework for the Ryoku Zsh integration"
HOMEPAGE="https://github.com/ohmyzsh/ohmyzsh"
_COMMIT=4b657407c98bbc8830ae66c2ac7ff3d737c55a83
SRC_URI="https://github.com/ohmyzsh/ohmyzsh/archive/${_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/ohmyzsh-${_COMMIT}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

RDEPEND="app-shells/zsh"

src_install() {
	insinto /usr/share/oh-my-zsh
	doins -r .
	dodoc LICENSE.txt
}
