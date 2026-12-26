EAPI=8

DESCRIPTION="The name of the distribution: os-release, and its sign for fastfetch"
HOMEPAGE="https://www.freedesktop.org/software/systemd/man/latest/os-release.html"
S="${WORKDIR}"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-apps/baselayout"

src_install() {
	insinto /usr/share/aludel
	doins "${FILESDIR}"/{os-release,logo.txt,woodcut.png}
	insinto /usr/share/icons/hicolor/128x128/apps
	newins "${FILESDIR}"/icon.png aludel.png
	insinto /etc/xdg/fastfetch
	newins "${FILESDIR}"/fastfetch.jsonc config.jsonc
	exeinto /etc/cron.weekly
	newexe "${FILESDIR}"/weekly aludel
}

pkg_postinst() {
	# baselayout owns this link and points it to Gentoo's. In /etc it is a protected setting, so an update leaves it alone.
	ln -sfn ../usr/share/aludel/os-release "${EROOT}"/etc/os-release || die
	echo "Aludel Linux \\r (\\l)" > "${EROOT}"/etc/issue || die
	# lsb-release and KDE's "About this System" have files of their own that say Gentoo.
	printf 'DISTRIB_ID="Aludel"\nDISTRIB_DESCRIPTION="Aludel Linux"\n' > "${EROOT}"/etc/lsb-release || die
	mkdir -p "${EROOT}"/etc/xdg || die
	printf '[General]\nName=Aludel Linux\nLogoPath=/usr/share/icons/hicolor/128x128/apps/aludel.png\n' \
		> "${EROOT}"/etc/xdg/kcm-about-distrorc || die
}

pkg_postrm() {
	[[ ${REPLACED_BY_VERSION} ]] || ln -sfn ../usr/lib/os-release "${EROOT}"/etc/os-release
}
