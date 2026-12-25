# SPDX-FileCopyrightText: 2026 Andrii Co.
# SPDX-License-Identifier: PolyForm-Small-Business-1.0.0

# Rattle, from segments.rs. On x86-64 Linux: the release bundle. On macOS: commands that run Rattle in
# segments.rs's Ubuntu image under Docker, since Rattle builds and proves only on x86-64 Linux.
class Rattle < Formula
  desc "Rust-like language whose compiler proves programs correct (segments.rs build)"
  homepage "https://segments.rs"
  version "2026.12.25"
  license "Apache-2.0"

  on_macos do
    url "https://dist.segments.rs/2026.12.25/rattle-mac-2026.12.25.tar.gz"
    sha256 "59453eb1b1ca2ef5c970d7ffb12052abd58cd9c5055ec3750e15c8c22dc27906"
  end

  # Not in an on_intel block: Arm Linux would then have no url, and Homebrew calls such a formula invalid.
  on_linux do
    depends_on arch: :x86_64
    url "https://dist.segments.rs/2026.12.25/rattle-2026.12.25-x86_64-linux.tar.gz"
    sha256 "ddb4904d9c303cb4b063138ec6f18a9054734b6d37b5042fe27b35add4587abe"
  end

  def install
    # seg is in no release up to 2026.12.25.
    added = (version > "2026.12.25") ? ["seg"] : []
    if OS.mac?
      bin.install "rattle"
      (%w[rattle-new rattle-try rattlings rattle-script rattle-script-signed rattle-bazel rattle-shell
          rattle-docker-clean] + added).each do |b|
        bin.install_symlink "rattle" => b
      end
    else
      libexec.install Dir["*"]
      (%w[rattle antt antt-core rattle-new rattle-try rattlings rattle-script rattle-script-signed] + added).each do |b|
        bin.install_symlink libexec/"bin"/b
      end
      # Bazel 9.3.1 under its own name, so it never shadows a bazel or Bazelisk you have.
      bin.install_symlink libexec/"bin/bazel" => "rattle-bazel"
    end
  end

  def caveats
    if OS.mac?
      <<~EOS
        Rattle builds and proves only on x86-64 Linux, so on macOS these commands run it in Docker
        (Docker Desktop, OrbStack or Colima), in the current folder. The first one fetches the image
        dist.segments.rs/rattle:2026.12.25: pulled from dist.segments.rs by the digest the release signed, or
        built from https://segments.rs/docker/ubuntu. Give Docker 16 GiB of memory.

          rattle-new hello && cd hello && rattle-bazel run :hello

        brew uninstall rattle leaves the image (about 10 GB in Docker), Bazel's cache, the volume
        rattle-bazel, and rattle-script's cache, the volume rattle-script. Run rattle-docker-clean first to
        remove them, or afterwards:

          docker image rm dist.segments.rs/rattle:2026.12.25 && docker volume rm rattle-bazel rattle-script
      EOS
    else
      <<~EOS
        rattle-new hello && cd hello && rattle-bazel run :hello
        rattle-try FILE.rt builds one file without proofs and runs it.
        rattle-script FILE.rt runs a one-file program as a script, built once and cached.
        antt checks AnTT projects, and antt lsp is its language server: https://segments.rs/editors
      EOS
    end
  end

  test do
    if OS.linux?
      # The template's program, built without proofs: it writes "hello".
      cp libexec/"share/rattle/template/main.rt", testpath/"hello.rt"
      assert_equal "hello\n", shell_output("#{bin}/rattle-try #{testpath}/hello.rt")
      assert_match(/^antt /, shell_output("#{bin}/antt --version"))
    else
      assert_match "Docker", shell_output("#{bin}/rattle --version 2>&1", 1) unless which("docker")
    end
  end
end
