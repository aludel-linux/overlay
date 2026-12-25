EAPI=8

DESCRIPTION="Boot loader Limine as its authors built it, and a menu that follows the kernels"
HOMEPAGE="https://limine-bootloader.org/"
SRC_URI="https://github.com/Limine-Bootloader/Limine/releases/download/v${PV}/limine-binary.tar.xz -> limine-binary-${PV}.tar.xz"
S="${WORKDIR}/limine-binary"

LICENSE="BSD-2"
SLOT="0"
KEYWORDS="~amd64"
# Building it takes LLVM with every target; this is one file of 400 kB.
RESTRICT="mirror"

RDEPEND="
	!sys-boot/limine
	app-shells/bash
	sys-apps/util-linux
"
QA_PREBUILT="*"

src_compile() { :; }
src_install() {
	insinto /usr/share/limine
	doins BOOTX64.EFI BOOTIA32.EFI
	dobin "${FILESDIR}"/limine-menu
	exeinto /usr/lib/kernel/postinst.d
	newexe "${FILESDIR}"/limine-menu.install 95-limine-menu.install
	dodoc 3RDPARTY.md LICENSE
}
pkg_postinst() {
	[[ ${EROOT} ]] || ! compgen -G "/efi/EFI/limine/limine.efi" > /dev/null || limine-menu install || ewarn "Limine on the EFI partition is still the one from before"
}
