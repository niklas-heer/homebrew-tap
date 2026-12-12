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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.0.0/morrow-1.0.0-aarch64-apple-darwin.tar.gz"
      sha256 "29c98ebd02be81eb56db97d684f0330511305a2160b2c28ad12a1899d9cd9f91"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.0.0/morrow-1.0.0-x86_64-apple-darwin.tar.gz"
      sha256 "e49ed7fa80772304e1d34391f9ed3b706d10fd730252ebd09abc63b9a45723f0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.0.0/morrow-1.0.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "dab1ab3161d0d0a2a4034b12a88bf48abb702e8da53094790ffbbc96826c129b"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.0.0/morrow-1.0.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "df929205b510f08e5db4e247f13482ddac6bce2ebb7da5225f27b5b5dd6be7bc"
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
