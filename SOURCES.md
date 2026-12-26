# Sources

Each folder is an exact, unmodified copy of what its project published. `scripts/verify.sh` downloads the originals again and compares every file. The only thing left out is OpenSSL's empty submodule folders, which Git cannot store; its build does not use them.

| Folder | Version | From | Identity | Licence |
|---|---|---|---|---|
| `openssl/` | 3.5.10 (LTS, supported to April 2030) | https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz | tarball SHA-256 `809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03` | Apache-2.0 (`openssl/LICENSE.txt`) |
| `gost-engine/` | commit of its `master`, newer than release 3.0.5 | https://github.com/gost-engine/engine | commit `5f47a15601935d2499a0ad9b4ce5159ab3f5c4ba` | Apache-2.0 (`gost-engine/LICENSE`), see below |
| `gost-engine/libprov/` | the submodule commit that the engine's commit names | https://github.com/provider-corner/libprov | commit `d5d381f71c90fe0c91f861784b715b189554f1f2` | CC0-1.0 (`gost-engine/libprov/LICENSE`) |

## Signatures

- **OpenSSL:** the release signature in `signatures/openssl-3.5.10.tar.gz.asc` was checked on import: good, made by `OpenSSL <openssl@openssl.org>`, primary key `B146647E45A7B33947AB226B2A2C87D161692D40`.
- **gost-engine and libprov:** taken by commit. Neither offers a signed release of these commits.

## Why this commit of gost-engine

In our tests release 3.0.5 crashed on damaged key parameters and could mix up curve identifiers when several threads used it. The commit above, from the same project's `master`, did neither.

## Files with an older licence header

These files of gost-engine still say "OpenSSL license" in their header. The project's `LICENSE` is Apache-2.0, and its README says "License: same as the corresponding version of OpenSSL", which is Apache-2.0 since OpenSSL 3.0. They are taken as Apache-2.0 for that reason. Their headers are unchanged.

- Library: `e_gost_err.c`, `e_gost_err.h`, `gost_cmac.c`, `gost_cmac.h`, `gost_gost2015.c`, `gost_gost2015.h`, `gost_gost2015_omac.h`, `gost_keyexpimp.c`, `gost_keywrap_cipher.c`, `gost_omac.c`, `gost_omac_acpkm.c`, `gost_tls12_additional_kexpimp.c`
- Tests: 23 of the `test_*.c` files
