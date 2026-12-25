EAPI=8

inherit meson

DESCRIPTION="The tools of FreeBSD for Linux, as Chimera Linux has them"
HOMEPAGE="https://github.com/chimera-linux/chimerautils"
SRC_URI="https://github.com/chimera-linux/chimerautils/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="BSD BSD-2 BSD-4 ISC MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

DEPEND="
	app-arch/bzip2:=
	app-arch/xz-utils
	app-arch/zstd:=
	dev-libs/libedit
	dev-libs/libxo:=
	dev-libs/openssl:=
	sys-apps/acl
	sys-libs/ncurses:=
	virtual/zlib:=
	elibc_musl? ( sys-libs/musl )
"
RDEPEND="${DEPEND}"
BDEPEND="
	app-alternatives/yacc
	sys-devel/flex
	virtual/pkgconfig
"

# All of it stays in a directory of its own: the usual names belong to GNU's tools, which building packages needs.
# sys-apps/other-coreutils puts them in front for people.
src_configure() {
	local emesonargs=(
		--prefix="${EPREFIX}/usr/lib/chimerautils"
		--bindir=bin --sbindir=bin --libdir=lib --libexecdir=libexec --mandir=share/man
		--sysconfdir="${EPREFIX}/usr/lib/chimerautils/etc"
		-Dinstall-lib=false
		-Dchimera_realpath=enabled
		-Dselinux=disabled
	)
	meson_src_configure
}
src_install() {
	meson_src_install
	rm -f "${ED}"/usr/lib/chimerautils/bin/su || die # experimental, and it would be setuid
}
