EAPI=8

DESCRIPTION="ls, cp, sort and the rest from somebody else than GNU, for the people who use the computer"
HOMEPAGE="https://github.com/aludel-linux/overlay"
S="${WORKDIR}"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="bsd busybox toybox uutils"
REQUIRED_USE="^^ ( bsd busybox toybox uutils )"

# GNU's tools stay: ebuilds are written for them, and what root starts expects them.
RDEPEND="
	sys-apps/coreutils
	bsd? ( sys-apps/chimerautils )
	busybox? ( sys-apps/busybox )
	toybox? ( sys-apps/toybox )
	uutils? ( sys-apps/uutils-coreutils )
"
DEPEND="${RDEPEND}"

# The names of GNU's coreutils. What the other one does not have stays GNU's.
NAMES="[ arch b2sum base32 base64 basename basenc cat chcon chgrp chmod chown chroot cksum comm cp csplit cut date dd df
	dir dircolors dirname du echo env expand expr factor false fmt fold head hostid id install join link ln logname ls
	md5sum mkdir mkfifo mknod mktemp mv nice nl nohup nproc numfmt od paste pathchk pinky pr printenv printf ptx pwd
	readlink realpath rm rmdir runcon seq sha1sum sha224sum sha256sum sha384sum sha512sum shred shuf sleep sort split
	stat stdbuf stty sum sync tac tail tee test timeout touch tr true truncate tsort tty uname unexpand uniq unlink users
	vdir wc who whoami yes"

src_install() {
	local n to has at=/usr/lib/other-coreutils missing=()
	use busybox && has=" $(echo $(busybox --list || die)) "
	use toybox && has=" $(echo $(toybox || die)) "
	set -f # one of them is called [
	for n in ${NAMES}; do
		to=
		if use bsd && [[ -x ${ESYSROOT}/usr/lib/chimerautils/bin/${n} ]]; then to=/usr/lib/chimerautils/bin/${n}
		elif use uutils && [[ -x ${ESYSROOT}/usr/bin/uu-${n} ]]; then to=/usr/bin/uu-${n}
		elif use busybox && [[ ${has} == *" ${n} "* ]]; then to=/bin/busybox
		elif use toybox && [[ ${has} == *" ${n} "* ]]; then to=/usr/bin/toybox
		fi
		if [[ ${to} ]]; then dosym "${to}" "${at}/${n}"; else missing+=( "${n}" ); fi
	done
	set +f
	(( ${#missing[@]} < 60 )) || die "hardly anything was found: ${missing[*]}"
	elog "Still GNU's: ${missing[*]:-nothing}"

	insinto /etc/profile.d
	newins - other-coreutils.sh <<-EOF
		# Not for root: what root starts (building packages, making the initramfs) is written for GNU's tools.
		[ "\$(/usr/bin/id -u)" = 0 ] || case ":\$PATH:" in
			*:${at}:*) ;;
			*) PATH="${at}:\$PATH" ;;
		esac
	EOF
	insinto /usr/share/fish/vendor_conf.d
	newins - other-coreutils.fish <<-EOF
		test (/usr/bin/id -u) = 0; or contains ${at} \$PATH; or set -gx PATH ${at} \$PATH
	EOF
}
