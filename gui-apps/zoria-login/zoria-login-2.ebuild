EAPI=8

DESCRIPTION="The login screen of ZORIA as an OpenRC service that s6 watches"
HOMEPAGE="https://github.com/zoria-project/zoria"
S="${WORKDIR}"

LICENSE="MPL-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	acct-user/greetd
	gui-apps/zoria
	gui-libs/greetd
	gui-wm/labwc
	sys-apps/dbus
	sys-apps/openrc[s6(-)]
	sys-auth/elogind
"

src_install() {
	newinitd "${FILESDIR}"/greetd.initd zoria-login
	exeinto /usr/libexec
	doexe "${FILESDIR}"/zoria-login
	insinto /etc/greetd
	doins "${FILESDIR}"/zoria.toml
}

pkg_postinst() {
	elog "To start it with the system:  rc-update add zoria-login default"
}
