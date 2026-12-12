# Ryoku Gentoo Edition overlay
# Additive layer over the official Gentoo tree. Every ebuild here builds the
# Ryoku sources from the pinned upstream commit; no package copies files that
# another ebuild already owns.

EAPI=8

inherit toolchain-funcs

# Gentoo has no epoch. Upstream reset the version from 1.10.2 to 1.1.1, so
# the package version stays 1.10.2_p3 (newer for Portage) while the installed
# payload reports the upstream release it carries.
#
# The source is the public upstream archive. The Gentoo payload mode and the
# package tables live in this eclass's files/gentoo-payloads.patch, applied in
# src_prepare, so the ebuild never needs a private fork commit.
RYOKU_GENTOO_SOURCE_REPO="https://github.com/Ryoku-dev/ryoku"
RYOKU_GENTOO_COMMIT="7561099c2c518c8796adaad7f321ff2bd993d270"
RYOKU_GENTOO_UPSTREAM_VERSION="1.1.1"
RYOKU_GENTOO_DISTNAME="ryoku-${RYOKU_GENTOO_COMMIT}"
RYOKU_GENTOO_HOMEPAGE="https://github.com/Ryoku-dev/ryoku"
RYOKU_GENTOO_RELEASE="${RYOKU_GENTOO_UPSTREAM_VERSION}"
RYOKU_GENTOO_ECLASS_DIR="${BASH_SOURCE[0]%/*}"
RYOKU_GENTOO_PAYLOAD_PATCH="${RYOKU_GENTOO_ECLASS_DIR}/files/gentoo-payloads.patch"

SRC_URI="${RYOKU_GENTOO_SOURCE_REPO}/archive/${RYOKU_GENTOO_COMMIT}.tar.gz -> ${RYOKU_GENTOO_DISTNAME}.tar.gz"
S="${WORKDIR}/${RYOKU_GENTOO_DISTNAME}"

src_prepare() {
	default
	eapply "${RYOKU_GENTOO_PAYLOAD_PATCH}"
}

# Gentoo amd64 installs Qt modules under lib64; Arch and Void use lib.
# get_libdir() is a function and must not run in ebuild global scope.
ryoku_qml_dir() {
	if [[ -n ${RYOKU_QMLDIR:-} ]]; then
		printf '%s\n' "${RYOKU_QMLDIR}"
		return
	fi
	printf '/usr/%s/qt6/qml\n' "$(get_libdir)"
}

ryoku_src() {
	printf '%s\n' "${S}"
}

# Build one Go command from a module directory. The CLI, shell, Hub and WM
# provider commit their vendor trees; the app helpers do not, so those use the
# go.sum-verified module proxy during the binhost build.
ryoku_go_build() {
	local module="${S}/$1"
	local output="$2"
	local package="${3:-.}"
	local mod="vendor"
	[[ -d "${module}/vendor" ]] || mod="mod"
	(
		cd "${module}" || die "missing module ${module}"
		CGO_ENABLED=0 go build -trimpath -mod="${mod}" -o "${output}" "${package}" || die "go build $1"
	)
}

# Install one shared upstream payload for this edition. Payload scripts remain
# the single source of file placement; the Gentoo mode only selects host
# integration (Portage table, systemd units, no Arch boot or package hooks).
ryoku_payload_install() {
	local payload="$1"
	local init="${2:-gentoo}"
	local build_dir="${RYOKU_BUILD_DIR:-${WORKDIR}/ryoku-build}"
	local qml_dir
	qml_dir="$(ryoku_qml_dir)" || die "cannot resolve the Qt QML directory"
	[[ -x "${S}/release/packages/${payload}/payload.sh" ]] || die "missing payload ${payload}"
	[[ -n ${RYOKU_PREBUILT_DIR:-} ]] && export RYOKU_PREBUILT_DIR
	RYOKU_SRC="${S}" \
	RYOKU_BUILD_DIR="${build_dir}" \
	RYOKU_PKGVER="${RYOKU_GENTOO_UPSTREAM_VERSION}" \
	RYOKU_RELEASE="v${RYOKU_GENTOO_RELEASE}" \
	RYOKU_CHANNEL="testing" \
	RYOKU_NAME="Ryoku" \
	RYOKU_COMMIT="${RYOKU_GENTOO_COMMIT}" \
	RYOKU_QMLDIR="${qml_dir}" \
		"${S}/release/packages/${payload}/payload.sh" install "${D}" "${init}"
}

ryoku_license_notice() {
	einfo "Ryoku is GPL-3.0-or-later; third-party notices ship in ${S}/NOTICE"
}
