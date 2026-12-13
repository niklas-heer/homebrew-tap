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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.1.0/morrow-1.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "411dda5264cc3adf28e8f269b58a04add60c2ed5b11b0763d984ca2d7f6c2893"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.1.0/morrow-1.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "5ae60cd72f5b27215e63c1732bef084dd3f0154e9b0a9f6be5f16d366c3df89c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.1.0/morrow-1.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "000a69f85788097b6ea8c29ab96cfd314212e3c749a35452483f7fb6cb1e77bf"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.1.0/morrow-1.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "854e24b190420ae01e34589f4baa5a6adee5c0536e68d6434f81c177f1727e0b"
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
