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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.1/morrow-1.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "7c226b0c5877f547f9567d54c604afc0f4d9a5ecb1a739c0d2360dc81e145839"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.1/morrow-1.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "0e93662f396102282f5afb3f4d1e0b6ce4f5309169c5e04d71888aae03a8e558"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.1/morrow-1.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a64975d160877f9a7f893322cb70482bacd5399c31354a14b84d7419a4e00636"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.1/morrow-1.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "01871ba8ba79e22cef07aeac2d18ec4cc94a53646f533e9ca1cd0826d6b4a96b"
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
