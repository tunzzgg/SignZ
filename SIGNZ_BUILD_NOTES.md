# SignZ Build Notes

- Open `Feather.xcworkspace` (not the `.xcodeproj`) in Xcode.
- Select the `Feather` scheme; the installed app's display name is SignZ.
- Set a valid Development Team and provisioning settings before device installation or IPA export.
- The bundle identifier remains the upstream Feather identifier intentionally, so existing data and deep links are not silently broken.
- Do not rename `Feather.*` UserDefaults keys, `feather://` URL handlers, Core Data entities, or storage directories without a migration plan.
- The ZSign and IDeviceKit package directories are included locally. If you move the source to GitHub, commit these directories as normal source files.
- This archive is a source customization, not a prebuilt IPA. Compilation and signing must be verified in Xcode/GitHub Actions.
