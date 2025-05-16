# Copyright 1999-2017 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI=6
inherit eutils toolchain-funcs

MY_PN=${PN}da
MY_P=${MY_PN}-${PV}

DESCRIPTION="Image viewers for the framebuffer console (fbi)"
HOMEPAGE="http://www.kraxel.org/blog/linux/fbida/"
SRC_URI="http://www.kraxel.org/releases/${MY_PN}/${MY_P}.tar.gz"
LICENSE="GPL-2 IJG"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~hppa ~ppc ~ppc64 ~sh ~sparc ~x86"
IUSE="curl fbcon +gif lirc +png scanner +tiff +webp"

CDEPEND="
	>=media-libs/fontconfig-2.2
	>=media-libs/freetype-2.0
	media-libs/libexif
	virtual/jpeg:*
	virtual/ttf-fonts
	x11-libs/libdrm
	gif? ( media-libs/giflib:= )
	png? ( media-libs/libpng:* )
	tiff? ( media-libs/tiff:* )
	webp? ( media-libs/libwebp )
"

DEPEND="${CDEPEND}"
RDEPEND="${CDEPEND}"

PATCHES=(
   "${FILESDIR}"/${MY_PN}-2.10-giflib-4.2.patch
   "${FILESDIR}"/${MY_PN}-2.10-fprintf-format.patch
   "${FILESDIR}"/${MY_PN}-2.13-Autoconf.patch
)

S=${WORKDIR}/${MY_P}

src_configure() {
	tc-export CC CPP

	# Let autoconf do its job and then fix things to build fbida
	# according to our specifications
	emake Make.config

	gentoo_fbida() {
		local useflag=${1}
		local config=${2}

		local option="no"
		use ${useflag} && option="yes"

		sed -i \
			-e "s|HAVE_${config}.*|HAVE_${config} := ${option}|" \
			"${S}/Make.config" || die
	}

   sed -i -e "s|HAVE_MOTIF.*|HAVE_MOTIF := no|" "${S}/Make.config" || die
   sed -i -e "s|HAVE_LIBTIFF.*|HAVE_LIBTIFF := no|" "${S}/Make.config" || die

	gentoo_fbida curl LIBCURL
	gentoo_fbida fbcon LINUX_FB_H
	gentoo_fbida gif LIBUNGIF
	gentoo_fbida lirc LIBLIRC
	gentoo_fbida png LIBPNG
	gentoo_fbida scanner LIBSANE
	gentoo_fbida tiff LIBTIFF
	gentoo_fbida webp LIBWEBP
}

src_compile() {
	emake verbose=yes fbi
}

src_install() {
   dobin fbi
	dodoc README
}