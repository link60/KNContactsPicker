//
//  CNContact+Ext.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 22/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import UIKit
import Contacts

extension CNContact {
    
    func imageWithGradient(gradient: GradientColors, bounds: CGRect, scaled: Bool) -> UIImage? {
        let formatter = CNContactFormatter()
        let name = formatter.string(from: self)
        return UIImage.createWithGradientFromText(text: name?.initials ?? "",
                                                  gradient: gradient,
                                                  circular: true,
                                                  bounds: bounds,
                                                  shouldScale: scaled)
    }
    
    // The thumbnail of a fetched contact; the full-size image only if the caller provided it
    // (`userProvided` contacts). Reading a key that wasn't fetched raises an exception.
    func getImage() -> UIImage? {
        let data = (isKeyAvailable(CNContactThumbnailImageDataKey) ? thumbnailImageData : nil)
            ?? (isKeyAvailable(CNContactImageDataKey) ? imageData : nil)
        return data.flatMap { UIImage(data: $0) }
    }
    
    func getFullName(using formatter: CNContactFormatter) -> String {
        return formatter.string(from: self) ?? ""
    }
}

#endif
