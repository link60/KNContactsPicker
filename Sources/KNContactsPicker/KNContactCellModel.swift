//
//  KNContactCellModel.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 14/01/2020.
//  Copyright © 2020 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import Contacts
import UIKit

struct KNContactCellModel {
    private var contact: CNContact
    private var settings: KNPickerSettings
    private var formatter: CNContactFormatter
    private var imageCache: NSCache<NSString, UIImage>?
    
    init(contact: CNContact, settings: KNPickerSettings, formatter: CNContactFormatter, imageCache: NSCache<NSString, UIImage>? = nil) {
        self.contact = contact
        self.settings = settings
        self.formatter = formatter
        self.imageCache = imageCache
    }
    
    func getName() -> String {
        return contact.getFullName(using: formatter)
    }
    
    func getImage(with bounds: CGRect, scale: CGFloat) -> UIImage? {
        let key = contact.identifier as NSString
        if let image = imageCache?.object(forKey: key) { return image }
        let image = makeImage(with: bounds, scale: scale)
        if let image = image { imageCache?.setObject(image, forKey: key) }
        return image
    }
    
    private func makeImage(with bounds: CGRect, scale: CGFloat) -> UIImage? {
        let initialsBgColors = settings.contactInitialsBackgroundColor
        let userProvidedImage = settings.contactCellUserProvidedImage
        let order = settings.contactCellImageOptionOrder
        
        var image: UIImage?
        for item in order {
            if image == nil {
                if item == .contactImage {
                    image = contact.getImage()
                }
                if item == .initials {
                    image = contact.imageWithGradient(gradient: initialsBgColors, bounds: bounds, scale: scale, formatter: formatter)
                }
                if item == .userProvidedImage {
                    image = userProvidedImage
                }
            } else {
                break
            }
        }
        
        return image
        
    }
    
    func getSubtitle() -> String {
        if let reason = settings.disabledContactSubtitle, settings.conditionToDisableContact(contact) { return reason }
        let subtitleOption = settings.subtitleDisplayInfo
        switch subtitleOption {
        case .none:
            return ""
        case .organizationName:
            return contact.organizationName
        case .phoneNumber:
            return getFirstPhoneNumber()
        case .emailAddress:
            return getFirstEmailAddress()
        case .emailOrPhoneNumber:
            let email = getFirstEmailAddress()
            return email.isEmpty ? getFirstPhoneNumber() : email
        }
    }
    
    private func getFirstPhoneNumber() -> String {
        return self.contact.phoneNumbers.compactMap { String($0.value.stringValue) }.first ?? ""
    }
    
    private func getFirstEmailAddress() -> String {
         return self.contact.emailAddresses.compactMap { String($0.value) }.first ?? ""
    }
    
}
#endif
