//
//  KNContactsPicker.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 24/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import UIKit
import Contacts

open class KNContactsPicker: UINavigationController {
    
    var settings: KNPickerSettings = KNPickerSettings()
    weak var contactPickingDelegate: KNContactPickingDelegate!
    private var contacts: [CNContact] = []
    
    let contactPickerController = KNContactsPickerController(style: .insetGrouped)
    
    // Set on the main thread.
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
        self.navigationItem.largeTitleDisplayMode = .always
        
        contactPickerController.settings = settings
        contactPickerController.delegate = contactPickingDelegate
        contactPickerController.presentationDelegate = self
        
        self.presentationController?.delegate = contactPickerController
        self.viewControllers.append(contactPickerController)
    }
    
    convenience public init(delegate: KNContactPickingDelegate?, settings: KNPickerSettings) {
        self.init()
        self.contactPickingDelegate = delegate
        self.settings = settings
    }
    
    func fetchContacts() {
        // Read on the main thread, used on a global queue. `.userInitiated`: in `.background`,
        // contactsd reads the store with throttled I/O and the list can stay empty for seconds.
        let settings = self.settings
        DispatchQueue.global(qos: .userInitiated).async {
            switch settings.pickerContactsSource {
                case .userProvided:
                    self.display(KNContactUtils.sortContactsIntoSections(contacts: settings.pickerContactsList, sortingType: settings.displayContactsSortedBy), limitedAccess: false)
                case .default:
                    self.requestAndSortContacts(settings: settings)
            }
        }
    }
    
    private func display(_ outcome: KNSortingOutcome, limitedAccess: Bool) {
        DispatchQueue.main.async {
            self.sortingOutcome = outcome
            self.contactPickerController.showsLimitedAccessNotice = limitedAccess
        }
    }
    
    private func requestAndSortContacts(settings: KNPickerSettings) {
        KNContactsAuthorisation.requestAccess(conditionToEnableContact: settings.conditionToDisplayContact) { rst in
            switch rst {
                case .success(let resultContacts):
                    self.display(KNContactUtils.sortContactsIntoSections(contacts: resultContacts, sortingType: settings.displayContactsSortedBy), limitedAccess: KNContactsAuthorisation.isLimited)
                    
                case .failure(let failureReason):
                    if failureReason != .pendingAuthorisation {
                        DispatchQueue.main.async {
                            self.dismiss(animated: true, completion: {
                                self.contactPickingDelegate?.contactPicker(didFailPicking: failureReason)
                            })
                        }
                    }
            }
        }
        
    }
    
}
#endif
