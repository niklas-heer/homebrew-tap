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
      url "https://github.com/morrow-lang/morrow/releases/download/v0.6.0/morrow-0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "af5f9d3ad842d6f50a97c286f5b97f5f1d32caa5181b7ef533daf3959ded7b9b"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.6.0/morrow-0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "bb5a950f75c77055916e49bc861967508d96222a8420a01081b5e3dd1751bce9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.6.0/morrow-0.6.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2447cc6a1fd20c20b70daf341ca9e17de02ff8c1bc5ec10ea97dcdaf32c76809"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v0.6.0/morrow-0.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "43c15147f04f3aa9efd17098b70ce43bb152d3fba887d3eb0160a2cd9a3dd816"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/morrow-cli")
      include.install "c/include/morrow.h", "cpp/include/morrow.hpp"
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
    assert_predicate include/"morrow.h", :exist?
    assert_predicate pkgshare/"std/math.mr", :exist?
  end
end
