# Homebrew formula for bsi. Kept in sync with:
# https://github.com/DawidAdamski/bullshitinstallation/blob/main/packaging/homebrew/bsi.rb
#
# Installs a prebuilt binary from the GitHub release — no build
# dependencies. `brew install --HEAD bsi` builds from source instead.

class Bsi < Formula
  desc "Review and verify install scripts instead of piping them into a shell"
  homepage "https://github.com/DawidAdamski/bullshitinstallation"
  version "0.1.0"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/DawidAdamski/bullshitinstallation/releases/download/v0.1.0/bsi-aarch64-apple-darwin.tar.gz"
      sha256 "568a9ce5e0af758479900c458d27dfa3ef3b991d8246b3c2bcd386305ca2fa2f"
    end
    on_intel do
      url "https://github.com/DawidAdamski/bullshitinstallation/releases/download/v0.1.0/bsi-x86_64-apple-darwin.tar.gz"
      sha256 "4e59aae513c63804b09fff91d7e2d8f5ed66fb0874215d6484a202d99de3cbfc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/DawidAdamski/bullshitinstallation/releases/download/v0.1.0/bsi-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ce1f28b3712a5f43b8e05ce5d133d1e6a674fad307ed0755822e5f87c726073f"
    end
    on_intel do
      url "https://github.com/DawidAdamski/bullshitinstallation/releases/download/v0.1.0/bsi-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "de921a7a942ecda6fb2d7389e77baad0df24441cc83fbc38fdb99010104608ff"
    end
  end

  head do
    url "https://github.com/DawidAdamski/bullshitinstallation.git", branch: "main"
    depends_on "rust" => :build
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "bsi"
    end
  end

  test do
    assert_match "bsi #{version}", shell_output("#{bin}/bsi --version")

    # Every assertion below is deliberately offline: Homebrew's test sandbox
    # has no network, and a formula test that needs one is a flaky formula.

    # A one-liner with no URL in it is rejected rather than guessed at.
    output = shell_output("#{bin}/bsi run 'make install' 2>&1", 1)
    assert_match "no http(s) URL found", output

    # Cleartext transport is refused before any request is made.
    output = shell_output("#{bin}/bsi audit --url http://example.com/i.sh 2>&1", 1)
    assert_match "refusing to fetch over plain http", output

    # An obfuscated command line is refused outright.
    output = shell_output("#{bin}/bsi audit 'powershell -enc aQBlAHgA' 2>&1", 1)
    assert_match "EncodedCommand", output

    # The trust store resolves somewhere writable and is honoured via BSI_HOME.
    ENV["BSI_HOME"] = testpath/"store"
    assert_match "trust.toml", shell_output("#{bin}/bsi trust path")
  end
end
