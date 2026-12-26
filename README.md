# craft-native-deps

Pinned, unmodified sources of the native libraries that Craft applications build and link statically: OpenSSL and gost-engine. It is a store of sources, not a fork: there are no patches here, and nothing is maintained apart from upstream.

- `SOURCES.md`: each source, its address, version, checksum and licence.
- `scripts/verify.sh`: downloads the originals and compares every file.
- `src/lib.rs`: a small Rust crate that tells a build script where the folders are.

## Use

Pin an exact commit, never a branch or a tag:

```toml
[build-dependencies]
craft-native-deps = { git = "https://github.com/kaimi-/craft-native-deps", rev = "<full commit>" }
```

Cargo fetches the repository once and keeps it, so later builds need no network. `cargo fetch` prepares an offline build.

## Update a source

1. Download the new release. For OpenSSL, check its signature and SHA-256.
2. Replace the whole folder with its content. Do not edit a file.
3. Change `SOURCES.md`, `scripts/verify.sh` and the constant in `src/lib.rs`.
4. Run `scripts/verify.sh` and `cargo test`, and open a pull request.
5. Move the pinned commit in each application in a pull request of its own.

If a patch is ever unavoidable, it goes into a `patches/` folder with its reason, and the sources stay as they are.

A commit that an application pins must stay reachable from a branch or a tag.

## Licence

The sources keep their own licences (`SOURCES.md`). The files of this repository itself are under MIT or Apache-2.0, as you choose.
