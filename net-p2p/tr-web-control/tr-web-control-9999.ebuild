# Copyright 1999-2017 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI=6

DESCRIPTION="transmission web control"
SRC_URI="https://github.com/ronggang/transmission-web-control/raw/master/release/transmission-control-full.tar.gz -> ${P}.tar.gz"

LICENSE=""
SLOT="0"
KEYWORDS="~x86 ~amd64"
IUSE="i2p"

RDEPEND="
!i2p? ( net-p2p/transmission )
i2p? ( net-p2p/transmission-i2p )
"

S=${WORKDIR}

src_install() {
	insinto /usr/share/transmission
	mv web/index.html web/index.new.html
	rm web/transmission-control-full.tar.gz
	doins -r web
}