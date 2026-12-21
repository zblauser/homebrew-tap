class Hum < Formula
  desc "Terminal media player for local music, YouTube Music, and podcasts"
  homepage "https://github.com/zblauser/hum"
  version "0.1.11"
  license "MIT"

  head do
    url "https://github.com/zblauser/hum.git", branch: "main"
    depends_on "zig" => :build
  end

  depends_on "mpv"
  depends_on "yt-dlp"

  # Prebuilt: no Intel-mac zig bottle exists, and zig from source means LLVM from source.
  on_macos do
    url "https://github.com/zblauser/hum/releases/download/v0.1.11/hum-macos-universal.tar.gz"
    sha256 "ad75bf10337cdef097d265dde6e25e05f30cf1839b62315a4f41e0a2c4393bff"
  end

  on_linux do
    on_intel do
      url "https://github.com/zblauser/hum/releases/download/v0.1.11/hum-linux-x86_64.tar.gz"
      sha256 "ee74f748773449c3a2ad1b3142f25dd1d1d247568cbd5e7e413c3a0306d465b9"
    end
    on_arm do
      url "https://github.com/zblauser/hum/releases/download/v0.1.11/hum-linux-arm64.tar.gz"
      sha256 "fe5f4ad2b2805e6455279b90c3cfcbfafe10bdbf6ec663e006738a37652d9180"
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
