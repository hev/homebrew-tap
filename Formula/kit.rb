# Compatibility formula for existing hev/tap/kit installations.
class Kit < Formula
  desc "Compatibility package for hev"
  homepage "https://hevkit.com"
  url "https://github.com/hev/kit/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "97ceef3e11de51950584c0d3e6e5bc3c09fcfad4d91272ae2cf260b53c584498"
  license "Apache-2.0"

  depends_on "hev/tap/hev"

  def install
    (pkgshare/"README").write "kit has moved to hev; use hev up.\n"
  end

  test do
    # Use Formula[] for compatibility with older Homebrew releases.
    hev = Formula["hev/tap/hev"]
    assert_equal version.to_s, hev.version.to_s
    assert_equal version.to_s, shell_output("#{hev.opt_bin}/hev --version").strip
  end
end
