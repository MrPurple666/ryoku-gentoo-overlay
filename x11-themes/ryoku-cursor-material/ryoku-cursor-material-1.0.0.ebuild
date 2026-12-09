EAPI=8

inherit ryoku-gentoo

DESCRIPTION="Material Bibata pointer in the Ryoku accent"
HOMEPAGE="https://github.com/SakibShahariar/material-bibata-cursor"
_BIBATA_COMMIT=f4ccfe8abb63fddc7b3ce51a866fd8378395cb3d
SRC_URI+=" https://github.com/rtgiskard/bibata_cursor/archive/${_BIBATA_COMMIT}.tar.gz -> bibata_cursor-${_BIBATA_COMMIT}.tar.gz"

LICENSE="GPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-lang/python
	gnome-base/librsvg
	x11-apps/xcursorgen
"
BDEPEND="
	app-shells/fish
	dev-lang/python
	gnome-base/librsvg
	x11-apps/xcursorgen
"

src_compile() {
	local work="${WORKDIR}/cursor-work"
	rm -rf "${work}"
	mkdir -p "${work}/scripts"
	cp "${S}/release/packages/ryoku-cursor-material/themes.json" \
		"${work}/themes.json"
	cp "${S}/release/packages/ryoku-cursor-material/compile_bibata_material.fish" \
		"${S}/release/packages/ryoku-cursor-material/metadata_generator.py" \
		"${work}/scripts/"
	local bibata
	bibata=$(find "${WORKDIR}" -maxdepth 1 -type d -name "bibata_cursor-*" | head -n1)
	[[ -n ${bibata} ]] || die "bibata cursor checkout missing"
	cp -a "${bibata}" "${work}/scripts/bibata_cursor"
	BIBATA_MATERIAL_INSTALL_DIR="${work}/out" \
		fish "${work}/scripts/compile_bibata_material.fish" Ryoku
	[[ -d "${work}/out/Bibata-Material-Ryoku" ]] || die "cursor build produced no theme"
}

src_install() {
	insinto /usr/share/icons
	doins -r "${WORKDIR}/cursor-work/out/Bibata-Material-Ryoku"

	insinto /usr/share/ryoku-cursor-material/bibata
	doins -r "${WORKDIR}"/bibata_cursor-*/src "${WORKDIR}"/bibata_cursor-*/svg \
		"${WORKDIR}"/bibata_cursor-*/config
	dobin "${S}/release/packages/ryoku-cursor-material/ryoku-cursor-material-recolor"
}
