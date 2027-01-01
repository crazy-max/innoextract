<p align="center">
  <a href="https://github.com/crazy-max/innoextract/releases/latest"><img src="https://img.shields.io/github/release/crazy-max/innoextract.svg?style=flat-square" alt="GitHub release"></a>
  <a href="https://github.com/crazy-max/innoextract/releases/latest"><img src="https://img.shields.io/github/downloads/crazy-max/innoextract/total.svg?style=flat-square" alt="Total downloads"></a>
  <a href="https://github.com/crazy-max/innoextract/actions"><img src="https://img.shields.io/github/actions/workflow/status/crazy-max/innoextract/ci.yml?label=ci&amp;logo=github&amp;style=flat-square" alt="CI Status"></a>
  <br />
  <a href="https://github.com/sponsors/crazy-max"><img src="https://img.shields.io/badge/sponsor-crazy--max-181717.svg?logo=github&amp;style=flat-square" alt="Become a sponsor"></a>
  <a href="https://www.paypal.me/crazyws"><img src="https://img.shields.io/badge/donate-paypal-00457c.svg?logo=paypal&amp;style=flat-square" alt="Donate via PayPal"></a>
</p>

# innoextract

innoextract unpacks [Inno Setup](https://jrsoftware.org/isinfo.php) installers
on Linux, macOS and Windows without running the installer. It supports
installers created with Inno Setup 1.2.10 through 7.1.1.

This project began as a fork of Daniel Scharrer's
[dscharrer/innoextract](https://github.com/dscharrer/innoextract) and is
maintained independently.

innoextract also supports some modified Inno Setup variants, including Martijn
Laan's My Inno Setup Extensions 1.3.10 to 3.0.6.1 and GOG.com's Inno Setup-based
game installers. It can unpack Wadjet Eye Games installers for use with AGS,
Arx Fatalis patches for use with Arx Libertatis, and other
Inno Setup executables.

___

- [Dependencies](#dependencies)
- [Compile and install](#compile-and-install)
  - [Build options](#build-options)
  - [Install options](#install-options)
- [Run](#run)
- [Limitations](#limitations)
- [Contributing](#contributing)
- [Disclaimer](#disclaimer)
- [License](#license)

## Dependencies

To build innoextract, install a C++ compiler, [CMake](https://cmake.org/)
and the following development libraries.

* **[Boost](https://www.boost.org/) 1.37 or newer** with `iostreams`,
  `filesystem`, `date_time` and `program_options`. Boost versions before 1.69
  also require the `system` library. Boost.Iostreams needs zlib and bzip2
  support.
* **[liblzma](https://tukaani.org/xz/)** is optional but needed to extract
  most modern installers. Use `-DUSE_LZMA=OFF` to build without it.
* **iconv** is optional for character conversion on non-Windows systems.
  It may be part of the system C library or provided by
  [libiconv](https://www.gnu.org/software/libiconv/). Windows uses the
  Win32 API by default.

## Compile and install

With a recent version of CMake, run these commands from the source directory.

```sh
cmake -S . -B build
cmake --build build --config Release
```

To install innoextract, run the following command. You may need elevated
privileges for a system-wide installation.

```sh
cmake --install build --config Release
```

Pass `-D<option>=<value>` when configuring the build. For example, use
`-DCMAKE_INSTALL_PREFIX="$HOME/.local"` on Linux to install for your user
account. See the [contributing guide](.github/CONTRIBUTING.md) for a
development build with tests enabled.

### Build options

| Option                    | Default   | Description                                                                         |
|---------------------------|-----------|-------------------------------------------------------------------------------------|
| `BUILD_DECRYPTION`        | `ON`      | Build decryption support.                                                           |
| `USE_LZMA`                | `ON`      | Use `liblzma`.                                                                      |
| `WITH_CONV`               | *not set* | Character conversion backend. Choose `iconv`, `win32` (Windows only) or `builtin`¹. |
| `CMAKE_BUILD_TYPE`        | `Release` | Set to `Debug` to enable debug output.                                              |
| `DEBUG`                   | `OFF`²    | Enable debug output and runtime checks.                                             |
| `DEBUG_EXTRA`             | `OFF`     | Expensive debug options.                                                            |
| `SET_WARNING_FLAGS`       | `ON`      | Adjust compiler warning flags.                                                      |
| `SET_NOISY_WARNING_FLAGS` | `OFF`     | Enable additional warnings that may produce false positives.                        |
| `SET_OPTIMIZATION_FLAGS`  | `ON`      | Adjust compiler optimization flags.                                                 |
| `CXX_STD_VERSION`         | `2017`    | Maximum C++ standard version to enable.                                             |
| `USE_DYNAMIC_UTIMENSAT`   | `OFF`     | Dynamically load utimensat(2) if not available at compile time.                     |
| `USE_STATIC_LIBS`         | `OFF`³    | Prefer static libraries and enable static runtime linking where supported.          |
| `LZMA_USE_STATIC_LIBS`    | `OFF`⁴    | Statically link `liblzma`.                                                          |
| `Boost_USE_STATIC_LIBS`   | `OFF`⁴    | Statically link Boost.                                                              |
| `ZLIB_USE_STATIC_LIBS`    | `OFF`⁴    | Statically link zlib for Boost.Iostreams.                                           |
| `BZip2_USE_STATIC_LIBS`   | `OFF`⁴    | Statically link bzip2 for Boost.Iostreams.                                          |
| `iconv_USE_STATIC_LIBS`   | `OFF`⁴    | Statically link `libiconv`.                                                         |
| `STRICT_USE`              | `OFF`     | Abort if there are missing optional dependencies.                                   |
| `DEVELOPER`               | `OFF`     | Enable developer defaults⁵.                                                         |
| `CONTINUOUS_INTEGRATION`  | `OFF`     | Enable CI defaults⁵.                                                                |
| `WERROR`                  | `OFF`     | Treat compiler warnings as errors.                                                  |
| `FASTLINK`                | `OFF`⁶    | Optimize for link speed.                                                            |
| `USE_LTO`                 | `ON`⁹     | Enable link-time optimization when supported.                                       |
| `USE_LD`                  | `best`⁸   | Select `default`, `mold`, `lld`, `gold`, `bfd` or `best`.                           |
| `BUILD_TESTS`             | `OFF`⁶    | Build unit tests for CTest.                                                         |
| `RUN_TESTS`               | `OFF`⁷    | Run unit tests as part of the default build target.                                 |
| `RUN_TARGET`              | (none)    | Wrapper for running binaries during the build.                                      |

1. The builtin charset conversion only supports Windows-1252 and UTF-16LE. This
   is normally enough for filenames, but custom message strings (which can be
   included in filenames) may use arbitrary encodings.
2. Enabled automatically if `CMAKE_BUILD_TYPE` is set to `Debug`.
3. Under Windows, the default is `ON`.
4. Default is `ON` if `USE_STATIC_LIBS` is enabled.
5. `DEVELOPER` enables `DEBUG`. `CONTINUOUS_INTEGRATION` enables `WERROR` and
   `STRICT_USE`. Both modes require Python for the C++ style check and fail
   the build on style errors. They also change the defaults described below.
6. Enabled by default in developer and CI builds.
7. Enabled by default in developer and CI builds unless cross-compiling
   without `RUN_TARGET`.
8. Defaults to `default` if both `SET_OPTIMIZATION_FLAGS` and `FASTLINK` are
   disabled. `best` selects an available linker based on the build settings.
9. Enabled by default when `SET_OPTIMIZATION_FLAGS` is on and `FASTLINK` is off.

### Install options

These are typical Unix defaults.

| Option                      | Default                            | Description                                   |
|-----------------------------|------------------------------------|-----------------------------------------------|
| `CMAKE_INSTALL_PREFIX`      | `/usr/local`                       | Where to install innoextract.                 |
| `CMAKE_INSTALL_BINDIR`      | `bin`                              | Location for binaries (relative to prefix).   |
| `CMAKE_INSTALL_DATAROOTDIR` | `share`                            | Location for data files (relative to prefix). |
| `CMAKE_INSTALL_MANDIR`      | `${CMAKE_INSTALL_DATAROOTDIR}/man` | Location for man pages (relative to prefix).  |

## Run

Extract an installer into the current directory.

```sh
innoextract setup.exe
```

List files without extracting them, then extract files under `app/data`.

```sh
innoextract --list setup.exe
innoextract --include app/data setup.exe
```

Extract encrypted files using the password on the first line of a UTF-8 file.

```sh
innoextract --extract --check-password --password-file password.txt setup.exe
```

List the available options.

```sh
innoextract --help
```

Read the manual page.

```sh
man 1 innoextract
```

## Limitations

* For installers built with `Encryption=full` (Inno Setup 6.5.0 and later),
  provide the password even to list files or show installer information.
  `--data-version` still works without a password.
* You cannot select individual Inno Setup components. `--include` matches
  complete file or directory names case-insensitively. It cannot match part
  of a filename.
* Included scripts and checks are not executed.
* The mapping from Inno Setup variables like the application directory to
  subdirectories is hard-coded.
* Names for data slice/disk files in multi-file installers must follow the
  standard naming scheme.
* Linux release binaries statically link musl and GNU libiconv. If filenames
  in an older installer use an unsupported code page such as IBM930, try
  [building from source](#compile-and-install) on a glibc-based distribution.

innoextract only handles Inno Setup installers. For other formats, see
[cabextract](https://cabextract.org.uk/) for Microsoft Cabinet files and
[unshield](https://github.com/twogood/unshield) for InstallShield cabinets.

## Contributing

See the [support guidelines](.github/SUPPORT.md) to report a bug or request a
feature. The [contributing guide](.github/CONTRIBUTING.md) explains how to
build innoextract, run the tests and submit a pull request.

You can also support the project through
[GitHub Sponsors](https://github.com/sponsors/crazy-max) or
[PayPal](https://www.paypal.me/crazyws).

## Disclaimer

This project is independent of Inno Setup and
[jrsoftware.org](https://jrsoftware.org/).

## License

zlib. See [`LICENSE`](LICENSE) for more details.
