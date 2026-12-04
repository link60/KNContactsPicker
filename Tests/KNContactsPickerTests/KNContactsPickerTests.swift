import XCTest
import Contacts
@testable import KNContactsPicker

final class KNContactsPickerTests: XCTestCase {

    private func contact(_ given: String, _ family: String, organization: String = "", emails: [String] = [], phones: [String] = []) -> CNContact {
        let contact = CNMutableContact()
        contact.givenName = given
        contact.familyName = family
        contact.organizationName = organization
        contact.emailAddresses = emails.map { CNLabeledValue(label: CNLabelHome, value: $0 as NSString) }
        contact.phoneNumbers = phones.map { CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: $0)) }
        return contact.copy() as! CNContact
    }

    private func names(_ contacts: [CNContact]) -> [String] {
        contacts.map { [$0.givenName, $0.familyName, $0.organizationName].filter { !$0.isEmpty }.joined(separator: " ") }
    }

    func testSortByFamilyNameIgnoresCaseAndAccentsAndPutsOthersLast() {
        let contacts = [
            contact("Émile", "Zéphir"),
            contact("", "", organization: "3 Suisses"),
            contact("Élodie", "Ébrard"),
            contact("Paul", "de Valmont"),
            contact("", "", emails: ["nameless@example.invalid"]),
            contact("Anna", "dupont"),
            contact("Bruno", "Ébrard"),
            contact("Ægir", ""),
        ]

        let outcome = KNContactUtils.sortContactsIntoSections(contacts: contacts, sortingType: .familyName)

        XCTAssertEqual(names(outcome.sortedContacts), ["Ægir", "Paul de Valmont", "Anna dupont", "Bruno Ébrard", "Élodie Ébrard", "Émile Zéphir", "", "3 Suisses"])
        XCTAssertEqual(outcome.sections, ["A", "D", "E", "Z", "#"])
        XCTAssertEqual(names(outcome.contactsSortedInSections["E"] ?? []), ["Bruno Ébrard", "Élodie Ébrard"])
        XCTAssertEqual(names(outcome.contactsSortedInSections["#"] ?? []), ["", "3 Suisses"])
    }

    func testSortByGivenName() {
        let contacts = [contact("zoé", "Martin"), contact("Élodie", "Petit"), contact("", "Ørsted"), contact("Ana", "Roux")]

        let outcome = KNContactUtils.sortContactsIntoSections(contacts: contacts, sortingType: .givenName)

        XCTAssertEqual(names(outcome.sortedContacts), ["Ana Roux", "Élodie Petit", "Ørsted", "zoé Martin"])
        XCTAssertEqual(outcome.sections, ["A", "E", "O", "Z"])
    }

    func testSectionTitles() {
        XCTAssertEqual(KNContactUtils.sectionTitle(for: "élodie"), "E")
        XCTAssertEqual(KNContactUtils.sectionTitle(for: "Ægir"), "A")
        XCTAssertEqual(KNContactUtils.sectionTitle(for: "Šimek"), "S")
        XCTAssertEqual(KNContactUtils.sectionTitle(for: "118 712"), "#")
        XCTAssertEqual(KNContactUtils.sectionTitle(for: ""), "#")
    }

    func testSearchIgnoresAccentsAndCaseAndKeepsOrder() {
        let contacts = [contact("Hélène", "Martin"), contact("Paul", "Helene"), contact("Ana", "Roux")]

        let found = KNContactUtils.filter(contacts, searchText: "helene", formatter: CNContactFormatter())

        XCTAssertEqual(names(found), ["Hélène Martin", "Paul Helene"])
    }

    func testSearchMatchesEmailAndPhoneDigits() {
        let contacts = [
            contact("Ana", "Roux", emails: ["ana.roux@example.invalid"]),
            contact("Paul", "Petit", phones: ["06 39 98 00 02"]),
            contact("Léa", "Moreau", phones: ["01 23 45 67 89"]),
        ]
        let formatter = CNContactFormatter()

        XCTAssertEqual(names(KNContactUtils.filter(contacts, searchText: "roux@", formatter: formatter)), ["Ana Roux"])
        XCTAssertEqual(names(KNContactUtils.filter(contacts, searchText: "0639", formatter: formatter)), ["Paul Petit"])
        XCTAssertEqual(names(KNContactUtils.filter(contacts, searchText: "06.39.98", formatter: formatter)), ["Paul Petit"])
        // Digits in a name search don't match phone numbers.
        XCTAssertEqual(names(KNContactUtils.filter(contacts, searchText: "Paul 45", formatter: formatter)), [])
        XCTAssertEqual(KNContactUtils.filter(contacts, searchText: "  ", formatter: formatter).count, 3)
    }

    func testSubtitleEmailOrPhoneNumber() {
        var settings = KNPickerSettings()
        settings.subtitleDisplayInfo = .emailOrPhoneNumber
        let formatter = CNContactFormatter()

        let both = contact("Ana", "Roux", emails: ["ana@example.invalid"], phones: ["06 39 98 00 02"])
        let phoneOnly = contact("Paul", "Petit", phones: ["06 39 98 00 02"])
        let neither = contact("Léa", "Moreau")

        XCTAssertEqual(KNContactCellModel(contact: both, settings: settings, formatter: formatter).getSubtitle(), "ana@example.invalid")
        XCTAssertEqual(KNContactCellModel(contact: phoneOnly, settings: settings, formatter: formatter).getSubtitle(), "06 39 98 00 02")
        XCTAssertEqual(KNContactCellModel(contact: neither, settings: settings, formatter: formatter).getSubtitle(), "")
    }

    func testDisabledContactSubtitleReplacesTheSubtitle() {
        var settings = KNPickerSettings()
        settings.subtitleDisplayInfo = .emailOrPhoneNumber
        settings.conditionToDisableContact = { $0.emailAddresses.contains { $0.value == "member@example.invalid" } }
        let formatter = CNContactFormatter()
        let member = contact("Ana", "Roux", emails: ["member@example.invalid"])
        let other = contact("Paul", "Petit", emails: ["paul@example.invalid"])

        XCTAssertEqual(KNContactCellModel(contact: member, settings: settings, formatter: formatter).getSubtitle(), "member@example.invalid")
        settings.disabledContactSubtitle = "Already a member"
        XCTAssertEqual(KNContactCellModel(contact: member, settings: settings, formatter: formatter).getSubtitle(), "Already a member")
        XCTAssertEqual(KNContactCellModel(contact: other, settings: settings, formatter: formatter).getSubtitle(), "paul@example.invalid")
    }

    private final class Delegate: KNContactPickingDelegate {}

    @MainActor
    func testThePickerRetainsItsDelegateUntilItsOnlyCall() {
        var delegate: Delegate? = Delegate()
        weak let weakDelegate = delegate
        let picker = KNContactsPicker(delegate: delegate, settings: KNPickerSettings())
        delegate = nil
        XCTAssertNotNil(weakDelegate, "retained until the picker closes")

        var calls = 0
        picker.notifyDelegate { _ in calls += 1 }
        picker.notifyDelegate { _ in calls += 1 }
        XCTAssertEqual(calls, 1)
        XCTAssertNil(weakDelegate, "released after its call")
    }
}
