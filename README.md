# ChocoMulti – clean-room reconstruction

This repository is a clean-room reimplementation of the observable architecture of the supplied `ChocoMulti.dylib`.

## What the supplied binary reveals

- arm64 Mach-O dynamic library.
- A `ConfigurationManager` that loads a JSON configuration and exposes `bundle`, `sections`, and `rows` style data.
- Dynamic loading of configured dylibs with `dlopen(..., RTLD_NOW)` and error logging with `dlerror()`.
- A `ChocoMultiController` with an Action Sheet based launcher.
- An `ExtraSettings` table UI.
- Preference persistence under `com.chocoMulti`.
- Import/export/reset configuration actions and cache clearing.
- Image/cache-oriented UIKit infrastructure and helpers.

## Build

The included GitHub Actions workflow builds an arm64 iOS dylib on a macOS runner and publishes it as an artifact. The source also adds the custom bottom-sheet UI, Extra Settings, configurable title/color, exclusive behavior, import/export/reset, help/donation screens, selector-based integrations, and multi-dylib loading.

```sh
make package
```

The resulting package contains:

- `ChocoMulti.dylib`
- `ChocoMulti.bundle/embedded configuration`
- `ChocoMulti.plist`

## Configuration schema

Top-level keys:

- `bundle`: preference/config identifier.
- `title`: Action Sheet title.
- `sections`: array of sections.
- each section contains `title` and `rows`.
- each row may define `title`, `subtitle`, `icon`, `switchKey`, `dylib` or `dylibs`, `action`, and `link`.
- `ExtraSettings`: optional array used by the extra settings controller.

This reconstruction does **not** claim byte-for-byte equivalence with the supplied binary. It is a clean-room implementation of the observable architecture and strings found in the supplied Mach-O, using newly written source code.


### Standalone build
The generated `ChocoMulti.dylib` contains the default configuration internally. No `config.json` or companion bundle is required for the default setup. External configuration remains optional for development/testing.
