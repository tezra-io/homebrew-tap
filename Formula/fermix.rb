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
  version "0.23.0"
  license "MIT"

  # The daemon shells out to cosign to verify every plugin's signature before
  # install; without it on PATH, plugin installs fail. Pull it in so brew users
  # have it. (bump.sh rewrites only version/url/sha256, so this line survives.)
  depends_on "cosign"

  # Bumper rewrites both blocks. Keep target strings in sync with
  # apps/fermix_core/lib/fermix/cli/upgrade/manifest.ex.
  on_macos do
    on_arm do
      url "https://github.com/tezra-io/fermix/releases/download/v0.23.0/fermix_macos_aarch64"
      sha256 "3b440c27ad8a3703b080f64c59422766cf50938bbd5be49130905b88cc038fad"
    end

    on_intel do
      url "https://github.com/tezra-io/fermix/releases/download/v0.23.0/fermix_macos_x86_64"
      sha256 "2ad1e83f23488c1c6949aa20ad948a68eb5be239f3af0cff44a298252ec655fa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tezra-io/fermix/releases/download/v0.23.0/fermix_linux_aarch64"
      sha256 "931b559e6e604dcffbd0d9d8d9639f16d5c5a193db2fd21244068c36b5b8e665"
    end

    on_intel do
      url "https://github.com/tezra-io/fermix/releases/download/v0.23.0/fermix_linux_x86_64"
      sha256 "859220f3bf4687182bf56d37e2c72e9ff6a667ee2a16beaeac0ea7930e5534e5"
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
