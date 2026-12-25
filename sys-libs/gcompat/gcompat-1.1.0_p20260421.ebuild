EAPI=8

inherit toolchain-funcs

COMMIT=06600632096b14e03e32b234ec0b02a9d4d045e9 # no release since 1.1.0; NVIDIA's driver needs functions added later
DESCRIPTION="Functions of glibc that musl does not have, for programs that were built for glibc"
HOMEPAGE="https://git.adelielinux.org/adelie/gcompat"
SRC_URI="https://git.adelielinux.org/adelie/gcompat/-/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="UoI-NCSA"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"

RDEPEND="elibc_musl? ( sys-libs/musl )"

src_compile() {
	local musl glibc
	case ${CHOST} in
		x86_64*) musl=ld-musl-x86_64.so.1 glibc=ld-linux-x86-64.so.2 ;;
		aarch64*) musl=ld-musl-aarch64.so.1 glibc=ld-linux-aarch64.so.1 ;;
	esac
	ARGS=(
		CC="$(tc-getCC)" CFLAGS="${CFLAGS}" CPPFLAGS="${CPPFLAGS}" LDFLAGS="${LDFLAGS}" WITH_OBSTACK=no
		LINKER_PATH="${EPREFIX}/lib/${musl}" LOADER_NAME="${glibc}" LOADER_PATH="/usr/lib/${glibc}"
		LIBGCOMPAT_PATH="/usr/lib/libgcompat.so.0"
	)
	emake "${ARGS[@]}"
}
src_install() {
	emake "${ARGS[@]}" DESTDIR="${ED}" install
	# Where programs for glibc on x86_64 look for their loader; elsewhere it is /lib already.
	[[ ${CHOST} != x86_64* ]] || dosym -r /usr/lib/ld-linux-x86-64.so.2 /lib64/ld-linux-x86-64.so.2
	dodoc README.rst
}
