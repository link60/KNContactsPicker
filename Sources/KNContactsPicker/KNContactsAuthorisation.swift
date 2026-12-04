//
//  KNContactsAuthorisation.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 22/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import UIKit
import Contacts

public enum KNContactFetchingError: Error {
    // When access was already requested but denied
    case insufficientAccess
    
    // When user was just asked for access but they denied
    case accessNotGranted
    
    // The authorisation status is unknown
    case unknownAuthorisation
    
    // Waiting for user actions
    case pendingAuthorisation
    
    // The fetching
    case fetchRequestFailed
    
    //
    case userCancelled
}

class KNContactsAuthorisation {
    static let contactStore = CNContactStore()
    
    static func requestAccess(conditionToEnableContact: @escaping KNFilteringPredicate, completion: @escaping ((Result<[CNContact], KNContactFetchingError>) -> Void)) {
        
        let status = CNContactStore.authorizationStatus(for: .contacts)
        switch status {
                
            case CNAuthorizationStatus.denied, CNAuthorizationStatus.restricted:
                return completion(.failure(.insufficientAccess))
                
            case CNAuthorizationStatus.notDetermined:
                contactStore.requestAccess(for: .contacts, completionHandler: { (granted, error) -> Void in
                    granted ? KNContactsAuthorisation.requestAccess(conditionToEnableContact: conditionToEnableContact, completion: completion) : completion(.failure(.accessNotGranted))
                })
                return completion(.failure(.pendingAuthorisation))
                
            case CNAuthorizationStatus.authorized:
                return fetchContacts(conditionToEnableContact: conditionToEnableContact, completion: completion)
                
            default:
                // `.limited` (iOS 18): only the contacts shared with the app, read like the others.
                guard isLimited(status) else { return completion(.failure(.unknownAuthorisation)) }
                return fetchContacts(conditionToEnableContact: conditionToEnableContact, completion: completion)
        }
        
    }
    
    static var isLimited: Bool {
        isLimited(CNContactStore.authorizationStatus(for: .contacts))
    }
    
    private static func isLimited(_ status: CNAuthorizationStatus) -> Bool {
        if #available(iOS 18.0, *) {
            return status == .limited
        }
        return false
    }
    
    private static func fetchContacts(conditionToEnableContact: KNFilteringPredicate, completion: ((Result<[CNContact], KNContactFetchingError>) -> Void)) {
        var allContacts = [CNContact]()
        let fetchRequestKeys = CNContactFetchRequest(keysToFetch: KNContactUtils.getBasicDisplayKeys())
        
        do {
            try self.contactStore.enumerateContacts(with: fetchRequestKeys, usingBlock: { (contact, stop) -> Void in
                if conditionToEnableContact(contact) {
                    allContacts.append(contact)
                }
            })
            return completion(.success(allContacts))
        }
        
        catch {
            return completion(.failure(.fetchRequestFailed))
        }
    }
    
    static func checkAuthorisationStatus() -> CNAuthorizationStatus {
        return CNContactStore.authorizationStatus(for: .contacts)
    }
}
#endif
