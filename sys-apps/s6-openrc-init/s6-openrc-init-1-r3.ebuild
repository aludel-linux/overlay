EAPI=8

DESCRIPTION="s6 as process 1, OpenRC as the service manager on top of it"
HOMEPAGE="https://www.skarnet.org/software/s6-linux-init/ https://github.com/OpenRC/openrc"
S="${WORKDIR}"

LICENSE="ISC"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	sys-apps/openrc[-sysvinit(-),-sysv-utils(-)]
	sys-apps/s6-linux-init[sysv-utils(+)]
	sys-apps/util-linux
"
BDEPEND="sys-apps/s6-linux-init"

src_prepare() {
	default
	mkdir skel || die
	# Stage 2: once, when s6-svscan runs as process 1. No "-e": whatever fails, there has to be a login at the end.
	cat > skel/rc.init <<-'EOF' || die
		#!/bin/sh
		rl="$1"
		exec >/dev/console 2>&1
		/sbin/openrc sysinit
		/sbin/openrc boot
		/etc/s6-linux-init/current/scripts/runlevel "${rl:-default}"
		# a serial console, if the kernel was told about one
		for a in $(cat /proc/cmdline); do case $a in console=ttyS*)
			t=${a#console=}; t=${t%%,*}
			[ -e "/run/service/getty-$t" ] || {
				cp -R /etc/s6-linux-init/getty "/run/service/.getty-$t" && mv "/run/service/.getty-$t" "/run/service/getty-$t"
				s6-svscanctl -a /run/service
			} ;;
		esac; done
		for g in /run/service/getty-*; do s6-svc -u "$g"; done
	EOF
	cat > skel/runlevel <<-'EOF' || die
		#!/bin/sh -e
		test "$#" -gt 0 || { echo 'runlevel: fatal: too few arguments' 1>&2 ; exit 100 ; }
		exec /sbin/openrc "$1"
	EOF
	# s6-linux-init ends the processes and unmounts the disks itself, after this. The two services of OpenRC that do the
	# same would take the supervisor away from under it; an update of OpenRC brings their links back.
	cat > skel/rc.shutdown <<-'EOF' || die
		#!/bin/sh
		exec >/dev/console 2>&1
		rm -f /etc/runlevels/shutdown/killprocs /etc/runlevels/shutdown/mount-ro
		exec /sbin/openrc shutdown
	EOF
	printf '#!/bin/sh -e\n' > skel/rc.shutdown.final || die
	# For a container: its own terminal, no gettys, and "podman stop" ends the services in order.
	# There may be no /dev/console: without the line that writes to it, everything goes where the container's output goes.
	mkdir skel-container || die
	cp skel/{runlevel,rc.shutdown,rc.shutdown.final} skel-container/ || die
	sed -i '/dev.console/d' skel-container/rc.shutdown || die
	cat > skel-container/rc.init <<-'EOF' || die
		#!/bin/sh
		rl="$1"; shift
		# OpenRC knows a container by this file, which the fresh /run has covered; it leaves out what only a machine needs
		[ -e /.dockerenv ] || [ -e /run/.containerenv ] || : > /run/.containerenv
		/sbin/openrc sysinit
		/sbin/openrc boot
		/sbin/openrc "${rl:-default}"
		# with a command it is run and its result is that of the container; without one the services go on
		if test -n "$*"; then "$@"; echo $? > /run/s6-linux-init-container-results/exitcode; halt; fi
	EOF
	mkdir getty || die
	# No setsid here: s6 gives it a session already, and setsid would then fork, so that s6 starts one after the other.
	cat > getty/run <<-'EOF' || die
		#!/bin/sh
		tty=${PWD##*/getty-}
		speed=; case $tty in ttyS*) speed=115200 ;; esac
		exec /sbin/agetty $(cat /etc/s6-linux-init/agetty-options 2>/dev/null) $speed "$tty" "${TERM:-linux}"
	EOF
	chmod +x getty/run skel*/* || die
}

src_compile() {
	local p=/usr/bin:/usr/sbin:/bin:/sbin
	s6-linux-init-maker -c /etc/s6-linux-init/current -1 -p "${p}" -s /run/kernel_env -f "${S}/skel" current || die
	s6-linux-init-maker -c /etc/s6-linux-init/container -C -1 -p "${p}" -f "${S}/skel-container" container || die
	local t
	for t in 1 2 3 4 5 6; do
		cp -r getty "current/run-image/service/getty-tty${t}" || die
		touch "current/run-image/service/getty-tty${t}/down" || die # started when the services are
	done
}

src_install() {
	dodir /etc/s6-linux-init
	cp -a current container getty "${ED}"/etc/s6-linux-init/ || die
	keepdir /etc/s6-linux-init/{current,container}/env
	# Programs rather than settings: a new version has to arrive. Settings go to agetty-options.
	newenvd - 50s6-openrc-init <<-'EOF'
		CONFIG_PROTECT_MASK="/etc/s6-linux-init/current /etc/s6-linux-init/container /etc/s6-linux-init/getty"
	EOF
	# not through /sbin: that is a link itself, and one from there with ".." would lead nowhere
	dosym -r /etc/s6-linux-init/current/bin/init /usr/bin/init
}

pkg_postinst() {
	rm -f "${EROOT}"/etc/runlevels/shutdown/{killprocs,mount-ro}
}
