EAPI=8

inherit toolchain-funcs

ALUDEL=aludel-musl-patches-1
DESCRIPTION="What NVIDIA's driver expects of glibc's mutexes, for musl"
HOMEPAGE="https://chimera-linux.org/news/2026/11/musl-nvidia.html"
SRC_URI="mirror://aludel/musl-patches/releases/download/1/${ALUDEL}.tar.xz"
S="${WORKDIR}/${ALUDEL}/nvidia"

LICENSE="BSD-2"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"

DEPEND="sys-libs/gcompat"
# musl's loader gives this library to every file built for glibc, and gcompat with it.
RDEPEND="${DEPEND}
	elibc_musl? ( sys-libs/musl[glibc-objects] )
"

src_compile() {
	$(tc-getCC) ${CPPFLAGS} ${CFLAGS} -fPIC -shared ${LDFLAGS} -Wl,-soname,libnvcompat.so.0 -Wl,--no-as-needed \
		-o libnvcompat.so.0 libnvcompat.c -L"${ESYSROOT}"/usr/lib -l:libgcompat.so.0 || die
}
src_install() {
	exeinto /usr/lib
	doexe libnvcompat.so.0
}
