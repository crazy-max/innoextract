# Contributing

For larger changes,
[open an issue](https://github.com/crazy-max/innoextract/issues/new/choose)
first so we can discuss the approach and avoid duplicating work.
See the [support guidelines](SUPPORT.md) for help reporting a bug.

All contributions must be licensed under the [zlib license](../LICENSE).

## Submitting a pull request

1. [Fork](https://github.com/crazy-max/innoextract/fork) the repository and
   clone your fork.
2. Create a branch with `git switch -c my-change`.
3. Keep the change focused and follow the existing code and commit style.
   Include a regression test for bug fixes when possible.
4. Run the relevant tests and update the [README](../README.md) and
   [man page](../doc/innoextract.1.in) if command-line behavior changes.
5. Push to your fork and
   [open a pull request](https://github.com/crazy-max/innoextract/compare).
   Explain what changed, why, and how you tested it.

## Building and testing

Install the [build dependencies](../README.md#dependencies), then run these
commands from the repository root with a recent version of CMake.

```sh
cmake -B build -DDEVELOPER=ON -DRUN_TESTS=OFF
cmake --build build
ctest --test-dir build --output-on-failure --timeout 120
```

`DEVELOPER` enables the unit tests. Setting `RUN_TESTS=OFF` lets you run them
separately with CTest after each build. Developer and CI builds also run the
C++ style check, which requires Python. To run it on its own, use
`cmake --build build --target style`.

## Cross-compiling release binaries

Use Docker Bake to build for one platform or all release platforms.

```sh
docker buildx bake artifact --set '*.platform=darwin/amd64'
docker buildx bake artifact-all
```

Bake writes binaries and tests to `bin/artifact/`. The `artifact-all` target
creates a subdirectory per platform. Run the matching `unittest-*` binary
with `--verbose` on the target platform.

## Testing installer compatibility

[CI](workflows/ci.yml) compiles the [fixture](../test/e2e/innosetup/fixture.iss)
with multiple Inno Setup versions on Windows. The
[validator](../test/e2e/innosetup/validate.sh) checks the setup data version,
installer metadata, file listing and integrity, then compares extracted files
byte for byte with the original payloads.

To reproduce a failure on Linux, download the relevant `e2e-*` artifact from
the workflow run and unzip it into `build/installers`. Keep each installer
beside its manifest, then run the validator from the repository root.

```sh
bash test/e2e/innosetup/validate.sh --innoextract build/innoextract --installers build/installers
```

When adding support for a new Inno Setup version, extend the compiler matrix
in CI with the compiler download, its SHA-256 checksum and the expected setup
data version. Update [VERSION](../VERSION) and the README.
