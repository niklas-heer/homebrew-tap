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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.0/morrow-1.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "eb2dc6d32687b82348a696daf77b118070791535eeafa2f4b0be9017c1f7d0e5"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.0/morrow-1.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "665126c927bfd4bb2bebf2406a36df5f3f5d03a18861f037974be7ed0d50bf66"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.0/morrow-1.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "48628f48c970e9da199ed9a4aa0676a82cd5d49fbbbea0b86cdb306000534040"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.5.0/morrow-1.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b202a286602c07937d0d72de9974e349970c632514d7121e4c36d618212b5553"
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
