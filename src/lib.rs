//! Where the unmodified native sources of this repository lie on disk.
//!
//! A build script takes this crate as a build dependency, pinned to an exact commit, and builds from
//! these folders. They are Cargo's own copy: read them, never write into them. Nothing is built or
//! downloaded here. `SOURCES.md` says what each folder is and where it came from.
#![forbid(unsafe_code)]
#![deny(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::panic,
    clippy::unimplemented,
    clippy::todo,
    clippy::unreachable
)]

use std::path::{Path, PathBuf};

/// The version of OpenSSL in [`openssl`].
pub const OPENSSL_VERSION: &str = "3.5.10";

/// The commit of gost-engine in [`gost_engine`].
pub const GOST_ENGINE_COMMIT: &str = "5f47a15601935d2499a0ad9b4ce5159ab3f5c4ba";

/// The folder with OpenSSL's sources.
#[must_use]
pub fn openssl() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("openssl")
}

/// The folder with gost-engine's sources, its `libprov` submodule included.
#[must_use]
pub fn gost_engine() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("gost-engine")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_folder_holds_the_named_openssl() -> std::io::Result<()> {
        let text = std::fs::read_to_string(openssl().join("VERSION.dat"))?;
        let part = |name: &str| {
            text.lines()
                .find_map(|line| line.strip_prefix(name)?.strip_prefix('='))
                .unwrap_or("missing")
        };
        let version = format!("{}.{}.{}", part("MAJOR"), part("MINOR"), part("PATCH"));
        assert_eq!(version, OPENSSL_VERSION);
        Ok(())
    }

    #[test]
    fn the_engine_and_its_submodule_are_there() {
        assert!(gost_engine().join("gost_eng.c").is_file());
        assert!(gost_engine().join("libprov").join("err.c").is_file());
    }
}
