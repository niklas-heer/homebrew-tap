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
      url "https://github.com/morrow-lang/morrow/releases/download/v0.13.0/morrow-0.13.0-aarch64-apple-darwin.tar.gz"
      sha256 "9f6dcfffce245f90926d1c1ca7a784b9998763ba75e9284960ac3012ef5bb53a"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.13.0/morrow-0.13.0-x86_64-apple-darwin.tar.gz"
      sha256 "b3051feafb64462b966d7df5ce9708408000b56cce7099720d07118c351268a5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.13.0/morrow-0.13.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2a2adb7c7252660d844e76b9e70bf1f5b490caed8ce2b9d48a79243e7fccf478"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.13.0/morrow-0.13.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5afb09bcc053825a21197bb12e99ab6428eace9c634f768431a4810b52475257"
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
