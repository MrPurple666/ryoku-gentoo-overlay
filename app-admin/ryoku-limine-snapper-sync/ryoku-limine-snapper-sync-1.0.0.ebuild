EAPI=8

inherit systemd

DESCRIPTION="Refresh Limine boot entries from Snapper Btrfs snapshots"
HOMEPAGE="https://github.com/Ryoku-dev/ryoku"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-backup/snapper
	sys-apps/util-linux
	sys-fs/btrfs-progs
"

S="${WORKDIR}"

src_install() {
	dobin "${FILESDIR}/ryoku-limine-snapper-sync"
	systemd_dounit "${FILESDIR}/ryoku-limine-snapper-sync.service"
	systemd_dounit "${FILESDIR}/ryoku-limine-snapper-sync.timer"
}
