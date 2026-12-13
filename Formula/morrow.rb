class Morrow < Formula
  desc "Tiny, statically typed, deterministic, sandboxed embeddable language"
  homepage "https://morrow-lang.org"
  license "MIT"

  head do
    url "https://github.com/morrow-lang/morrow.git", branch: "main"

    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.2.0/morrow-1.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "3a8d1dabfcd87a4c6d8e8cb6cd61bd38443541a1d941babdd9bd5453186d9207"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.2.0/morrow-1.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "d3fd3158fbaa35e347c798aaa571ef3c321ad4b4d40bd071834ec7134e8b34e1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.2.0/morrow-1.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "90f17160471872feaa318056fff8dfbcf30f819ead894e17b36cda9056db118c"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.2.0/morrow-1.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "73f4b23e23f8d736814dd848b2e60cf186b64aeed0566717b7541c55fbc09ccf"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/morrow-cli")
      system "cargo", "rustc", "--release", "--locked", "-p", "morrow-ffi", "--lib"
      include.install "c/include/morrow.h", "cpp/include/morrow.hpp"
      lib.install "target/release/libmorrow_ffi.a"
      lib.install "target/release/#{shared_library("libmorrow_ffi")}"
      (pkgshare/"std").install Dir["crates/morrow-std/std/*.mr"]
    else
      bin.install "bin/morrow"
      include.install Dir["include/*"]
      lib.install Dir["lib/*"]
      (pkgshare/"std").install Dir["std/*.mr"]
    end
  end

  def caveats
    return unless OS.linux?

    <<~EOS
      The Linux release binaries require host glibc 2.39 or newer.
    EOS
  end

  test do
    expected = build.head? ? "morrow " : "morrow #{version}"
    assert_match expected, shell_output("#{bin}/morrow --version")
    assert_equal "3", shell_output("#{bin}/morrow run -e '1 + 2'").strip
    assert_path_exists include/"morrow.h"
    assert_path_exists pkgshare/"std/math.mr"
  end
end
