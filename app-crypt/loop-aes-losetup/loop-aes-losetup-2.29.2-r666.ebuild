# Copyright 1999-2017 Gentoo Foundation
# Distributed under the terms of the GNU General Public License v2

EAPI=6

inherit eutils toolchain-funcs libtool flag-o-matic

MY_PV=${PV/_/-}
MY_P=util-linux-${MY_PV}
vLoopAES=3.7k

KEYWORDS="~amd64 ~arm ~hppa ~ppc ~sparc ~x86"
SRC_URI="mirror://kernel/linux/utils/util-linux/v${PV:0:4}/${MY_P}.tar.xz
http://loop-aes.sourceforge.net/loop-AES/loop-AES-v${vLoopAES}.tar.bz2"

DESCRIPTION="Loop-AES losetup utility"
HOMEPAGE="https://www.kernel.org/pub/linux/utils/util-linux/"

LICENSE="GPL-2 LGPL-2.1 BSD-4 MIT public-domain"
SLOT="0"
IUSE="nls"

DEPEND="nls? ( sys-devel/gettext ) virtual/os-headers"

S=${WORKDIR}/${MY_P}

src_prepare() {
	epatch ${WORKDIR}/loop-AES-v${vLoopAES}/util-linux-${PV}.diff
	eapply_user
}

lfs_fallocate_test() {
	# Make sure we can use fallocate with LFS #300307
	cat <<-EOF > "${T}"/fallocate.${ABI}.c
		#define _GNU_SOURCE
		#include <fcntl.h>
		main() { return fallocate(0, 0, 0, 0); }
	EOF
	append-lfs-flags
	$(tc-getCC) ${CFLAGS} ${CPPFLAGS} ${LDFLAGS} "${T}"/fallocate.${ABI}.c -o /dev/null >/dev/null 2>&1 \
		|| export ac_cv_func_fallocate=no
	rm -f "${T}"/fallocate.${ABI}.c
}

src_configure() {
	lfs_fallocate_test
	# The scanf test in a run-time test which fails while cross-compiling.
	# Blindly assume a POSIX setup since we require libmount, and libmount
	# itself fails when the scanf test fails. #531856
	tc-is-cross-compiler && export scanf_cv_alloc_modifier=ms

	local myeconfargs=(
		$(use_enable nls)
		$(tc-has-tls || echo --disable-tls)
		--disable-all-programs
		--disable-pylibmount
		--enable-libsmartcols
		--enable-losetup
		--without-ncurses
		--without-udev
	)
	ECONF_SOURCE=${S} \
	econf "${myeconfargs[@]}"
}

src_install() {
   emake DESTDIR="${D}" install
   dosbin "${D}"/sbin/losetup
   rm -r "${D}"/{bin,usr}
}