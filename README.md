# SignZ — Feather-based iOS IPA Manager

SignZ is a UI-branded derivative of Feather. This source tree preserves Feather's application architecture and signing workflow while applying a SignZ visual identity.

## What changed
- App display name changed to **SignZ**.
- Version set to **1.0.0**.
- Replaced the standard iPhone tab bar presentation with a compact translucent SignZ tab bar.
- Updated the default accent from purple to blue.
- Updated the About screen's visible app name.

## What was intentionally preserved
- Feather's signing, certificate, provisioning profile, entitlements, dylib, framework, tweak, and app-modification logic.
- Repository/source management and app browsing.
- IPA import, library, installation and export flows.
- Existing Core Data model and storage layout.
- Existing `Feather.*` UserDefaults keys, URL scheme, bundle identifier and document folder names to avoid breaking upgrades and integrations.

## Included local packages
- `Zsign/`: signing and Mach-O support package supplied with this project.
- `IDeviceKitten/`: device communication Swift package supplied with this project.
- `NimbleKit/` and `AltSourceKit/`: Feather's local packages.

The local package folders are included in this archive; `.gitmodules` was removed so Git does not treat these vendored folders as empty submodules.

## Build
Open `Feather.xcworkspace` in Xcode on macOS, select the Feather scheme, choose an iOS device or generic iOS destination, configure your Apple development team and signing settings, then build/archive.

The GitHub Actions workflow in `.github/workflows/signz-build.yml` builds the iOS app on a macOS runner. A valid Apple signing certificate and provisioning profile are still required for a distributable signed IPA. This source archive has not been compiled in this environment, so the first Xcode/GitHub Actions run must be treated as the build verification step.

## Branding assets
The existing Feather app icon assets are retained because no SignZ icon asset was included with the supplied files. Replace the images in `Feather/Resources/Assets.xcassets/AppIcon.appiconset/` when the final SignZ logo is available.

## Upstream and licenses
This project is based on the Feather source supplied by the user. Preserve the upstream license and attribution files. Review the licenses in each included dependency before redistribution.
