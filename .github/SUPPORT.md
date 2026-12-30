# Support

Check the [limitations](../README.md#limitations) and
[search issues](https://github.com/crazy-max/innoextract/issues?q=is%3Aissue)
before opening a new report. If you can reproduce an existing issue, add
any new details there.

## Reporting a bug

Include your operating system, how you installed innoextract, the exact
command and its output. Explain what you expected to happen.

For installer problems, include the output of these commands, even if they
fail. Replace `setup.exe` with the path to your installer.

```sh
innoextract --version
innoextract --data-version setup.exe
innoextract --info setup.exe
```

The setup data version can differ from the Inno Setup compiler version.
If you built the installer, include the compiler version and a minimal
`.iss` script if possible. Otherwise, a public download link and SHA-256
checksum help us test the same file.

Remove passwords and private information from commands and logs. Only share
files you have permission to distribute.

## Requesting a feature

Describe what you're trying to do and how the proposed change would help.
An example command and its expected output are especially useful for CLI
changes.

[Open an issue](https://github.com/crazy-max/innoextract/issues/new/choose)
for each separate bug or feature request.
