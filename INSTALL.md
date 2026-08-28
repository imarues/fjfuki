# Installation package layout

After `make package`, copy the following files to the same jailbreak environment:

```text
/Library/MobileSubstrate/DynamicLibraries/ChocoMulti.dylib
/Library/MobileSubstrate/DynamicLibraries/ChocoMulti.plist
/Library/MobileSubstrate/DynamicLibraries/ChocoMulti.bundle/embedded configuration
```

The sample control file targets `com.apple.Preferences`. Change the `Filter.Bundles` list to the host application(s) where the menu should be injected.

The configured module paths in `embedded configuration` are examples. Replace them with the actual dylib paths you are authorized to load.


### Standalone build
The generated `ChocoMulti.dylib` contains the default configuration internally. No `config.json` or companion bundle is required for the default setup. External configuration remains optional for development/testing.
