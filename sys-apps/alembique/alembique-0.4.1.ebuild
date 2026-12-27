EAPI=8

inherit cmake

DESCRIPTION="Package manager for Gentoo's ebuilds, Exherbo's exheres and recipes of the AUR"
HOMEPAGE="https://github.com/aludel-linux/alembique"
SRC_URI="mirror://aludel/alembique/releases/download/v${PV}/${P}.tar.xz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64"
IUSE="+portage-names test"
RESTRICT="!test? ( test )"

RDEPEND="
	acct-group/portage
	acct-user/portage
	app-arch/bzip2
	app-arch/tar
	app-arch/xz-utils
	app-arch/zstd
	app-crypt/gnupg
	app-shells/bash
	dev-vcs/git
	net-misc/rsync
	net-misc/wget
	sys-apps/findutils
	sys-apps/sandbox
	sys-apps/shadow
	sys-devel/gnuconfig
	sys-devel/patch
	app-portage/elt-patches
	app-portage/getuto
	portage-names? ( !sys-apps/portage )
"

src_configure() {
	# It has to run when the C++ library is the thing that is broken.
	export LDFLAGS+=" -static-libstdc++ -static-libgcc"
	cmake_src_configure
}
src_test() {
	local t
	for t in unit unit_base unit_declare unit_host unit_aur unit_foreign; do
		"${BUILD_DIR}/${t}" || die
	done
}
src_install() {
	cmake_src_install
	insinto /usr/share/portage/config
	doins data/make.globals
	newins data/repos.conf.default repos.conf
	keepdir /etc/portage /var/cache/distfiles /var/cache/binpkgs /var/log/portage/elog
	if use portage-names; then
		local n
		for n in emerge ebuild portageq dispatch-conf emerge-webrsync \
			env-update fixpackages quickpkg; do
			dosym alembique /usr/bin/${n}
		done
	fi
	dodoc README.md
}
pkg_preinst() {
	chown portage:portage "${ED}"/var/cache/distfiles "${ED}"/var/log/portage{,/elog} || die
	chmod g+s,ug+rwx "${ED}"/var/cache/distfiles "${ED}"/var/log/portage{,/elog} || die
}
pkg_postinst() {
	mkdir -p "${EROOT}"/var/db/repos # not as a file of the package: the repositories may be another file system, read-only
}
