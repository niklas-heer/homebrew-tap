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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.1/morrow-1.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "82be5357531e8543269d0bdf52979443b39027190bcb6b767c671da9cf9d63f3"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.1/morrow-1.5.1-x86_64-apple-darwin.tar.gz"
      sha256 "4ea924abd5d9b8a06be402d81b8c94ff15fb81afd9e436ae34b44d605375d5a8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.1/morrow-1.5.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "af45822f01be08ff7b2815f4df902c55275e4309caff1dcf4cef43cbe086628a"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.1/morrow-1.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9224a227fcdd29e36fdccff4f69a3daf4f18606686d02e98e876380d2eee9156"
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
