# Local LLM inference (Qwen & friends) via llama.cpp with CUDA.
#
# Deliberately does NOT repeat settings that live elsewhere in this config:
#   nixpkgs.config.allowUnfree        -> configuration.nix
#   hardware.graphics.enable          -> configuration.nix
#   services.xserver.videoDrivers,
#   hardware.nvidia.open, nvidia-container-toolkit
#                                    -> modules/nvidia.nix
#   programs.nix-ld                  -> configuration.nix
#   uv, nvtopPackages.full           -> home.nix
#
# Only imported when enableNvidia = true (see configuration.nix), so the
# CUDA-enabled llama.cpp and its toolchain never land on the intel host.
{ config, pkgs, lib, inputs, ... }:

{
  # Prebuilt CUDA artifacts, so nix doesn't compile the CUDA toolchain
  # locally (which takes hours). Keys are the ones published by the caches:
  #   https://cache.nixos-cuda.org (harmonia instance)
  #   https://cuda-maintainers.cachix.org (recommended by ggml-org/llama.cpp's flake)
  nix.settings = {
    extra-substituters = [
      "https://cache.nixos-cuda.org"
      "https://cuda-maintainers.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MB8oNan9M="
      "cuda-maintainers.cachix.org-1:0dq3bujKpuEPMCX6U4WylrUDZ9JyUG0VpVZa7CNfq5E="
    ];
  };

  environment.systemPackages = with pkgs; [
    # CUDA build from the upstream flake (llama-cli, llama-server,
    # llama-quantize, ...). The flake instantiates its own nixpkgs with
    # cudaSupport and already accepts the CUDA EULA, so no extra config here.
    inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda
    # `hf` CLI for downloading GGUFs, e.g:
    #   hf download Qwen/Qwen3-4B-Instruct-2507-GGUF --include "*Q4_K_M*" --local-dir ~/models
    python3Packages.huggingface-hub
  ];
}
