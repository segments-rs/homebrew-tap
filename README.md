# segments.rs Homebrew tap

    brew install segments-rs/tap/rattle

This installs a prebuilt [Rattle](https://github.com/anthropics/rattle) 2026.12.25, the Rust-like language whose compiler
proves programs correct, from [segments.rs](https://segments.rs). segments.rs is an independent project by Andrii Co.,
not affiliated with or endorsed by Anthropic. Rattle is a research preview: not security audited, and not maintained
upstream.

| System | What you get |
|---|---|
| x86-64 Linux | The release itself: the compiler, Bazel (as `rattle-bazel`) and the tools |
| macOS | Commands that run Rattle in Docker, since it builds and proves only on x86-64 Linux |

Then make a proved program and run it:

    rattle-new hello && cd hello && rattle-bazel run :hello

On macOS, give Docker 16 GiB of memory. Before `brew uninstall rattle`, run `rattle-docker-clean`: it removes the
image and the caches, which Homebrew leaves in Docker.

## Is it ours?

Commits here are signed by Andrii Co.'s release key, `E9544B154F39D88C08FA56B2A0414659C0DE5EA1`
(https://segments.rs/keys). The formula is the one in the tap that segments.rs serves itself, and fixes each download
by its SHA-256.

## License

The formula is under the [PolyForm Small Business License 1.0.0](LICENSE). Rattle itself is under Apache-2.0.

Problems and questions: opensource@andrii.net.
