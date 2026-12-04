//
//  KNContactsPicker+PresentationDelegate.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 14/01/2020.
//  Copyright © 2020 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import Foundation

extension KNContactsPicker: KNContactsPickerControllerPresentationDelegate {
    
    // The delegate is called once the picker is dismissed, so it can present on the host.
    
    func contactPickerDidCancel(_ picker: KNContactsPickerController) {
        self.dismiss(animated: true, completion: {
            self.notifyCancel()
        })
    }
    
    func contactPickerWasDismissed(_ picker: KNContactsPickerController) {
        self.notifyCancel()
    }
    
    func contactPickerNeedsReload(_ picker: KNContactsPickerController) {
        self.fetchContacts()
    }
    
    func contactPickerDidSelect(_ picker: KNContactsPickerController) {
        let contacts = picker.getSelectedContacts()
        
        self.dismiss(animated: true, completion: {
            switch contacts.count {
                case 0:
                    self.notifyCancel()
                case 1:
                    self.contactPickingDelegate?.contactPicker(didSelect: contacts[0])
                default:
                    self.contactPickingDelegate?.contactPicker(didSelect: contacts)
            }
        })
    }
    
    private func notifyCancel() {
        self.contactPickingDelegate?.contactPicker(didCancel: KNContactFetchingError.userCancelled)
    }
}
#endif
