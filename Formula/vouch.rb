class Vouch < Formula
  desc "Preview of Touch ID approvals for sudo"
  homepage "https://github.com/hev/vouch/pull/1"
  url "https://github.com/hev/vouch/archive/39a64444118a8fdab9f5a989a6d35dc59a953ee3.tar.gz"
  version "0.5.1-pre.39a6444"
  sha256 "c11b3e8ca444439eadf82602fb4abb2086e9965160d96b5ddc005d63a900e4c9"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  def install
    # GitHub archives omit .git. Record the verified archive revision in the manifest.
    revision = File.basename(stable.url, ".tar.gz")
    inreplace "scripts/build-darwin-artifact", '$(git -C "$ROOT" rev-parse HEAD)', revision
    ENV["VOUCH_PLUGIN_INSTALL_NAME"] = opt_libexec/"vouch.dylib"
    ENV["VOUCH_PAM_INSTALL_NAME"] = opt_libexec/"libvouch_pam.dylib"
    system "scripts/build-darwin-artifact", "dist"

    prefix.install "dist/Vouch.app"
    libexec.install "dist/SHA256SUMS", "dist/manifest.json", *Dir["dist/*.dylib"]
    bin.install Dir["dist/*"]
  end

  def caveats
    <<~EOS
      Draft preview, ad hoc signed. Installation leaves sudo and PAM unchanged.
      Review the tap README before opting in with vouch-laptop-setup --local.
      Existing Oshioki users should plan migration first. Uninstalling this
      formula cannot undo system changes made by setup.
    EOS
  end

  test do
    assert_equal "vouch 0.5.1", shell_output("#{bin}/vouch --version").strip
    app = prefix/"Vouch.app"
    assert_equal "0.5.1", shell_output("plutil -extract CFBundleShortVersionString raw -o - #{app}/Contents/Info.plist").strip
    assert_equal File.basename(stable.url, ".tar.gz"), JSON.parse((libexec/"manifest.json").read)["revision"]
    %w[vouch vouch-agent vouch-server vouch-browser-relay install-vouch-hook vouch-laptop-setup
       vouch-phone-setup vouch-google-login-setup vouch-browser-service].each do |name|
      assert_predicate bin/name, :executable?
    end
    system "codesign", "--verify", "--deep", "--strict", app
    %w[vouch.dylib libvouch_pam.dylib].each do |plugin|
      system "codesign", "--verify", "--strict", libexec/plugin
    end
    (libexec/"SHA256SUMS").each_line do |line|
      digest, name = line.split
      file = [bin, libexec, prefix].map { |dir| dir/name }.find(&:file?)
      assert file, "Missing #{name}"
      assert_equal digest, file.sha256
    end
  end
end
