# Copyright 1999-2017 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI=6
inherit autotools flag-o-matic qmake-utils user

DESCRIPTION="Anonymous torrent client i2p"
HOMEPAGE="http://www.transmissionbt.com/"
# https://github.com/l-n-s/${PN}

LICENSE="GPL-3 GPL-2 MIT"
SLOT=0
IUSE=""
KEYWORDS=""
SRC_URI="${P}.tar.xz"
RESTRICT="fetch miror"

RDEPEND="net-misc/curl
dev-libs/libevent
"
DEPEND="${RDEPEND}
	!net-p2p/transmission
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

	econf
}


src_compile() {
	emake
}

src_install() {
	default

	rm "${ED%/}"/usr/share/transmission/web/LICENSE || die

	#newinitd "${FILESDIR}"/transmission-daemon.initd.10 transmission-daemon
	#newconfd "${FILESDIR}"/transmission-daemon.confd.4 transmission-daemon
}

pkg_postinst() {
	enewgroup transmission
	enewuser transmission -1 -1 /var/lib/transmission transmission

	if [[ ! -e "${EROOT%/}"/var/lib/transmission ]]; then
		mkdir -p "${EROOT%/}"/var/lib/transmission || die
		chown transmission:transmission "${EROOT%/}"/var/lib/transmission || die
	fi
}