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
on non-Windows systems without running the installer or using Wine. It supports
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
- [Disclaimer](#disclaimer)
- [License](#license)

## Dependencies

* **[Boost](https://www.boost.org/) 1.37** or newer
* **liblzma** from [xz-utils](https://tukaani.org/xz/) *(optional)*
* **iconv** (*optional*, either as part of the system libc, as is the case with
  [glibc](https://www.gnu.org/software/libc/) and [uClibc](https://uclibc.org/),
  or as a separate [libiconv](https://www.gnu.org/software/libiconv/))

For Boost you will need the headers as well as the `iostreams`, `filesystem`,
`date_time` and `program_options` libraries. Older Boost versions may work but
are not actively supported. The boost `iostreams` library needs to be built with
zlib and bzip2 support.

While innoextract can be built without liblzma by manually setting
`-DUSE_LZMA=OFF`, it is highly recommended and you won't be able to extract most
installers created by newer Inno Setup versions without it.

To build innoextract you will also need **[CMake](https://cmake.org/) 2.8** and
a working C++ compiler, as well as the development headers for
liblzma and boost.

The [original project](https://constexpr.org/innoextract/) lists Linux packages
and platform-specific [build instructions](https://constexpr.org/innoextract/install).
Those packages may differ from this version.

## Compile and install

Run these commands from the source directory to compile innoextract.

```sh
mkdir -p build && cd build
cmake ..
make
```

Run the following command as root to install the binaries system-wide.

```sh
make install
```

Pass `-D<option>=<value>` to `cmake` to set build and install options.
For development, use `-DDEVELOPER=1` to enable debug output and fast
incremental builds.

### Build options

| Option                    | Default   | Description                                                                                                                                                                                     |
|---------------------------|-----------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `BUILD_DECRYPTION`        | `ON`      | Build decryption support.                                                                                                                                                                       |
| `USE_LZMA`                | `ON`      | Use `liblzma`.                                                                                                                                                                                  |
| `WITH_CONV`               | *not set* | The charset conversion library to use. Valid values are `iconv`, `win32` and `builtin`¹. If not set, a library appropriate for the target platform will be chosen.                              |
| `CMAKE_BUILD_TYPE`        | `Release` | Set to `Debug` to enable debug output.                                                                                                                                                          |
| `DEBUG`                   | `OFF`²    | Enable debug output and runtime checks.                                                                                                                                                         |
| `DEBUG_EXTRA`             | `OFF`     | Expensive debug options.                                                                                                                                                                        |
| `SET_WARNING_FLAGS`       | `ON`      | Adjust compiler warning flags. This should not affect the produced binaries but is useful to catch potential problems.                                                                          |
| `SET_NOISY_WARNING_FLAGS` | `OFF`     | Enable warnings with false positives many cases that still need to be fixed.                                                                                                                    |
| `SET_OPTIMIZATION_FLAGS`  | `ON`      | Adjust compiler optimization flags.                                                                                                                                                             |
| `CXX_STD_VERSION`         | `2017`    | Maximum C++ standard version to enable.                                                                                                                                                         |
| `USE_DYNAMIC_UTIMENSAT`   | `OFF`     | Dynamically load utimensat(2) if not available at compile time.                                                                                                                                 |
| `USE_STATIC_LIBS`         | `OFF`³    | Turns on static linking for all libraries, using `-static` with MinGW and `-static-libgcc` / `-static-libstdc++` with other GCC-like toolchains. You can also use the individual options below: |
| `LZMA_USE_STATIC_LIBS`    | `OFF`⁴    | Statically link `liblzma`.                                                                                                                                                                      |
| `Boost_USE_STATIC_LIBS`   | `OFF`⁴    | Statically link Boost. See also `FindBoost.cmake`.                                                                                                                                              |
| `ZLIB_USE_STATIC_LIBS`    | `OFF`⁴    | Statically link `libz`. (used via Boost)                                                                                                                                                        |
| `BZip2_USE_STATIC_LIBS`   | `OFF`⁴    | Statically link `libbz2`. (used via Boost)                                                                                                                                                      |
| `iconv_USE_STATIC_LIBS`   | `OFF`⁴    | Statically link `libiconv`.                                                                                                                                                                     |
| `STRICT_USE`              | `OFF`     | Abort if there are missing optional dependencies.                                                                                                                                               |
| `DEVELOPER`               | `OFF`     | Enable build options suitable for developers⁵.                                                                                                                                                  |
| `FASTLINK`                | `OFF`⁶    | Optimize for link speed.                                                                                                                                                                        |
| `USE_LTO`                 | `ON`²     | Use link-time code generation.                                                                                                                                                                  |
| `USE_LD`                  | `best`⁸   | Linker to use - `default`, `mold`, `lld`, `gold`, `bfd` or `best`                                                                                                                               |
| `BUILD_TESTS`             | `OFF`⁶    | Build unit tests that can be run using `make check`                                                                                                                                             |
| `RUN_TESTS`               | `OFF`⁷    | Automatically run tests                                                                                                                                                                         |
| `RUN_TARGET`              | (none)    | Wrapper to run binaries produced in the build process                                                                                                                                           |

1. The builtin charset conversion only supports Windows-1252 and UTF-16LE. This
   is normally enough for filenames, but custom message strings (which can be
   included in filenames) may use arbitrary encodings.
2. Enabled automatically if `CMAKE_BUILD_TYPE` is set to `Debug`.
3. Under Windows, the default is `ON`.
4. Default is `ON` if `USE_STATIC_LIBS` is enabled.
5. `DEVELOPER` enables `DEBUG`, `BUILD_TESTS`, `RUN_TESTS` and `FASTLINK` for
   faster incremental builds and improved debug output unless you explicitly
   set those options.
6. Enabled automatically if `DEVELOPER` is enabled.
7. Enabled automatically if `DEVELOPER` is enabled unless cross-compiling
   without `RUN_TARGET` set.
8. Disabled automatically (set to `default`) if both `SET_OPTIMIZATION_FLAGS`
   and `FASTLINK` are disabled. `best` will select the most suited linker based
   on availability and other settings such as `USE_LTO`.

### Install options

| Option                      | Default              | Description                                   |
|-----------------------------|----------------------|-----------------------------------------------|
| `CMAKE_INSTALL_PREFIX`      | `/usr/local`         | Where to install innoextract.                 |
| `CMAKE_INSTALL_BINDIR`      | `bin`                | Location for binaries (relative to prefix).   |
| `CMAKE_INSTALL_DATAROOTDIR` | `share`              | Location for data files (relative to prefix). |
| `CMAKE_INSTALL_MANDIR`      | `${DATAROOTDIR}/man` | Location for man pages (relative to prefix).  |

## Run

Extract an installer into the current directory.

```sh
innoextract setup.exe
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

* There is no support for extracting individual components and limited support
  for filtering by name.
* Included scripts and checks are not executed.
* The mapping from Inno Setup variables like the application directory to
  subdirectories is hard-coded.
* Names for data slice/disk files in multi-file installers must follow the
  standard naming scheme.

A perhaps more complete, but Windows-only, tool to extract Inno Setup files is
[innounp](http://innounp.sourceforge.net/).

Extracting Windows installer executables created by programs other than
Inno Setup is out of the scope of this project. The following tools can unpack
some of these installers:

* [cabextract](https://cabextract.org.uk/)
* [unshield](https://github.com/twogood/unshield)

## Contributing

Want to contribute? Awesome! The most basic way to show your support is to star
the project, or to raise issues. You can also support this project by [**becoming a sponsor on GitHub**](https://github.com/sponsors/crazy-max)
or by making a [PayPal donation](https://www.paypal.me/crazyws) to ensure this
journey continues indefinitely!

Thanks again for your support, it is much appreciated! :pray:

## Disclaimer

This project is in no way associated with Inno Setup or [jrsoftware.org](https://jrsoftware.org/).

## License

zlib. See [`LICENSE`](LICENSE) for more details.
