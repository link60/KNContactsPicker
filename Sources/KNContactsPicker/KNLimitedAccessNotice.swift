//
//  KNLimitedAccessNotice.swift
//  KNContactsPicker
//

#if canImport(UIKit) && canImport(Contacts)
import SwiftUI
import ContactsUI

// Header of the list under limited access (iOS 18): only the shared contacts are shown.
// The system picker to share more isn't available on Mac Catalyst.
struct KNLimitedAccessNotice: View {
    let settings: KNPickerSettings
    let onShared: () -> Void
    @State private var isPickerPresented = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(settings.limitedAccessMessage)
                .font(.footnote)
                .foregroundStyle(.secondary)
            #if !targetEnvironment(macCatalyst)
            if #available(iOS 18.0, *) {
                Button(settings.limitedAccessShareButtonTitle) { isPickerPresented = true }
                    .font(.footnote.weight(.semibold))
                    .contactAccessPicker(isPresented: $isPickerPresented) { _ in onShared() }
            }
            #endif
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
#endif
