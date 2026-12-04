//
//  ContactsUtils.swift
//  KINN
//
//  Created by Dragos-Robert Neagu on 20/12/2018.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if os(iOS)
import Contacts

typealias KNSortingOutcome = (sections: [String], sortedContacts: [CNContact], contactsSortedInSections: [String: [CNContact]])

public typealias KNFilteringPredicate = (_ contact: CNContact) -> Bool

struct KNContactUtils {
    
    static func getContactsKeyDescriptors() -> [CNKeyDescriptor] {
        var array = self.getAllContactsKeys() as [CNKeyDescriptor]
        array.append(CNContactFormatter.descriptorForRequiredKeys(for: .fullName))
        return array
    }
    
    static func getBasicDisplayKeys() -> [CNKeyDescriptor] {
        var array = [
            CNContactIdentifierKey,
            CNContactFamilyNameKey,
            CNContactGivenNameKey,
            CNContactImageDataAvailableKey,
            CNContactThumbnailImageDataKey,
            CNContactEmailAddressesKey,
            CNContactPhoneNumbersKey,
            CNContactOrganizationNameKey
            ] as [CNKeyDescriptor]
        
        array.append(CNContactFormatter.descriptorForRequiredKeys(for: .fullName))
        return array
    }
    
    static func getAllContactsKeys() -> [String] {
        return [
            //                CNContactNoteKey,
            CNContactTypeKey,
            CNContactDatesKey,
            CNContactUrlAddressesKey,
            CNContainerTypeKey,
            CNContainerNameKey,
            CNContainerIdentifierKey,
            CNContactRelationsKey,
            CNContactSocialProfilesKey,
            CNContactPhoneticOrganizationNameKey,
            CNContactInstantMessageAddressesKey,
            CNContactGivenNameKey,
            CNContactMiddleNameKey,
            CNContactFamilyNameKey,
            CNContactPreviousFamilyNameKey,
            CNContactPostalAddressesKey,
            CNContactPhoneNumbersKey,
            CNContactNameSuffixKey,
            CNContactNicknameKey,
            CNContactOrganizationNameKey,
            CNContactDepartmentNameKey,
            CNContactJobTitleKey,
            CNContactPhoneticGivenNameKey,
            CNContactPhoneticFamilyNameKey,
            CNContactPhoneticMiddleNameKey,
            CNContactImageDataAvailableKey,
            CNContactImageDataKey,
            CNContactThumbnailImageDataKey,
            CNContactEmailAddressesKey,
            CNContactBirthdayKey,
            CNContactNonGregorianBirthdayKey
        ]
    }
    
    static let otherSectionTitle = "#"
    
    // Sorted with `localizedStandardCompare` (accents, case and numbers as people expect).
    // A contact without the sorting name falls back to the other name, then to the organisation.
    // Sections: the first letter without accent nor case, "#" (digits, symbols, no name) last.
    static func sortContactsIntoSections(contacts: [CNContact], sortingType: KNContactSortingOption) -> KNSortingOutcome {
        let sorted = contacts
            .map { contact -> (contact: CNContact, key: (primary: String, secondary: String), section: String) in
                let key = sortingKey(for: contact, sortingType: sortingType)
                return (contact, key, sectionTitle(for: key.primary))
            }
            .sorted { lhs, rhs in
                let lhsOther = lhs.section == otherSectionTitle, rhsOther = rhs.section == otherSectionTitle
                if lhsOther != rhsOther { return rhsOther }
                let primary = lhs.key.primary.localizedStandardCompare(rhs.key.primary)
                if primary != .orderedSame { return primary == .orderedAscending }
                return lhs.key.secondary.localizedStandardCompare(rhs.key.secondary) == .orderedAscending
            }
        
        var sections: [String] = []
        var contactsInSections: [String: [CNContact]] = [:]
        for item in sorted {
            if contactsInSections[item.section] == nil { sections.append(item.section) }
            contactsInSections[item.section, default: []].append(item.contact)
        }
        return (sections, sorted.map { $0.contact }, contactsInSections)
    }
    
    static func sortingKey(for contact: CNContact, sortingType: KNContactSortingOption) -> (primary: String, secondary: String) {
        let names = sortingType == .familyName ? (contact.familyName, contact.givenName) : (contact.givenName, contact.familyName)
        if !names.0.isEmpty { return (names.0, names.1) }
        if !names.1.isEmpty { return (names.1, "") }
        return (contact.isKeyAvailable(CNContactOrganizationNameKey) ? contact.organizationName : "", "")
    }
    
    // "É" → "E", "Æ" → "A", "ø" → "O"; a letter of another script keeps its own section.
    static func sectionTitle(for name: String) -> String {
        guard let first = name.first else { return otherSectionTitle }
        let latin = String(first).applyingTransform(StringTransform("Latin-ASCII"), reverse: false) ?? String(first)
        guard let letter = latin.first, letter.isLetter else { return otherSectionTitle }
        return String(letter).uppercased()
    }
    
    // Name and email addresses with `localizedStandardContains` ("helene" finds "Hélène");
    // phone numbers by digits when the text looks like a number. The order is kept.
    static func filter(_ contacts: [CNContact], searchText: String, formatter: CNContactFormatter) -> [CNContact] {
        let text = searchText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return contacts }
        let digits = text.filter { $0.isNumber }
        let looksLikeNumber = !digits.isEmpty && text.allSatisfy { $0.isNumber || " +-().".contains($0) }
        
        return contacts.filter { contact in
            if contact.getFullName(using: formatter).localizedStandardContains(text) { return true }
            if contact.isKeyAvailable(CNContactEmailAddressesKey),
               contact.emailAddresses.contains(where: { ($0.value as String).localizedStandardContains(text) }) { return true }
            if looksLikeNumber, contact.isKeyAvailable(CNContactPhoneNumbersKey),
               contact.phoneNumbers.contains(where: { $0.value.stringValue.filter { $0.isNumber }.contains(digits) }) { return true }
            return false
        }
    }
}


public enum KNContactSortingOption {
    case familyName
    case givenName
}
#endif
