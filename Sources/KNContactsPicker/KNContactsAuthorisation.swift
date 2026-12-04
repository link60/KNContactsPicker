//
//  KNContactsAuthorisation.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 22/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import Foundation
@preconcurrency import Contacts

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

enum KNContactsAuthorisation {
    typealias Completion = @Sendable (Result<[CNContact], KNContactFetchingError>) -> Void
    
    // Calls `completion` on the calling queue, or on the access request's one.
    static func requestAccess(conditionToEnableContact: @escaping KNFilteringPredicate, completion: @escaping Completion) {
        let store = CNContactStore()
        let status = CNContactStore.authorizationStatus(for: .contacts)
        switch status {
                
            case CNAuthorizationStatus.denied, CNAuthorizationStatus.restricted:
                return completion(.failure(.insufficientAccess))
                
            case CNAuthorizationStatus.notDetermined:
                // The store stays alive until the answer: the closure holds it.
                store.requestAccess(for: .contacts) { granted, _ in
                    granted ? fetchContacts(from: store, conditionToEnableContact: conditionToEnableContact, completion: completion) : completion(.failure(.accessNotGranted))
                }
                return completion(.failure(.pendingAuthorisation))
                
            case CNAuthorizationStatus.authorized:
                return fetchContacts(from: store, conditionToEnableContact: conditionToEnableContact, completion: completion)
                
            default:
                // `.limited` (iOS 18): only the contacts shared with the app, read like the others.
                guard isLimited(status) else { return completion(.failure(.unknownAuthorisation)) }
                return fetchContacts(from: store, conditionToEnableContact: conditionToEnableContact, completion: completion)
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
    
    private static func fetchContacts(from store: CNContactStore, conditionToEnableContact: KNFilteringPredicate, completion: Completion) {
        var allContacts = [CNContact]()
        let fetchRequestKeys = CNContactFetchRequest(keysToFetch: KNContactUtils.getBasicDisplayKeys())
        
        do {
            try store.enumerateContacts(with: fetchRequestKeys) { contact, _ in
                if conditionToEnableContact(contact) {
                    allContacts.append(contact)
                }
            }
            return completion(.success(allContacts))
        }
        
        catch {
            return completion(.failure(.fetchRequestFailed))
        }
    }
}
#endif
