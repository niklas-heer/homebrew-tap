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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.6.0/morrow-1.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "42e200cb86ba8242ac6e315d731b8f467446da00a0cbda9da1a423b1b0c08434"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.6.0/morrow-1.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "0aeab78331ddaddee0b2476a6f0985a2490270561aca560737cbf7c77d741e02"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.6.0/morrow-1.6.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e195bc6b48bc04db7d500d7f2fb47ee874149f98c3dbc9d2138a3d8b2d2ffe25"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.6.0/morrow-1.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a473a0d80c779708072535763814212f7e5a4875ce95da23b67aef1c2f62bf55"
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
