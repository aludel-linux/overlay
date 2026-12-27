EAPI=8

inherit cmake flag-o-matic multiprocessing

K=6.18.69 # its own small kernel, the one DYBBUK is tried with; the systems it starts have theirs
DESCRIPTION="Boot menu for btrfs: finds systems and snapshots by itself and starts them with kexec"
HOMEPAGE="https://github.com/aludel-linux/dybbuk"
SRC_URI="mirror://aludel/dybbuk/releases/download/v${PV}/${P}.tar.xz mirror+https://cdn.kernel.org/pub/linux/kernel/v${K%%.*}.x/linux-${K}.tar.xz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

BDEPEND="
	app-alternatives/bc
	app-alternatives/lex
	app-alternatives/yacc
	app-arch/zstd
	dev-lang/perl
	sys-apps/file
	virtual/libelf
"

src_unpack() {
	unpack "${P}.tar.xz"
	# The parts for other processors and the largest graphics drivers are most of it; only their Kconfig is asked for.
	local not=( "arch/[a-tv-wyz]*/*" "Documentation/*" "tools/testing/*" drivers/gpu/drm/{amd,i915,xe,nouveau,msm}/"*" )
	tar -xf "${DISTDIR}/linux-${K}.tar.xz" -C "${WORKDIR}" "${not[@]/#/--exclude=linux-${K}/}" || die
	tar -xf "${DISTDIR}/linux-${K}.tar.xz" -C "${WORKDIR}" --wildcards "linux-${K}/arch/*/Kconfig*" \
		"linux-${K}/drivers/gpu/drm/*/Kconfig*" "linux-${K}/Documentation/Kconfig" || die
}
src_prepare() {
	sed -i 's/ -Werror / /' CMakeLists.txt || die # warnings of a compiler that did not exist yet
	cmake_src_prepare
}
src_configure() {
	filter-lto
	cmake_src_configure
}
src_compile() {
	cmake_build dybbuk
	unset LDFLAGS CFLAGS CXXFLAGS ARCH # the kernel has its own
	JOBS=$(makeopts_jobs) bash image/build.sh "${WORKDIR}/linux-${K}" "${T}/image" "${BUILD_DIR}/dybbuk" || die
}
src_install() {
	dobin "${BUILD_DIR}/dybbuk"
	insinto /usr/lib/dybbuk
	newins "${T}/image/BOOT.EFI" dybbuk.efi
	dodoc README.md
}
pkg_postinst() {
	# Where it starts the computer already, the new one takes its place; the one before stays beside it.
	local at
	for at in "${EROOT}"/efi "${EROOT}"/boot/efi "${EROOT}"/boot; do
		[[ -f ${at}/EFI/dybbuk/dybbuk.efi ]] || continue
		cmp -s "${EROOT}/usr/lib/dybbuk/dybbuk.efi" "${at}/EFI/dybbuk/dybbuk.efi" && continue
		cp "${at}/EFI/dybbuk/dybbuk.efi" "${at}/EFI/dybbuk/before.efi" &&
			cp "${EROOT}/usr/lib/dybbuk/dybbuk.efi" "${at}/EFI/dybbuk/new.efi" && sync -f "${at}/EFI/dybbuk/new.efi" &&
			mv "${at}/EFI/dybbuk/new.efi" "${at}/EFI/dybbuk/dybbuk.efi" || ewarn "${at} still has the DYBBUK from before"
	done
}
