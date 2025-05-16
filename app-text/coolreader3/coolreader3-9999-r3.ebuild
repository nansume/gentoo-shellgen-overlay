# Copyright 1999-2016 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI="6"

EGIT_REPO_URI="git://crengine.git.sourceforge.net/gitroot/crengine/crengine"

inherit cmake-utils git-r3

HYP_ARCH="AlReader2.Hyphen.zip"

DESCRIPTION="CoolReader - reader of eBook files (fb2,epub,htm,rtf,txt)"
HOMEPAGE="http://www.coolreader.org/"
SRC_URI="hyphen? ( http://alreader.com/downloads/${HYP_ARCH} )"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS=""
IUSE="+qt4 qt5 wxwidgets hyphen"

DEPEND="sys-libs/zlib
	media-libs/libpng
	virtual/jpeg
	media-libs/freetype
	wxwidgets? ( x11-libs/wxGTK:2.8 )
	qt4? ( dev-qt/qtcore:4
		dev-qt/qtgui:4 )
	qt5? ( dev-qt/qtcore:5
		dev-qt/qtgui:5 )
	hyphen? ( app-arch/unzip )"
RDEPEND="${DEPEND}
	media-fonts/liberation-fonts"

REQUIRED_USE="
^^ ( qt4 qt5 wxwidgets )
qt4? ( !qt5 !wxwidgets )
qt5? ( !qt4 !wxwidgets )
wxwidgets? ( !qt4 !qt5 )
"

src_unpack() {
	git-r3_src_unpack
	if 	use hyphen; then
		unpack ${HYP_ARCH}
	fi
}

src_prepare() {
	# fix for amd64
	if use amd64; then
		sed -e 's/unsigned int/unsigned long/g' -i "${WORKDIR}/${P}/crengine/src/lvdocview.cpp" \
		|| die "patching lvdocview.cpp for amd64 failed"
	fi
eapply_user
}

src_configure() {
	CMAKE_USE_DIR="${WORKDIR}"/"${SRC_UNPACK}"/"${P}"
	CMAKE_BUILD_TYPE="Release"
	if use qt4; then
		local mycmakeargs=(-D GUI=QT)
	elif use qt5; then
		local mycmakeargs=(-D GUI=QT5)
	fi
	if use wxwidgets; then
		. "${ROOT}/var/lib/wxwidgets/current"
		if [ "${WXCONFIG}" = none ]; then
		die "The wxGTK profile should be selected!"
		fi
		local mycmakeargs=(-D GUI=WX)
	fi
	cmake-utils_src_configure
}

src_install() {
	cmake-utils_src_install
	if use hyphen; then
		cd "${WORKDIR}"
		insinto /usr/share/crengine
		find . -name "*hyphen*pdb" -exec \
			doins {} \;
	fi
	dosym ../fonts/corefonts /usr/share/crengine/fonts
	dodoc cr3wx/README
}