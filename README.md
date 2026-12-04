# KNContactsPicker

A customisable contact picker with search and multi-selection, close to ContactsUI's `CNContactPickerViewController`.

Fork of [dragosrobertn/KNContactsPicker](https://github.com/dragosrobertn/KNContactsPicker), maintained for the Howdy app.

# Installation

## CocoaPods
```ruby
pod 'KNContactsPicker', git: 'https://github.com/link60/KNContactsPicker.git', tag: '0.8.0'
```

## Swift Package Manager
`https://github.com/link60/KNContactsPicker.git`, from `0.8.0`.

## Requirements
- iOS 16+
- Swift 5.10+ (builds without warnings in the Swift 6 language mode)

# Features
- Three selection modes: single deselect (others are disabled after the first pick), single reselect, multiple
- Search, and selection while searching
- Sections and index, sorted with `localizedStandardCompare` (accents, case, numbers)
- Contact photo, initials or an image of yours
- A subtitle: email address, phone number, either one (`emailOrPhoneNumber`) or organisation name
- Disabled contacts, with an optional reason as their subtitle (`disabledContactSubtitle`)
- Limited access (iOS 18): a notice above the list and a button to share more contacts (iPhone and iPad)
- Dynamic Type, Dark Mode, VoiceOver, system bar buttons and the app's tint
- Cancel button and Escape key; with a selection, Cancel or a swipe down asks what to do with it

Add `NSContactsUsageDescription` to your `Info.plist`. When access is denied, the picker closes and calls
`contactPicker(didFailPicking:)`: check `CNContactStore.authorizationStatus(for: .contacts)` before presenting it.

# How to use

## The delegate
Called on the main thread **once the picker is dismissed**, so you can present from the host:
**one method per close**. The picker retains its delegate until then, so you needn't keep it yourself.

```swift
extension ViewController: KNContactPickingDelegate {
    func contactPicker(didFailPicking error: Error) { }   // KNContactFetchingError
    func contactPicker(didCancel error: Error) { }        // KNContactFetchingError.userCancelled
    func contactPicker(didSelect contact: CNContact) { }
    func contactPicker(didSelect contacts: [CNContact]) { }
}
```

## The settings
`conditionToDisplayContact` runs off the main thread: the predicates are `@Sendable`, so give them a
snapshot rather than `self`.

```swift
var settings = KNPickerSettings()
settings.pickerTitle = "Pick"
settings.selectionMode = .multiple
settings.subtitleDisplayInfo = .emailOrPhoneNumber
settings.conditionToDisplayContact = { !$0.emailAddresses.isEmpty || !$0.phoneNumbers.isEmpty }

let members = Set(members.map(\.identifier))
settings.conditionToDisableContact = { members.contains($0.identifier) }
settings.disabledContactSubtitle = "Already a member"

settings.limitedAccessMessage = "Only the contacts shared with the app are shown."
settings.limitedAccessShareButtonTitle = "Share More Contacts"
```

## Presenting
```swift
present(KNContactsPicker(delegate: self, settings: settings), animated: true)
```
