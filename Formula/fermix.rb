# Starter Homebrew formula for fermix.
#
# This file lives in the fermix repo as a template. Publishing path:
# the release pipeline (see `.github/workflows/release.yml`) emits
# `releases.json` with the URL + sha256 for each binary; the bumper
# script `scripts/homebrew/bump.sh` (Stage 6) reads that manifest,
# rewrites the `url`/`sha256` lines below, and opens a PR against
# the `tezra-io/homebrew-fermix` tap repo. We do not publish a
# bottle in M4.8 — the binary is already statically linked, so the
# formula installs the released artifact verbatim.
#
# Manual install for testing (after a release exists):
#   brew install --build-from-source ./scripts/homebrew/fermix.rb
class Fermix < Formula
  desc "Elixir-native multi-agent AI platform"
  homepage "https://github.com/tezra-io/fermix"
  version "0.22.1"
  license "MIT"

  # The daemon shells out to cosign to verify every plugin's signature before
  # install; without it on PATH, plugin installs fail. Pull it in so brew users
  # have it. (bump.sh rewrites only version/url/sha256, so this line survives.)
  depends_on "cosign"

  # Bumper rewrites both blocks. Keep target strings in sync with
  # apps/fermix_core/lib/fermix/cli/upgrade/manifest.ex.
  on_macos do
    on_arm do
      url "https://github.com/tezra-io/fermix/releases/download/v0.22.1/fermix_macos_aarch64"
      sha256 "3420114631bb9e256e8f926c074c09d9e5c7f01b749b5a1c8605c07a080db9e9"
    end

    on_intel do
      url "https://github.com/tezra-io/fermix/releases/download/v0.22.1/fermix_macos_x86_64"
      sha256 "9aa0f14fb4e14ce8369b164266e1be4441a668eae06ec734447dea39966a62cf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tezra-io/fermix/releases/download/v0.22.1/fermix_linux_aarch64"
      sha256 "f89ba78973521f05988ed5c8eb995e618c339ca2b9b653e1fa3ab0dfecc512da"
    end

    on_intel do
      url "https://github.com/tezra-io/fermix/releases/download/v0.22.1/fermix_linux_x86_64"
      sha256 "e1a49176246cf272f1f988b4a35699cb2899ff95c41ef61c47f75cc9a3e90f00"
    end
  end

  def install
    bin.install Dir["fermix*"].first => "fermix"
  end

  def caveats
    <<~EOS
      To finish setup:
        fermix setup

      To install fermix as a launchd service:
        fermix service install

      To check daemon health:
        fermix doctor
    EOS
  end

  test do
    assert_match "fermix", shell_output("#{bin}/fermix version")
  end
end
