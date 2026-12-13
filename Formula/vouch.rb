class Vouch < Formula
  desc "Touch ID approvals for sudo"
  homepage "https://github.com/hev/vouch"
  url "https://github.com/hev/vouch/releases/download/v0.6.0/vouch-macos-arm64-0.6.0.tar.gz"
  version "0.6.0"
  sha256 "efd96f117b54ecea8427c6bfbd671f53f2d938d1399191059160fe7ddec51547"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on arch: :arm64
  depends_on :macos

  def install
    prefix.install "Vouch.app"
    libexec.install "SHA256SUMS", "manifest.json"
    plugins = %w[vouch.dylib libvouch_pam.dylib]
    if HOMEBREW_PREFIX.to_s == "/opt/homebrew"
      libexec.install plugins
    else
      # Homebrew rewrites dylib IDs to the local opt path after install.
      # Keep these signed, checksum-pinned plugins intact through that step.
      system "/usr/bin/tar", "-czf", libexec/"plugins.tar.gz", *plugins
    end
    bin.install %w[vouch vouch-agent vouch-server vouch-browser-relay install-vouch-hook vouch-laptop-setup
                   vouch-phone-setup vouch-google-login-setup vouch-browser-service]
  end

  def post_install
    archive = libexec/"plugins.tar.gz"
    return unless archive.exist?

    system "/usr/bin/tar", "-xzf", archive, "-C", libexec
    archive.unlink
  end

  def caveats
    <<~EOS
      Ad hoc signed. Installation leaves sudo and PAM unchanged.
      Review the tap README before opting in with vouch-laptop-setup --local.
      Existing Oshioki users should plan migration first. Uninstalling this
      formula cannot undo system changes made by setup.
    EOS
  end

  test do
    assert_equal "vouch #{version}", shell_output("#{bin}/vouch --version").strip
    app = prefix/"Vouch.app"
    assert_equal version.to_s, shell_output("plutil -extract CFBundleShortVersionString raw -o - #{app}/Contents/Info.plist").strip
    manifest = JSON.parse((libexec/"manifest.json").read)
    assert_equal version.to_s, manifest["version"]
    assert_equal "aarch64-apple-darwin", manifest["target"]
    assert_equal "13d56665f8c01c09cb2e2b42088e9788b4c8b3b9", manifest["revision"]
    %w[vouch vouch-agent vouch-server vouch-browser-relay install-vouch-hook vouch-laptop-setup
       vouch-phone-setup vouch-google-login-setup vouch-browser-service].each do |name|
      assert_predicate bin/name, :executable?
    end
    system "codesign", "--verify", "--deep", "--strict", app
    %w[vouch.dylib libvouch_pam.dylib].each do |plugin|
      system "codesign", "--verify", "--strict", libexec/plugin
      assert_equal "/opt/homebrew/opt/vouch/libexec/#{plugin}", shell_output("otool -D #{libexec/plugin}").lines.last.strip
    end
    (libexec/"SHA256SUMS").each_line do |line|
      digest, name = line.split
      file = [bin, libexec, prefix].map { |dir| dir/name }.find(&:file?)
      assert file, "Missing #{name}"
      assert_equal digest, file.sha256
    end
  end
end
