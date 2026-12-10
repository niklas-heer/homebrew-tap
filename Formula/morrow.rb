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
      url "https://github.com/morrow-lang/morrow/releases/download/v0.9.0/morrow-0.9.0-aarch64-apple-darwin.tar.gz"
      sha256 "60795bf84fc2568f074e6878de7d705fa44be9fb20d2e276cfb1d2c9c0506e35"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.9.0/morrow-0.9.0-x86_64-apple-darwin.tar.gz"
      sha256 "1f0064ff25fb5b9aabbc8efb3d99868d0e0f4756106a96a306581339a8140d56"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.9.0/morrow-0.9.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3ae17518399b4785106b35c324c2d4be604e20119c3428b9c48d1fdf4b6d72fd"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.9.0/morrow-0.9.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a2dabceda78cb89fd2aa051a7a9ad0d5f09bf0c3fbcb7fcf965676e8d54c5be2"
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
