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
  version "0.21.0"
  license "MIT"

  # The daemon shells out to cosign to verify every plugin's signature before
  # install; without it on PATH, plugin installs fail. Pull it in so brew users
  # have it. (bump.sh rewrites only version/url/sha256, so this line survives.)
  depends_on "cosign"

  # Bumper rewrites both blocks. Keep target strings in sync with
  # apps/fermix_core/lib/fermix/cli/upgrade/manifest.ex.
  on_macos do
    on_arm do
      url "https://github.com/tezra-io/fermix/releases/download/v0.21.0/fermix_macos_aarch64"
      sha256 "9ffb114f9a96038207d6ccfea31fbde71076dfe9b8c63bbf7668711e35f164cb"
    end

    on_intel do
      url "https://github.com/tezra-io/fermix/releases/download/v0.21.0/fermix_macos_x86_64"
      sha256 "312a4761fb489414bf74de1437f7f13c27d3509c3c2c068d17bdfc787aa93853"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tezra-io/fermix/releases/download/v0.21.0/fermix_linux_aarch64"
      sha256 "a58c6b24bb511b69e7fe6a90e9e1748e0e6dcc7c47c94b4051e6a9cd073fffa0"
    end

    on_intel do
      url "https://github.com/tezra-io/fermix/releases/download/v0.21.0/fermix_linux_x86_64"
      sha256 "f70ffdda92ad441b844a58ea3402187f29e28ff868195a7de59481f32cae64ee"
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
