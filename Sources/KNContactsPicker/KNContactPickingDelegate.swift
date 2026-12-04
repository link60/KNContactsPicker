//
//  KNContactPickingDelegate.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 30/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(Contacts)
import Contacts

// Called on the main thread once the picker is dismissed, so the host can present:
// one method per close. The picker retains its delegate until then.
public protocol KNContactPickingDelegate: AnyObject {
    func contactPicker(didFailPicking error: Error)
    func contactPicker(didCancel error: Error)
    func contactPicker(didSelect contact: CNContact)
    func contactPicker(didSelect contacts: [CNContact])
}

public extension KNContactPickingDelegate {
    func contactPicker(didFailPicking error: Error) { }
    func contactPicker(didCancel error: Error) { }
    func contactPicker(didSelect contact: CNContact) { }
    func contactPicker(didSelect contacts: [CNContact]) { }
}
#endif
