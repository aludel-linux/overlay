EAPI=8

inherit qmake-utils

COMMIT="ce8e09ad4daeb9fe59b60d6b228b0f7cf4055e16"
DESCRIPTION="Terminal widget for QML, made from qtermwidget"
HOMEPAGE="https://github.com/Swordfish90/qmltermwidget"
SRC_URI="https://github.com/Swordfish90/qmltermwidget/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[gui,widgets]
	dev-qt/qtdeclarative:6[widgets]
"
DEPEND="${RDEPEND}"

src_configure() {
	eqmake6
}

src_install() {
	emake -j1 INSTALL_ROOT="${ED}" install
	einstalldocs
}
