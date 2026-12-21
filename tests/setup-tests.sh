#!/bin/sh
# Copyright (c) 2015-2019 Contributors as noted in the AUTHORS file
#
# This file is part of Solo5, a sandboxed execution environment.
#
# Permission to use, copy, modify, and/or distribute this software
# for any purpose with or without fee is hereby granted, provided
# that the above copyright notice and this permission notice appear
# in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL
# WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED
# WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE
# AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR
# CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS
# OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT,
# NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN
# CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

#
# Set up test environment.
#
# Convention is:
#
# tap interface named 'tap100', host address of 192.0.2.1/24.
# tap interface named 'tap101', host address of 198.51.100.1/24.
# tap interface named 'tap102', host address of 203.0.113.1/24, MTU 9000.
#

if [ $(id -u) -ne 0 ]; then
    echo "$0: must be root" 1>&2
    exit 1
fi

case `uname -s` in
Linux)
    set -xe
    ip tuntap add tap100 mode tap
    ip addr add 192.0.2.1/24 dev tap100
    ip link set dev tap100 up
    ip tuntap add tap101 mode tap
    ip addr add 198.51.100.1/24 dev tap101
    ip link set dev tap101 up
    ip tuntap add tap102 mode tap
    ip link set dev tap102 up mtu 9000
    ;;
FreeBSD)
    kldload vmm
    kldload if_tap
    kldload nmdm
    sysctl -w net.link.tap.up_on_open=1
    ifconfig tap100 create 192.0.2.1/24 link0 up
    ifconfig tap101 create 198.51.100.1/24 link0 up
    ifconfig tap102 create 203.0.113.1/24 link0 up mtu 9000
    ;;
DragonFly)
    [ -c /dev/nvmm ] || kldload nvmm
    sysctl -w net.link.tap.up_on_open=1
    ifconfig tap100 create 192.0.2.1/24 link0 up
    ifconfig tap101 create 198.51.100.1/24 link0 up
    ifconfig tap102 create 203.0.113.1/24 link0 up mtu 9000
    ;;
NetBSD)
    modload nvmm
    nvmmctl identify
    ifconfig tap100 create 192.0.2.1 netmask 255.255.255.0 link0 up
    ifconfig tap101 create 198.51.100.1 netmask 255.255.255.0 link0 up
    ifconfig tap102 create 203.0.113.1 netmask 255.255.255.0 link0 up mtu 9000
    ;;
OpenBSD)
    (
         cd /dev
         ./MAKEDEV tap100
         ./MAKEDEV tap101
         ./MAKEDEV tap102
    )
    ifconfig tap100 inet 192.0.2.1 netmask 255.255.255.0
    ifconfig tap101 inet 198.51.100.1 netmask 255.255.255.0
    ifconfig tap102 inet 203.0.113.1 netmask 255.255.255.0 mtu 9000
    ;;
*)
    echo "Unsupported OS"
    exit 1
    ;;
esac
