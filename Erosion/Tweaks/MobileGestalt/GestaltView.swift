//
//  GestaltView.swift
//  Erosion
//
//  Created by lunginspector on 8/14/26.
//

import SwiftUI

import UniformTypeIdentifiers
import UIKit
import CoreFoundation
import Darwin

struct GestaltView: View {
    @EnvironmentObject private var mgr: ErosionManager
    @StateObject private var store = GestaltStore.shared
    @AppStorage("mgOverrideGates") private var mgOverrideGates = false
    @AppStorage("mgWriteAtomically") private var mgWriteAtomically = true
    @AppStorage("mgWriteAltMethod") private var mgWriteAltMethod = false
    @AppStorage("autoRespring") var autoRespring = false
    @AppStorage("hasShownSheet") private var hasShownSheet = false
    @Environment(\.dismiss) private var dismiss
    
    @State private var mgSubtype = 0
    @State private var mgOgSubtype = 0
    @State private var mgOgDeviceName = ""
    @State private var mgEnableDeviceName = false
    @AppStorage("mgDeviceName") private var mgDeviceName = ""
    @AppStorage("ogMachineName") private var ogMachineName = ""
    @AppStorage("showRegionTweak") private var showRegionTweak = false
    @AppStorage("showCustomKeys") private var showCustomKeys = false
    @AppStorage("mgCustKeyArray") var customKeys: [MGCustomKey] = []
    @State private var mgProductType = ""
    
    @State private var hasLoadedGestalt = false
    @State private var showInfoSheet = false
    @State private var idiotButtonTimerComplete = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Picker("Subtype", selection: $mgSubtype) {
                            Text("Original (\(mgOgSubtype))").tag(mgOgSubtype)
                            if isDynamIslandHD() && doubleSysVrs() < 19.0 {
                                Text("Disable Dynamic Island").tag(2436)
                            }
                            Text("iPhone 14 Pro").tag(2436)
                            Text("iPhone 14 Pro Max").tag(2796)
                            Text("iPhone 15 Pro Max").tag(2976)
                            if doubleSysVrs() >= 18.0 {
                                Text("iPhone 16 Pro").tag(2622)
                                Text("iPhone 16 Pro Max").tag(2868)
                            }
                            if doubleSysVrs() >= 26.0 {
                                Text("iPhone Air").tag(2736)
                            }
                            if doubleSysVrs() >= 27.0 {
                                Text("iPhone 18 Pro Max").tag(2670)
                            }
                            if isHomeButtonHD() {
                                Text("iPhone X Gestures").tag(2436)
                            }
                        }
                        Spacer()
                        Button {
                            Alertinator.shared.alert(title: "Subtype Info", body: MGMsg.subtype)
                        } label: {
                            Image(systemName: "info.circle")
                                .frame(width: 24, height: 22)
                        }
                        .buttonStyle(.plain)
                    }
                    Toggle("Custom Device Name", isOn: $mgEnableDeviceName)
                    if mgEnableDeviceName {
                        TextField("Device Name", text: $mgDeviceName)
                    }
                } header: {
                    HeaderLabel("Artwork", symbol: "paintbrush.pointed")
                }
                
                if !isDynamIslandHD() || !isAODHD() || !isBootChimeHD() || !isChargeLimitHD() || mgOverrideGates {
                    Section {
                        if !isDynamIslandHD() || mgOverrideGates {
                            PlainToggle("Enable Dynamic Island", minVrs: 19.0, isOn: store.mgKeyBinding([MGKey.island]))
                        }
                        if !isAODHD() || mgOverrideGates {
                            PlainToggle("Enable AOD", minVrs: 18.0, isOn: store.mgKeyBinding([MGKey.AOD, MGKey.AOTime]))
                            if store.isEnabled([MGKey.AOD]) {
                                PlainToggle("Enable AOD Vibrancy", minVrs: 18.0, isOn: store.mgKeyBinding([MGKey.AODVibrancy]))
                            }
                        }
                        if !isBootChimeHD() || mgOverrideGates {
                            PlainToggle("Enable Charge Limit", minVrs: 17.0, isOn: store.mgKeyBinding([MGKey.chargeLim]))
                        }
                        if !isChargeLimitHD() || mgOverrideGates {
                            PlainToggle("Enable Boot Chime", isOn: store.mgKeyBinding([MGKey.bootChime]))
                        }
                    } header: {
                        HeaderLabel("Hardware Features", symbol: "gearshape")
                    }
                }
                
                Section {
                    PlainToggle("Enable Internal Install", infoType: .info, infoMessage: MGMsg.intInstall, isOn: store.mgKeyBinding([MGKey.intInstall]))
                    PlainToggle("Enable Internal Build", infoType: .info, infoMessage: MGMsg.intBuild, isOn: store.mgKeyBinding([MGKey.intBuild]))
                } header: {
                    HeaderLabel("Internal", symbol: "ant")
                }
                .disabled(store.isEnabled([MGKey.appIntell]))
                
                Section {
                    PlainToggle("Enable SRD UI", minVrs: 26.0, isOn: store.mgKeyBinding([MGKey.srd]))
                    if showRegionTweak {
                        PlainToggle("Disable Region Restrictions", isOn: store.mgRegionRestrictionsBinding())
                    }
                    if !isAppleIntellHD() || mgOverrideGates {
                        PlainToggle("Enable Apple Intelligence", minVrs: 18.1, isOn: store.mgKeyBinding([MGKey.appIntell]))
                            .onChange(of: store.mgKeyBinding([MGKey.appIntell]).wrappedValue) { (oldVal, newVal) in
                                if newVal {
                                    store.mgPullKeys([MGKey.intBuild, MGKey.intInstall])
                                }
                            }
                    }
                    HStack(spacing: 10) {
                        Picker("Spoofing", selection: $mgProductType) {
                            Text("Default").tag(ogMachineName)
                            if ogMachineName.contains("Pad") {
                                if doubleSysVrs() >= 17.4 {
                                    Text("iPad Pro 11-inch (M4)").tag("iPad16,3")
                                    Text("iPad Pro 11-inch (M4, Cellular)").tag("iPad16,4")
                                }
                                Text("iPad Pro 11-inch (4th Gen)").tag("iPad14,3")
                                Text("iPad Pro 11-inch (4th Gen, Cellular)").tag("iPad14,4")
                            } else {
                                Text("iPhone 15 Pro").tag("iPhone16,1")
                                Text("iPhone 15 Pro Max").tag("iPhone16,2")
                                if doubleSysVrs() >= 18.0 {
                                    Text("iPhone 16").tag("iPhone17,3")
                                    Text("iPhone 16 Plus").tag("iPhone17,4")
                                    Text("iPhone 16 Pro").tag("iPhone17,1")
                                    Text("iPhone 16 Pro Max").tag("iPhone17,2")
                                }
                                if doubleSysVrs() >= 19.0 {
                                    Text("iPhone 17").tag("iPhone18,3")
                                    Text("iPhone 17 Pro").tag("iPhone18,1")
                                    Text("iPhone 17 Pro Max").tag("iPhone18,2")
                                    Text("iPhone Air").tag("iPhone18,4")
                                }
                                if doubleSysVrs() >= 27.0 {
                                    Text("iPhone 18 Pro").tag("iPhone19,2")
                                    Text("iPhone 18 Pro Max").tag("iPhone19,3")
                                    Text("iPhone Duo").tag("iPhone19,4")
                                }
                            }
                        }
                        Button {
                            Alertinator.shared.alert(title: "Device Spoofing Info", body: isAppleIntellHD() ? MGMsg.spoofUseless : MGMsg.spoofAI)
                        } label: {
                            Image(systemName: "info.circle")
                                .frame(width: 24, height: 22)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    HeaderLabel("Eligibility", symbol: "flag")
                }
                
                Section {
                    if !isCrashDectHD() || mgOverrideGates {
                        PlainToggle("Crash Detection", isOn: store.mgKeyBinding([MGKey.crashDet]))
                    }
                    if !isPWMHD() || mgOverrideGates {
                        PlainToggle("Pulse Width Modulation", minVrs: 19.0, isOn: store.mgKeyBinding([MGKey.pwm]))
                    }
                    if ogMachineName.contains("iPhone") || mgOverrideGates {
                        PlainToggle("Apple Pencil", isOn: store.mgKeyBinding([MGKey.appPencil]))
                    }
                    if !isCamControlHD() || mgOverrideGates {
                        PlainToggle("Camera Control", minVrs: 18.0, isOn: store.mgKeyBinding([MGKey.camButton, MGKey.grapPefr]))
                    }
                    if !isActionButtonHD() || mgOverrideGates {
                        PlainToggle("Action Button", minVrs: 17.0, isOn: store.mgKeyBinding([MGKey.actButton]))
                    }
                    if isHomeButtonHD() || mgOverrideGates {
                        PlainToggle("Tap to Wake", isOn: store.mgKeyBinding([MGKey.tapToWake]))
                    }
                } header: {
                    HeaderLabel("Preference Bundles", symbol: "gear")
                }
                
                Section {
                    if machineName().contains("iPad") || mgOverrideGates {
                        PlainToggle("Enable Stage Manager", isOn: store.mgKeyBinding([MGKey.stageMgr]))
                    }
                    if store.strVal(forKey: MGKey.deviceClass) == "iPhone" || mgOverrideGates {
                        PlainToggle("Enable iPadOS UI", infoType: .warning, infoMessage: MGMsg.ipadOS, isOn: store.mgTrollPadBinding())
                    }
                    if ogMachineName.hasPrefix("iPhone") || machineName().hasPrefix("iPhone") || mgOverrideGates {
                        PlainToggle("Allow iPad Apps", infoType: .info, infoMessage: MGMsg.iPadApps, isOn: store.mgIPadAppsBinding())
                    }
                } header: {
                    HeaderLabel("iPadOS", symbol: "ipad")
                }

                if ogMachineName.hasPrefix("iPhone") || machineName().hasPrefix("iPhone") || mgOverrideGates {
                    Section {
                        LabeledContent("Original (saved backup)", value: subtypeLabel(mgOgSubtype))
                        LabeledContent("Loaded subtype", value: subtypeLabel(loadedDisplaySubtype))
                        LabeledContent("Selected subtype", value: subtypeLabel(mgSubtype))

                        Button("Use Original Display Subtype (Experimental)") {
                            mgSubtype = mgOgSubtype
                        }
                        .disabled(mgOgSubtype <= 0 || mgSubtype == mgOgSubtype)

                        if mgOgSubtype <= 0 {
                            Text("Unavailable: the saved backup has no valid artwork subtype.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } else if mgSubtype == mgOgSubtype {
                            Text("Already selected: the original subtype is currently selected. This button would not change anything.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Selects the saved subtype. Tap Apply to write the change.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }

                        NavigationLink {
                            DisplayDiagnosticsPage(makeReport: { makeDisplayDiagnostics() })
                        } label: {
                            Label("Display Analyzer", systemImage: "list.bullet.rectangle")
                        }
                    } header: {
                        HeaderLabel("iPadOS Display", symbol: "rectangle.expand.vertical")
                    } footer: {
                        Text("Test the original artwork subtype with iPadOS UI left enabled. Apply and respring to test. This may change the Dock or layout and is not a guaranteed window geometry fix. Diagnostics describe Erosion's own scene, not other apps.")
                    }
                }
            }
            .navigationTitle("MobileGestalt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            mgRevert()
                        } label: {
                            Label("Revert Tweaks", systemImage: "xmark")
                        }
                        
                        Button(role: .destructive) {
                            Alertinator.shared.alert(title: "Are you sure you'd like to reset MobileGestalt?", body: MGMsg.mgReset, actionLabel: "Confirm", action: {
                                do {
                                    try fm.removeItem(at: MGURL.savedGestaltURL)
                                    try fm.removeItem(at: MGURL.fsGestaltURL)
                                    store.mgCurrentDict = NSMutableDictionary()
                                    Alertinator.shared.alert(title: "Successfully reset MobileGestalt!", body: MGMsg.mgResetComp, showCancel: false, actionLabel: "Exit App", action: { exitinator() })
                                } catch {
                                    print("(mg) failed to reset mobilegestalt: \(error.localizedDescription)")
                                    Alertinator.shared.alert(title: "Failed to reset MobileGestalt!", body: AppMsg.opFailed)
                                }
                            })
                        } label: {
                            Label("Reset Gestalt", systemImage: "trash")
                        }
                        
                        Divider()
                        
                        if showCustomKeys {
                            NavigationLink(destination: CustomKeyView()) {
                                Label("Custom Keys", systemImage: "pencil")
                            }
                        }
                        
                        // tweak-specific settings
                        NavigationLink {
                            List {
                                Section {
                                    Toggle("Persist after Reboot", isOn: $mgWriteAtomically)
                                    if mgWriteAtomically {
                                        Toggle("Alternate Method", isOn: $mgWriteAltMethod)
                                    }
                                    Button("Reset Saved Gestalt", role: .destructive) {
                                        Alertinator.shared.alert(title: "Warning!", body: MGMsg.mgResetSavWarn, action: {
                                            try? fm.removeItem(at: MGURL.savedGestaltURL)
                                            let _ = mgLoadData()
                                        })
                                    }
                                } header: {
                                    HeaderLabel("Data", symbol: "loupe")
                                }
                                
                                Section {
                                    Button("Export Current Gestalt") {
                                        presentShareSheet(with: MGURL.fsGestaltURL)
                                    }
                                    Button("Export Original Gestalt") {
                                        presentShareSheet(with: MGURL.savedGestaltURL)
                                    }
                                }
                                
                                Section {
                                    PlainToggle("Show Hidden Tweaks", infoType: .warning, infoMessage: MGMsg.hidTweakWarn, isOn: $mgOverrideGates)
                                    Toggle("Show Custom Keys", isOn: $showCustomKeys)
                                } footer: {
                                    Text("When atomic writes are enabled, MobileGestalt will not revert after a reboot.")
                                }
                            }
                            .navigationTitle("Gestalt Settings")
                        } label: {
                            Label("Settings", systemImage: "gear")
                        }
                    } label: {
                        Label("Menu", systemImage: "ellipsis")
                            .labelStyle(.iconOnly)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Apply", role: .adaptiveConfirm) {
                        if !hasShownSheet {
                            showInfoSheet = true
                        } else {
                            mgApply()
                        }
                    }
                }
            }
            .sheet(isPresented: $showInfoSheet) {
                NavigationStack {
                    VStack {
                        InfoSheet(title: "Before you begin...") {
                            InfoSheetCell(title: "Important Warning!", symbol: "exclamationmark.triangle.fill", context: MGMsg.support)
                                .modifier(SectionPlatter())
                            InfoSheetCell(title: "Apple Intelligence (Classic)", symbol: "apple.intelligence", context: MGMsg.spoofAI)
                            InfoSheetCell(title: "iPadOS UI", symbol: "ipad", context: MGMsg.ipadOS)
                            InfoSheetCell(title: "Region Restrictions", symbol: "map", context: MGMsg.region)
                        } button: {
                            Button("Apply") {
                                showInfoSheet = false
                                hasShownSheet = true
                                idiotButtonTimerComplete = false
                                mgApply(isFromSheet: true)
                            }
                            .buttonStyle(ConfirmButtonStyle())
                            .padding(.horizontal, 30)
                            .padding(.bottom, device.userInterfaceIdiom == .pad ? 25 : 0)
                            .disabled(!idiotButtonTimerComplete)
                        }
                    }
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                            idiotButtonTimerComplete = true
                        }
                    }
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Cancel") {
                                showInfoSheet = false
                                idiotButtonTimerComplete = false
                            }
                        }
                    }
                }
            }
            .onAppear {
                // Returning from diagnostics must not discard unapplied edits.
                guard !hasLoadedGestalt else { return }
                store.mgCurrentDict = mgLoadData()
                hasLoadedGestalt = store.mgCurrentDict.count > 0
                let isWritable = fm.isWritableFile(atPath: MGURL.fsGestaltURL.path)
                if !isWritable {
                    let res = wq.grantAccess(path: MGURL.fsGestaltURL.deletingLastPathComponent().path)
                    if !res.0 {
                        Alertinator.shared.alert(title: "Failed to get write access to MobileGestalt!", body: "Tweaks will NOT apply. Maybe try restarting the app?")
                    }
                }
            }
        }
    }
    
    private var loadedDisplaySubtype: Int {
        let artwork = store.cacheExtra[MGKey.artwork] as? NSDictionary
        return artwork?["ArtworkDeviceSubType"] as? Int ?? 0
    }

    private func subtypeLabel(_ value: Int) -> String {
        value > 0 ? String(value) : "Unavailable"
    }

    @MainActor
    private func makeDisplayDiagnostics() -> String {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive }
            ?? scenes.first { $0.activationState == .foregroundInactive }
            ?? scenes.first { $0.windows.contains(where: { $0.isKeyWindow }) }
            ?? scenes.first
        let window = scene?.windows.first { $0.isKeyWindow }
            ?? scene?.windows.first
        let cache = store.cacheExtra
        let artwork = cache[MGKey.artwork] as? NSDictionary

        func describe(_ value: Any?) -> String {
            value.map { String(describing: $0) } ?? "Unavailable"
        }

        func sizeClass(_ value: UIUserInterfaceSizeClass) -> String {
            switch value {
            case .compact: return "Compact"
            case .regular: return "Regular"
            default: return "Unspecified"
            }
        }

        var lines = [
            "OS: \(UIDevice.current.systemVersion)",
            "Original model: \(ogMachineName)",
            "Reported model: \(machineName())",
            "UIKit idiom: \(UIDevice.current.userInterfaceIdiom.rawValue) (0 = phone, 1 = pad)",
            "Original artwork subtype: \(mgOgSubtype)",
            "Selected artwork subtype (pending Apply): \(mgSubtype)",
            "Loaded artwork subtype: \(describe(artwork?["ArtworkDeviceSubType"]))",
            "Loaded SupportedDeviceFamilies: \(describe(cache[MGKey.supportedDeviceFamilies]))",
            "Loaded enhanced multitasking: \(describe(cache[MGKey.stageMgr]))"
        ]

        func appendCacheReport(_ url: URL, title: String) {
            lines.append("")
            lines.append(title)
            do {
                let data = try Data(contentsOf: url)
                let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                guard let root = plist as? NSDictionary,
                      let extra = root["CacheExtra"] as? NSDictionary else {
                    lines.append("CacheExtra unavailable")
                    return
                }
                let traits = extra[MGKey.artwork] as? NSDictionary
                lines.append("Artwork subtype: \(describe(traits?["ArtworkDeviceSubType"]))")
                lines.append("Device families: \(describe(extra[MGKey.supportedDeviceFamilies]))")
                lines.append("Enhanced multitasking: \(describe(extra[MGKey.stageMgr]))")
                lines.append("iPad capability: \(describe(extra[MGKey.ipadosCacheEx[0]]))")
                lines.append("Device class: \(describe(extra[MGKey.deviceClass]))")
                lines.append("CacheData bytes: \((root["CacheData"] as? Data)?.count ?? 0)")
            } catch {
                lines.append("Read failed: \(error.localizedDescription)")
            }
        }

        appendCacheReport(MGURL.savedGestaltURL, title: "Saved backup (disk)")
        appendCacheReport(MGURL.fsGestaltURL, title: "Current MobileGestalt (disk)")
        lines.append("")
        lines.append("UIKit runtime (Erosion's own scene)")

        if let scene {
            let screen = scene.screen
            lines.append("Screen bounds: \(screen.bounds)")
            lines.append("Screen native bounds: \(screen.nativeBounds)")
            lines.append("Screen scale: \(screen.scale)")
            lines.append("Screen native scale: \(screen.nativeScale)")
            lines.append("Scene coordinate bounds: \(scene.coordinateSpace.bounds)")
            lines.append("Scene orientation: \(scene.interfaceOrientation.rawValue)")
            lines.append("Scene horizontal size class: \(sizeClass(scene.traitCollection.horizontalSizeClass))")
            lines.append("Scene vertical size class: \(sizeClass(scene.traitCollection.verticalSizeClass))")
        } else {
            lines.append("No foreground window scene.")
        }

        if let window {
            lines.append("Key window frame: \(window.frame)")
            lines.append("Key window bounds: \(window.bounds)")
            lines.append("Key window safe area: \(window.safeAreaInsets)")
        }

        lines.append("")
        lines.append(MGDisplayAnalyzer.report())
        return lines.joined(separator: "\n")
    }

    private func mgLoadData() -> NSMutableDictionary {
        do {
            let mgData = try Data(contentsOf: MGURL.fsGestaltURL)
            if !fm.fileExists(atPath: MGURL.savedGestaltURL.path) {
                try mgData.write(to: MGURL.savedGestaltURL)
                if let locale = Locale.current.region?.identifier {
                    showRegionTweak = locale != "US"
                }
            }
            
            if let ogDict = NSDictionary(contentsOf: MGURL.savedGestaltURL),
               let ogCacheExtra = ogDict["CacheExtra"] as? NSDictionary,
               let ogArtwork = ogCacheExtra[MGKey.artwork] as? NSDictionary {
                mgOgSubtype = ogArtwork["ArtworkDeviceSubType"] as? Int ?? 0
                mgOgDeviceName = ogArtwork["ArtworkDeviceProductDescription"] as? String ?? ""
            } else {
                throw "failed to get information from mobilegestalt"
            }
            
            guard let currentDict = NSMutableDictionary(contentsOf: MGURL.fsGestaltURL) else {
                throw "failed to get nsmutabledictionary from mobilegestalt"
            }
            
            if let cacheExtra = currentDict["CacheExtra"] as? NSDictionary,
               let artwork = cacheExtra[MGKey.artwork] as? NSDictionary {
                mgSubtype = artwork["ArtworkDeviceSubType"] as? Int ?? 0
                mgDeviceName = artwork["ArtworkDeviceProductDescription"] as? String ?? ""
                if mgDeviceName != mgOgDeviceName {
                    mgEnableDeviceName = true
                }
                mgProductType = cacheExtra[MGKey.prodType] as? String ?? machineName()
            }
            
            return currentDict
        } catch {
            print("(mg) failed to get mobilegestalt: \(error.localizedDescription)")
            Haptic.shared.play(.heavy)
            Alertinator.shared.alert(title: "Failed to get MobileGestalt!", body: "Tweaks will not work properly. Please leave this page.", showCancel: false, actionLabel: "Exit", action: { dismiss() })
        }
        
        return [:]
    }
    
    private func mgApply(isFromSheet: Bool = false) {
        do {
            let mgDictToApply = store.mgCurrentDict
            
            if let cacheExtra = mgDictToApply["CacheExtra"] as? NSMutableDictionary,
               let artwork = cacheExtra[MGKey.artwork] as? NSMutableDictionary {
                artwork["ArtworkDeviceSubType"] = mgSubtype
                if mgEnableDeviceName {
                    artwork["ArtworkDeviceProductDescription"] = mgDeviceName
                }
                cacheExtra[MGKey.prodType] = mgProductType
                // This array-valued key is managed by the dedicated iPad apps toggle.
                for item in customKeys where item.key != MGKey.supportedDeviceFamilies {
                    if item.isOn {
                        cacheExtra[item.key] = item.value
                    } else {
                        cacheExtra.removeObject(forKey: item.key)
                    }
                }
            } else {
                throw "failed to write keys to mobilegestalt!"
            }
            
            let data = try PropertyListSerialization.data(fromPropertyList: mgDictToApply, format: .binary, options: 0)
            let res = mgWrite(data)
            
            if res {
                print("[*] successfully overwrote mobilegestalt!")
                Haptic.shared.play(.soft)
                if autoRespring || isFromSheet {
                    mgr.shouldRespring = true
                } else {
                    Alertinator.shared.alert(title: "Successfully appiled MobileGestalt tweaks!", body: AppMsg.applied + (store.isEnabled([MGKey.appIntell]) ? " You'll have to reboot your device if you want to use Apple Intelligence." : ""), actionLabel: "Respring", action: { mgr.shouldRespring = true })
                }
            } else {
                throw "overwrite failed!"
            }
        } catch {
            print("(mg) failed to apply mobilegestalt: \(error.localizedDescription)")
            Alertinator.shared.alert(title: "Failed to apply MobileGestalt!", body: "Error: \(error.localizedDescription)")
        }
    }
    
    private func mgRevert() {
        do {
            guard let mgDictToApply = NSMutableDictionary(contentsOf: MGURL.savedGestaltURL) else {
                throw "failed to get mobilegestalt dict!"
            }
            
            let data = try PropertyListSerialization.data(fromPropertyList: mgDictToApply, format: .binary, options: 0)
            let res = mgWrite(data)
            
            if res {
                print("[*] successfully overwrote mobilegestalt!")
                Haptic.shared.play(.soft)
                if let dict = NSMutableDictionary(contentsOf: MGURL.savedGestaltURL) {
                    store.mgCurrentDict = dict
                }
                Alertinator.shared.alert(title: "Successfully reverted MobileGestalt tweaks!", body: MGMsg.revertComp)
            } else {
                throw "overwrite failed!"
            }
        } catch {
            print("(mg) failed to revert mobilegestalt: \(error.localizedDescription)")
            Alertinator.shared.alert(title: "Failed to revert MobileGestalt!", body: AppMsg.opFailed)
        }
    }
}

// Read-only diagnostics. Never writes the cache or changes runtime answers.
// Key mappings: https://github.com/PoomSmart/MGKeys/blob/db9cf77fa9d5330070b3dcb73fc1fd6a271fc421/mapping.h
private enum MGDisplayAnalyzer {
    private typealias CopyAnswer = @convention(c) (CFString, CFDictionary?) -> Unmanaged<CFTypeRef>?
    private static let keys: [(String, String)] = [
        ("MainScreenCanvasSizes", "ybGkijAwLTwevankfVzsDQ"),
        ("MainScreenStaticInfo", "oBbtJ8x+s1q0OkaiocPuog"),
        ("main-screen-width", "g7YQ1Djxh4YiKlEeaoGhzg"),
        ("main-screen-height", "OjzOua0LkOegX7pQdgMksw"),
        ("main-screen-class", "fdh+s6j3VijuyrK7xLjd7g"),
        ("main-screen-scale", "SNfDJgQFV2Xj7+WnozcJPw"),
        ("main-screen-pitch", "0l4wqBtWEAK1tOkeBHkU6Q"),
        ("main-screen-orientation", "1qDdT/85SS7sxriK0wIbbg"),
        ("MainDisplayRotation", "IIYjwu1lbAyGz5t0c4ECoA"),
        ("DeviceClassNumber", "mtrAoWJ3gsq+I90ZnQ0vQw"),
        ("DeviceClass", MGKey.deviceClass),
        ("ipad", MGKey.ipadosCacheEx[0]),
        ("SupportedDeviceFamilies", MGKey.supportedDeviceFamilies),
        ("DeviceSupportsEnhancedMultitasking", MGKey.stageMgr),
        ("DeviceSupportsSingleDisplayEnhancedMultitasking", "fbpzGGoBNcvDLt4LlZGnfA"),
        ("MedusaFloatingLiveAppCapability", "mG0AnH/Vy1veoqoLRAIgTA"),
        ("MedusaOverlayAppCapability", "UCG5MkVahJxG1YULbbd5Bg"),
        ("MedusaPinnedAppCapability", "ZYqko/XM5zD3XBfN5RmaXA"),
        ("MedusaPIPCapability", "nVh/gwNpy7Jv1NOk00CMrw"),
        ("ArtworkTraits", MGKey.artwork)
    ]

    private static func load(_ url: URL) throws -> NSDictionary {
        let data = try Data(contentsOf: url)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        guard let root = plist as? NSDictionary else {
            throw NSError(domain: "MGDisplayAnalyzer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid plist root"])
        }
        return root
    }

    private static func describe(_ value: Any?, depth: Int = 0) -> String {
        guard let value else { return "(absent or unavailable)" }
        if let data = value as? Data { return "<Data: \(data.count) bytes>" }
        guard depth < 4 else { return "<nested value>" }
        if let dict = value as? NSDictionary {
            let names = dict.allKeys.compactMap { $0 as? String }.sorted()
            let fields = names.prefix(64).map { key in
                "\(key): \(describe(dict[key], depth: depth + 1))"
            }
            return "{ " + fields.joined(separator: ", ") + (names.count > 64 ? ", …" : "") + " }"
        }
        if let array = value as? [Any] {
            return "[" + array.prefix(64).map { describe($0, depth: depth + 1) }.joined(separator: ", ") + (array.count > 64 ? ", …" : "") + "]"
        }
        return String(String(describing: value).prefix(512))
    }

    private static func equal(_ a: Any?, _ b: Any?) -> Bool {
        switch (a, b) {
        case (nil, nil): return true
        case let (a as NSObject, b as NSObject): return a.isEqual(b)
        default: return false
        }
    }

    private static func changedKeys(_ a: NSDictionary, _ b: NSDictionary) -> [String] {
        let names = Set(a.allKeys.compactMap { $0 as? String })
            .union(b.allKeys.compactMap { $0 as? String })
        return names.sorted().filter { !equal(a[$0], b[$0]) }
    }

    private static func appendByteDiff(_ a: Data, _ b: Data, to lines: inout [String]) {
        let left = Array(a), right = Array(b)
        let limit = min(left.count, right.count)
        var ranges: [Range<Int>] = []
        var start: Int?
        var count = 0
        for i in 0..<limit {
            if left[i] != right[i] {
                count += 1
                if start == nil { start = i }
            } else if let beginning = start {
                ranges.append(beginning..<i)
                start = nil
            }
        }
        if let start { ranges.append(start..<limit) }
        lines.append("Original/current bytes: \(left.count)/\(right.count)")
        lines.append("Changed overlapping bytes: \(count); contiguous ranges: \(ranges.count)")
        if left.count != right.count {
            lines.append("Length difference: \(right.count - left.count) bytes; trailing data not compared.")
        }
        for range in ranges.prefix(128) {
            lines.append(String(format: "Offset 0x%04X–0x%04X (%d–%d), length %d", range.lowerBound, range.upperBound - 1, range.lowerBound, range.upperBound - 1, range.count))
        }
        if ranges.count > 128 { lines.append("Additional ranges omitted.") }
        lines.append("Offsets only; raw bytes not exported. Offsets do not establish field semantics.")
    }

    static func report() -> String {
        var lines = ["=== MobileGestalt Display Analyzer ===",
                     "Read-only. Runtime answers are from this process and may be cached.",
                     "Missing cache entries are not necessarily false runtime answers."]
        let original: NSDictionary?
        let current: NSDictionary?
        do { original = try load(MGURL.savedGestaltURL) }
        catch { original = nil; lines.append("Original read failed: \(error.localizedDescription)") }
        do { current = try load(MGURL.fsGestaltURL) }
        catch { current = nil; lines.append("Current read failed: \(error.localizedDescription)") }
        let a = original?["CacheExtra"] as? NSDictionary
        let b = current?["CacheExtra"] as? NSDictionary

        let handle = dlopen("/usr/lib/libMobileGestalt.dylib", RTLD_LAZY | RTLD_LOCAL)
        let query: CopyAnswer?
        if let handle, let symbol = dlsym(handle, "MGCopyAnswer") {
            query = unsafeBitCast(symbol, to: CopyAnswer.self)
        } else {
            query = nil
            lines.append("MGCopyAnswer unavailable; disk comparisons still work.")
        }
        defer { if let handle { dlclose(handle) } }

        for (name, hashed) in keys {
            lines.append("")
            lines.append("[\(name)]")
            let old = a?[hashed] ?? a?[name]
            let new = b?[hashed] ?? b?[name]
            lines.append("  Backup: \(a == nil ? "(cache unavailable)" : describe(old))")
            lines.append("  Current: \(b == nil ? "(cache unavailable)" : describe(new))")
            if let query {
                let answer = query(name as CFString, nil)?.takeRetainedValue()
                lines.append("  Runtime: \(describe(answer))")
            } else {
                lines.append("  Runtime: (symbol unavailable)")
            }
        }

        lines.append("")
        lines.append("=== CacheExtra changes (key names only) ===")
        if let a, let b {
            let knownNames = Dictionary(uniqueKeysWithValues: keys.map { ($0.1, $0.0) })
            let changes = changedKeys(a, b)
            lines.append("Changed keys: \(changes.count)")
            for key in changes.prefix(256) {
                let kind = a[key] == nil ? "added" : (b[key] == nil ? "removed" : "modified")
                lines.append("\(kind): \(knownNames[key] ?? key)")
            }
            if changes.count > 256 { lines.append("Additional keys omitted.") }

            lines.append("")
            lines.append("=== ArtworkTraits changes ===")
            let old = a[MGKey.artwork] as? NSDictionary
            let new = b[MGKey.artwork] as? NSDictionary
            if let old, let new {
                let changes = changedKeys(old, new)
                lines.append("Changed fields: \(changes.count)")
                for key in changes.prefix(128) {
                    lines.append("\(key): \(describe(old[key])) -> \(describe(new[key]))")
                }
            } else {
                lines.append("ArtworkTraits missing in one or both caches.")
            }
        } else {
            lines.append("Both readable CacheExtra dictionaries are required.")
        }

        lines.append("")
        lines.append("=== CacheData byte differences ===")
        if let left = original?["CacheData"] as? Data, let right = current?["CacheData"] as? Data {
            appendByteDiff(left, right, to: &lines)
        } else {
            lines.append("Both CacheData blobs are required.")
        }
        return lines.joined(separator: "\n")
    }
}

@MainActor
private struct DisplayDiagnosticsPage: View {
    let makeReport: @MainActor () -> String
    @State private var report = ""

    var body: some View {
        ScrollView {
            Text(report.isEmpty ? "Collecting display diagnostics…" : report)
                .font(.system(.footnote, design: .monospaced))
                .foregroundStyle(Color.primary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .navigationTitle("Display Analyzer")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { refresh() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Copy") { UIPasteboard.general.string = report }
                    .disabled(report.isEmpty)
            }
            ToolbarItem(placement: .bottomBar) {
                Button("Refresh") { refresh() }
            }
        }
    }

    private func refresh() {
        let value = makeReport()
        report = value.isEmpty ? "No diagnostics returned. Tap Refresh to retry." : value
    }
}

#Preview {
    ContentView()
}
