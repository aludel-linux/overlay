EAPI=8

inherit toolchain-funcs xdg-utils

MY_T="0.1.0-beta.0+kaleidoscope.hare.${PV##*_p}"
DESCRIPTION="A desktop shell for Wayfire and Hyprland, whole-desktop presets"
HOMEPAGE="https://github.com/zoria-project/zoria"
SRC_URI="https://github.com/zoria-project/zoria/archive/refs/tags/v${MY_T/+/%2B}.tar.gz -> zoria-0.1.0beta0-${PV##*_p}.tar.gz"
S="${WORKDIR}/zoria-${MY_T/+/-}"

LICENSE="MPL-2.0"
SLOT="0"
KEYWORDS="~amd64"

COMMON="
	dev-libs/libgcrypt:=
	dev-libs/libvterm:=
	dev-libs/wayland
	dev-qt/qt5compat:6
	dev-qt/qtbase:6=[dbus,gui,network,opengl,sql,sqlite,wayland,widgets]
	dev-qt/qtdeclarative:6=
	dev-qt/qtsvg:6=
	dev-qt/qtwebengine:6=[widgets]
	gui-wm/wayfire:=
	kde-frameworks/syntax-highlighting:6=
	kde-plasma/layer-shell-qt:6=
	media-video/ffmpeg:=
	media-video/mpv:=[libmpv]
	sys-fs/fuse:3=
	sys-libs/ncurses:=[unicode(+)]
	virtual/zlib:=
	x11-libs/cairo
	x11-libs/pango
"
DEPEND="${COMMON}
	dev-libs/wayland-protocols
"
# cpptrace: quickshell uses the library, but its ebuild in guru (0.3.2) only names it for building.
RDEPEND="${COMMON}
	app-shells/fish
	dev-cpp/cpptrace[unwind]
	dev-qt/qtmultimedia:6
	gui-apps/grim
	gui-apps/quickshell[bluetooth,greetd,hyprland,layer-shell,mpris,notifications,pam,pipewire,screencopy,session-lock,toplevel-management,tray,upower,wayland]
	gui-apps/slurp
	gui-apps/swayidle
	gui-apps/wl-clipboard
	media-fonts/symbols-nerd-font
	media-sound/playerctl
	media-video/wireplumber
	sys-apps/xdg-desktop-portal-gtk
	x11-libs/libnotify
	x11-libs/qmltermwidget
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"

# The recipe for Arch that comes with it says how it is built and what goes where: one list, not two.
arch_recipe() {
	(
		set -e
		pkgdir=${ED} srcdir=${WORKDIR}
		source packaging/arch/PKGBUILD
		cd "${WORKDIR}"
		ln -sfn "${S}" "${WORKDIR}/zoria-${pkgver}"
		"$1"
	) || die "$1 of the recipe failed"
}

src_compile() {
	tc-export CXX CC PKG_CONFIG
	arch_recipe build
}
src_test() { arch_recipe check; }
src_install() {
	arch_recipe package
	# greetd's user has another name here than on Arch
	sed -i 's/ greeter greeter / greetd greetd /' "${ED}"/usr/lib/tmpfiles.d/zoria-greeter.conf || die
	# Arch's package of the icon font brings such a rule, Gentoo's does not.
	insinto /etc/fonts/conf.avail
	doins "${FILESDIR}"/60-zoria-symbols.conf
	dosym -r /etc/fonts/conf.avail/60-zoria-symbols.conf /etc/fonts/conf.d/60-zoria-symbols.conf
}

pkg_postinst() { xdg_icon_cache_update; xdg_desktop_database_update; }
pkg_postrm() { xdg_icon_cache_update; xdg_desktop_database_update; }
