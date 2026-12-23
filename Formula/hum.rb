class Hum < Formula
  desc "Terminal media player for local music, YouTube Music, and podcasts"
  homepage "https://github.com/zblauser/hum"
  version "0.1.12"
  license "MIT"

  head do
    url "https://github.com/zblauser/hum.git", branch: "main"
    depends_on "zig" => :build
  end

  depends_on "mpv"
  depends_on "yt-dlp"

  # Prebuilt: no Intel-mac zig bottle exists, and zig from source means LLVM from source.
  on_macos do
    url "https://github.com/zblauser/hum/releases/download/v0.1.12/hum-macos-universal.tar.gz"
    sha256 "3df9baab72f704d9117926e5dac61314e1818fa03a34c39c40fa68d3d4d57bcc"
  end

  on_linux do
    on_intel do
      url "https://github.com/zblauser/hum/releases/download/v0.1.12/hum-linux-x86_64.tar.gz"
      sha256 "8645b266d54a256a532b2db98d6d9f6cbacc99b6d21704c5e3f73928478d267d"
    end
    on_arm do
      url "https://github.com/zblauser/hum/releases/download/v0.1.12/hum-linux-arm64.tar.gz"
      sha256 "ef46e4283f92b2f4815b8f411ac8e79ceddba34e955921c67e97b0c174b684fe"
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
