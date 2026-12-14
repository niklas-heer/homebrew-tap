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
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.0/morrow-1.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "a38d1542b216462e64bc23e453722a7a18e26c48e063f98da6bf3b3b05476bce"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.0/morrow-1.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "756f3b03535ba6eef049a79128026c5f5da2d854a4ed662db9947985676dcef3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.0/morrow-1.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "98d1707beb011d27fe5195507e22ca907d10e8cd2a432875fc34ea104014e3e9"
    end

    on_intel do
      url "https://github.com/morrow-lang/morrow/releases/download/v1.4.0/morrow-1.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "12410973b4e38045c3591510dd671d37616e9356b43997ba98a03b0a679f0734"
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
