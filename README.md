# Ronda Game Research

A workspace for documenting the structure and behavior of an Android game package analyzed with APKTool M.

## Scope

- Inspect the decoded APK structure.
- Document the Android manifest, resources, assets, native libraries, and Smali layout.
- Record findings and reproducible analysis steps.
- Keep changes traceable through small commits.

## Project layout

```
.
├── docs/                 # Analysis notes and findings
├── manifest/             # Sanitized manifest excerpts and notes
├── resources/            # Notes about res/ resources (not original assets)
├── smali/                # Notes or authorized, minimal code excerpts
├── assets/               # Inventory and metadata; avoid copyrighted game assets
└── README.md
```

## Current status

- APKTool M decompilation completed according to the project owner's report.
- Initial directory inventory observed: `assets/`, `kotlin/`, `lib/`, `META-INF/`, `original/`, `res/`, `smali/`, `smali_classes2/`, `smali_classes3/`, and `unknown/`.
- Next step: inspect `AndroidManifest.xml` and document package name, launcher activity, permissions, and declared components.

## Safety and handling

Only analyze apps you own or are authorized to inspect. Do not commit signing keys, credentials, personal data, complete proprietary APKs, or copyrighted game assets unless you have permission. This repository is currently public; review its visibility before adding project files.
