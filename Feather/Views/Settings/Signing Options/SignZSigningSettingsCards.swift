import SwiftUI
import NimbleViews

struct SignZSigningSettingsCards: View {
    @Binding var options: Options

    var body: some View {
        Group {
        SignZSettingsHeading(title: .localized("Protection"))
        SignZSettingsCard {
            SignZSettingsToggle(title: .localized("PPQ Protection"), icon: "shield", isOn: $options.ppqProtection)
            SignZSettingsNote(text: .localized("Enabling any protection will append a random string to the bundleidentifiers of the apps you sign, this is to ensure your Apple ID does not get flagged by Apple. However, when using a signing service you can ignore this."))
        }
        SignZSettingsHeading(title: .localized("General"))
        SignZSettingsCard {
            picker(.localized("Appearance"), icon: "paintpalette", selection: $options.appAppearance, values: Options.AppAppearance.allCases)
            SignZSettingsDivider()
            picker(.localized("Minimum Requirement"), icon: "ruler", selection: $options.minimumAppRequirement, values: Options.MinimumAppRequirement.allCases)
            SignZSettingsDivider()
            picker(.localized("Signing Type"), icon: "signature", selection: $options.signingOption, values: Options.SigningOption.allCases)
        }
        SignZSettingsHeading(title: .localized("Tweaks"))
        SignZSettingsCard {
            picker(.localized("Injection Path"), icon: "doc.badge.gearshape", selection: $options.injectPath, values: Options.InjectPath.allCases)
            SignZSettingsDivider()
            picker(.localized("Injection Folder"), icon: "folder.badge.gearshape", selection: $options.injectFolder, values: Options.InjectFolder.allCases)
            SignZSettingsDivider()
            SignZSettingsToggle(title: .localized("Inject into Extensions"), icon: "syringe", isOn: $options.injectIntoExtensions)
        }
        }
        Group {
        SignZSettingsHeading(title: .localized("App Features"))
        SignZSettingsCard {
            toggle(.localized("File Sharing"), icon: "folder.badge.person.crop", value: $options.fileSharing)
            toggle(.localized("iTunes File Sharing"), icon: "music.note.list", value: $options.itunesFileSharing)
            toggle(.localized("Pro Motion"), icon: "speedometer", value: $options.proMotion)
            toggle(.localized("Game Mode"), icon: "gamecontroller", value: $options.gameMode)
            toggle(.localized("iPad Fullscreen"), icon: "ipad.landscape", value: $options.ipadFullscreen)
        }
        SignZSettingsHeading(title: .localized("Removal"))
        SignZSettingsCard {
            toggle(.localized("Remove URL Scheme"), icon: "ellipsis.curlybraces", value: $options.removeURLScheme)
            toggle(.localized("Remove Provisioning"), icon: "doc.badge.gearshape", value: $options.removeProvisioning)
            SignZSettingsNote(text: .localized("Removing the provisioning file will exclude the mobileprovision file from being embedded inside of the application when signing."))
        }
        SignZSettingsCard {
            SignZSettingsToggle(title: .localized("Force Localize"), icon: "character.bubble", isOn: $options.changeLanguageFilesForCustomDisplayName)
            SignZSettingsNote(text: .localized("By default, localized titles for the app won't be changed, however this option overrides it."))
        }
        SignZSettingsHeading(title: .localized("Post Signing"))
        SignZSettingsCard {
            toggle(.localized("Install After Signing"), icon: "arrow.down.circle", value: $options.post_installAppAfterSigned)
            toggle(.localized("Delete After Signing"), icon: "trash", value: $options.post_deleteAppAfterSigned)
            SignZSettingsNote(text: .localized("This will delete your imported application after signing, to save on using unneeded space."))
        }
        SignZSettingsCard {
            SignZSettingsToggle(title: .localized("Merge Entitlements"), icon: "doc.plaintext", isOn: $options.mergeEntitlements)
                .disabled(options.appEntitlementsFile != nil)
            SignZSettingsNote(text: .localized("This option merges entitlements with the embedded entitlements from the app you're signing."))
        }
        SignZSettingsHeading(title: .localized("Experiments"))
        SignZSettingsCard {
            toggle(.localized("Replace Substrate with ElleKit"), icon: "pencil", value: $options.experiment_replaceSubstrateWithEllekit)
            toggle(.localized("Disable Liquid Glass"), icon: "18.circle", value: $options.experiment_disableLiquidGlass)
                .disabled(options.experiment_supportLiquidGlass)
            toggle(.localized("Enable Liquid Glass"), icon: "26.circle", value: $options.experiment_supportLiquidGlass)
                .disabled(options.experiment_disableLiquidGlass)
            SignZSettingsNote(text: .localized("This option force converts apps to try to use the new liquid glass redesign iOS 26 introduced, this may not work for all applications due to differing frameworks."))
        }
        }
    }

    private func toggle(_ title: String, icon: String, value: Binding<Bool>) -> some View {
        Group {
            SignZSettingsDivider()
            SignZSettingsToggle(title: title, icon: icon, isOn: value)
        }
    }

    private func picker<T: Hashable & LocalizedDescribable>(
        _ title: String, icon: String, selection: Binding<T>, values: [T]
    ) -> some View {
        SignZSettingsMenu(title: title, icon: icon, selection: selection, values: values, label: { $0.localizedDescription })
    }
}
