//
//  KNContactsPicker.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 24/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import UIKit
@preconcurrency import Contacts

open class KNContactsPicker: UINavigationController {
    
    var settings: KNPickerSettings = KNPickerSettings()
    // Retained until the picker closes, then released (`notifyDelegate`).
    var contactPickingDelegate: KNContactPickingDelegate?
    
    let contactPickerController = KNContactsPickerController(style: .insetGrouped)
    
    private var sortingOutcome: KNSortingOutcome? {
        didSet {
            self.contactPickerController.contacts = self.sortingOutcome?.sortedContacts ?? []
            self.contactPickerController.sortedContacts = self.sortingOutcome?.contactsSortedInSections ?? [:]
            self.contactPickerController.sections = self.sortingOutcome?.sections ?? []
            self.contactPickerController.tableView.reloadData()
            self.contactPickerController.tableView.backgroundView = nil
        }
    }
    
    override open func viewDidLoad() {
        super.viewDidLoad()
        self.fetchContacts()
        
        self.navigationBar.prefersLargeTitles = true
        
        contactPickerController.settings = settings
        contactPickerController.presentationDelegate = self
        
        self.presentationController?.delegate = contactPickerController
        self.viewControllers.append(contactPickerController)
    }
    
    convenience public init(delegate: KNContactPickingDelegate?, settings: KNPickerSettings) {
        self.init()
        self.contactPickingDelegate = delegate
        self.settings = settings
    }
    
    // One call per close: the delegate is released first.
    func notifyDelegate(_ call: (KNContactPickingDelegate) -> Void) {
        guard let delegate = contactPickingDelegate else { return }
        contactPickingDelegate = nil
        call(delegate)
    }
    
    func fetchContacts() {
        // `.userInitiated`: in `.background`, contactsd reads the store with throttled I/O
        // and the list can stay empty for seconds.
        let source = settings.pickerContactsSource
        let list = settings.pickerContactsList
        let sorting = settings.displayContactsSortedBy
        let condition = settings.conditionToDisplayContact
        DispatchQueue.global(qos: .userInitiated).async {
            switch source {
                case .userProvided:
                    self.display(KNContactUtils.sortContactsIntoSections(contacts: list, sortingType: sorting), limitedAccess: false)
                case .default:
                    KNContactsAuthorisation.requestAccess(conditionToEnableContact: condition) { result in
                        switch result {
                            case .success(let contacts):
                                self.display(KNContactUtils.sortContactsIntoSections(contacts: contacts, sortingType: sorting), limitedAccess: KNContactsAuthorisation.isLimited)
                            case .failure(.pendingAuthorisation):
                                break
                            case .failure(let reason):
                                DispatchQueue.main.async {
                                    self.dismiss(animated: true) {
                                        self.notifyDelegate { $0.contactPicker(didFailPicking: reason) }
                                    }
                                }
                        }
                    }
            }
        }
    }
    
    // From any queue.
    private nonisolated func display(_ outcome: KNSortingOutcome, limitedAccess: Bool) {
        // Fetched `CNContact`s are immutable (unlike `CNMutableContact`): safe to hand over.
        nonisolated(unsafe) let outcome = outcome
        DispatchQueue.main.async {
            self.sortingOutcome = outcome
            self.contactPickerController.showsLimitedAccessNotice = limitedAccess
        }
    }
}
#endif
