class Hum < Formula
  desc "Terminal media player for local music, YouTube Music, and podcasts"
  homepage "https://github.com/zblauser/hum"
  version "0.1.9"
  license "MIT"

  head do
    url "https://github.com/zblauser/hum.git", branch: "main"
    depends_on "zig" => :build
  end

  depends_on "mpv"
  depends_on "yt-dlp"

  # Prebuilt: no Intel-mac zig bottle exists, and zig from source means LLVM from source.
  on_macos do
    url "https://github.com/zblauser/hum/releases/download/v0.1.9/hum-macos-universal.tar.gz"
    sha256 "e2f4a561bdd4e39f4475b7a4f25d75edeeb55558ddc0b7dad6a6354155aee229"
  end

  on_linux do
    on_intel do
      url "https://github.com/zblauser/hum/releases/download/v0.1.9/hum-linux-x86_64.tar.gz"
      sha256 "26c96cc8912c630b2db7e2c8f0b3075cc275b15ffc036ae6aa5003cdba0e8ffb"
    end
    on_arm do
      url "https://github.com/zblauser/hum/releases/download/v0.1.9/hum-linux-arm64.tar.gz"
      sha256 "77c055be4224b10e972b4ed9cc4a4663268235711a5df099316336f0cb379094"
    end
  end

  def install
    if build.head?
      system "zig", "build",
             "--prefix", prefix,
             "--global-cache-dir", buildpath/".zig-global",
             "-Doptimize=ReleaseSafe",
             "-Dmpv-prefix=#{Formula["mpv"].opt_prefix}"
    else
      bin.install "hum"
      # brew's mpv links brew's glibc; the binary must load through brew's ld.so to use it
      ld_so = HOMEBREW_PREFIX/"lib/ld.so"
      (bin/"hum").patch!(interpreter: ld_so.to_s) if OS.linux? && ld_so.exist?
    end
  end

  test do
    assert_match "hum #{version}", shell_output("#{bin}/hum --version")
  end
end
