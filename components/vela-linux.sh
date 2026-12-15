#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FALINUX Co., Ltd.
# vela-linux — kernel Image with the built-in Keystone driver. Source: vela-linux/README.md "Building"
# Outputs: <out>/Image (-kernel in q-vela Launch)
#
# The Keystone driver moved in-tree (linux/drivers/misc/keystone/) and
# CONFIG_KEYSTONE_ENCLAVE=y is in the riscv defconfig, so a plain defconfig
# build links it into the kernel and /dev/keystone_enclave exists at boot --
# there is no longer a separate linux-keystone-driver/ module to insmod.
# shellcheck source=components/lib.sh
source "$(dirname "$0")/lib.sh"

deps() {
  echo build-essential flex bison bc libssl-dev libelf-dev gcc-riscv64-linux-gnu
}

build() {
  local src=$1 out=$2
  local kmake=(make -C "$src/linux" ARCH=riscv CROSS_COMPILE="$CROSS_COMPILE")

  "${kmake[@]}" defconfig
  # The built-in driver depends on the defconfig carrying CONFIG_KEYSTONE_ENCLAVE=y.
  grep -q '^CONFIG_KEYSTONE_ENCLAVE=y' "$src/linux/.config" \
    || die "CONFIG_KEYSTONE_ENCLAVE=y missing from the kernel config"
  "${kmake[@]}" -j"$JOBS" Image

  cp "$src/linux/arch/riscv/boot/Image" "$out/"
}

main "$@"
