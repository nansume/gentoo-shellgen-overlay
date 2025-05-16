# Copyright 1999-2018 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI=6
inherit autotools flag-o-matic qmake-utils user

DESCRIPTION="A Fast, Easy and Free BitTorrent client"
HOMEPAGE="http://www.transmissionbt.com/ https://github.com/l-n-s/transmission-i2p"

LICENSE="GPL-2 MIT"
SLOT=0
IUSE=""
KEYWORDS=""
SRC_URI="https://raw.githubusercontent.com/transmission/transmission-releases/master/${P}.tar.xz"
RESTRICT="miror"

RDEPEND="net-misc/curl
dev-libs/libevent
"
DEPEND="${RDEPEND}
	>=dev-libs/glib-2.32
	dev-util/intltool
	sys-devel/gettext
	virtual/os-headers
	virtual/pkgconfig
"

S="${WORKDIR}/transmission-${PV}"

src_prepare() {
	sed -i -e '/CFLAGS/s:-ggdb3::' configure.ac || die

	# http://trac.transmissionbt.com/ticket/4324
	sed -i -e 's|noinst\(_PROGRAMS = $(TESTS)\)|check\1|' libtransmission/Makefile.am || die

	# Prevent m4_copy error when running aclocal
	# m4_copy: won't overwrite defined macro: glib_DEFUN
	rm m4/glib-gettext.m4 || die

	default
	eautoreconf
}

src_configure() {
	# https://bugs.gentoo.org/577528
	append-lfs-flags

	econf \
	--enable-cli \
	--without-inotify \
	--enable-lightweight \
	--with-kqueue=no \
	--enable-nls=no
}


src_compile() {
	emake
}

src_install() {
	default

	rm "${ED%/}"/usr/share/transmission/web/LICENSE || die
}

pkg_postinst() {
	enewgroup transmission
	enewuser transmission -1 -1 /var/lib/transmission transmission

	if [[ ! -e "${EROOT%/}"/var/lib/transmission ]]; then
		mkdir -p "${EROOT%/}"/var/lib/transmission || die
		chown transmission:transmission "${EROOT%/}"/var/lib/transmission || die
	fi
}