EAPI=8

DESCRIPTION="Library for output as text, XML, JSON or HTML; FreeBSD's tools use it"
HOMEPAGE="https://github.com/Juniper/libxo"
SRC_URI="https://github.com/Juniper/libxo/releases/download/${PV}/${P}.tar.gz"

LICENSE="BSD-2"
SLOT="0/1.7"
KEYWORDS="~amd64 ~arm64"

src_configure() {
	econf --disable-static --disable-gettext
}
src_install() {
	default
	find "${ED}" -name '*.la' -delete || die
}
