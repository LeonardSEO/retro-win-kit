#!/usr/bin/env bash

rwk_configure_gpu() {
  local preference="${RETROWINKIT_GPU:-auto}" adapters=0
  [[ "$preference" != integrated ]] || return 0

  if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __VK_LAYER_NV_optimus=NVIDIA_only
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
    return 0
  fi

  if command -v lspci >/dev/null 2>&1; then
    adapters="$(LC_ALL=C lspci 2>/dev/null | grep -Eic 'VGA|3D controller|Display controller' || true)"
  fi
  if [[ "$preference" == discrete || "$adapters" -gt 1 ]]; then
    export DRI_PRIME=1
  fi
}
