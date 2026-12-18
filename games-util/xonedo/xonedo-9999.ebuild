# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 linux-mod-r1

DESCRIPTION="Linux kernel driver for Xbox Wireless Adapter (retains xpad compatibility)"
HOMEPAGE="https://github.com/OpenGamingCollective/xonedo"
EGIT_REPO_URI="https://github.com"

# Полный прямой URL архива прошивки (PID 02fe) с сервера Microsoft Update
FW_02FE_URI="http://download.windowsupdate.com/c/msdownload/update/driver/drvs/2017/07/1cd6a87c-623f-4407-a52d-c31be49e925c_e19f60808bdcbfbd3c3df6be3e71ffc52e43261e.cab"

SRC_URI="
	${FW_02FE_URI} -> xone_dongle_02fe.cab
"

LICENSE="GPL-2+ MS-TOU"
SLOT="0"
KEYWORDS=""

# Запрещаем Portage искать проприетарный CAB на зеркалах Gentoo
RESTRICT="mirror"

BDEPEND="
	app-arch/libarchive
"

CONFIG_CHECK="
	~INPUT_FF_MEMLESS
	~SND_USB
	~USB
"

src_unpack() {
	git-r3_src_unpack

	mkdir -p "${WORKDIR}/fw" || die
	bsdtar -xf "${DISTDIR}/xone_dongle_02fe.cab" -C "${WORKDIR}/fw" FW_ACC_00U.bin || die
	mv "${WORKDIR}/fw/FW_ACC_00U.bin" "${WORKDIR}/fw/xone_dongle_02fe.bin" || die
}

src_compile() {
	local modlist=(
		xone-gip=drivers/input/joystick
		xone-gip-gamepad=drivers/input/joystick
		xone-gip-headset=drivers/input/joystick
		xone-gip-chatpad=drivers/input/joystick
		xone-gip-madcatz-strat=drivers/input/joystick
		xone-gip-madcatz-glam=drivers/input/joystick
		xone-gip-pdp-jaguar=drivers/input/joystick
		xone-dongle=drivers/input/joystick
	)
	local modargs=(
		KDIR="${KV_OUT_DIR}"
	)

	linux-mod-r1_src_compile
}

src_install() {
	linux-mod-r1_src_install

	insinto /etc/modprobe.d
	newins install/modprobe.conf xonedo.conf

	insinto /lib/firmware
	doins "${WORKDIR}/fw/xone_dongle_02fe.bin"
	dosym xone_dongle_02fe.bin /lib/firmware/xow_dongle.bin

	einstalldocs
}

pkg_postinst() {
	linux-mod-r1_pkg_postinst
	elog "Чтобы загрузить модуль без перезагрузки, выполните:"
	elog "  modprobe xone-dongle"
}

