# The recipes of Aludel

A repository of ebuilds for [Aludel](https://github.com/aludel-linux/aludel) and for Gentoo. Its name inside is `alembique`.

    repo alembique https://github.com/aludel-linux/overlay.git priority=10        # in system.conf of alm
    # or in /etc/portage/repos.conf: [alembique], location, sync-type = git, sync-uri

| Recipe | What |
|---|---|
| `sys-apps/alembique`, `virtual/package-manager`, `app-admin/perl-cleaner` | the package manager, and what lets a system be without Portage |
| `sys-apps/s6-openrc-init`, `sys-apps/aludel-release` | s6 as process 1 with OpenRC behind it; the name and the sign |
| `sys-boot/dybbuk`, `sys-boot/limine-bin` | boot menus |
| `gui-apps/zoria`, `gui-apps/zoria-login`, `x11-libs/qmltermwidget` | the desktop ZORIA |
| `sys-apps/other-coreutils`, `sys-apps/chimerautils`, `dev-libs/libxo` | coreutils of FreeBSD, in Rust, of busybox or toybox, for users; GNU's stay for root and for building |
| `sys-libs/musl`, `sys-libs/gcompat`, `sys-libs/libnvcompat` | experimental: musl with mimalloc and for programs built for glibc, see [musl-patches](https://github.com/aludel-linux/musl-patches) |

The sources of `alembique`, `dybbuk` and the patches for musl are the releases of their repositories; every file has its
checksum here.

GPL-2 (`LICENSE`), some of it from Gentoo's repository. What the recipes build keeps the licence of its authors.
