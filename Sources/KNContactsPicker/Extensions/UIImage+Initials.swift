//
//  UIImage+Initials.swift
//  KINN
//
//  Created by Dragos-Robert Neagu on 16/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit)
import UIKit

public typealias GradientColors = (top: UIColor, bottom: UIColor)

extension UIImage {
    
    // Initials in white on a vertical gradient, `scale` being the screen's.
    static func createWithGradientFromText(text: String, gradient: GradientColors, circular: Bool, bounds: CGRect, scale: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        return UIGraphicsImageRenderer(bounds: bounds, format: format).image { rendererContext in
            let context = rendererContext.cgContext
            if circular {
                context.addPath(CGPath(ellipseIn: bounds, transform: nil))
                context.clip()
            }
            
            let colors = [gradient.top.cgColor, gradient.bottom.cgColor]
            if let cgGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil) {
                context.drawLinearGradient(cgGradient,
                                           start: CGPoint(x: bounds.midX, y: bounds.minY),
                                           end: CGPoint(x: bounds.midX, y: bounds.maxY),
                                           options: [])
            }
            
            let attributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.white,
                                                             .font: UIFont.boldSystemFont(ofSize: bounds.width * 0.4)]
            let textSize = text.size(withAttributes: attributes)
            let rect = CGRect(x: bounds.midX - textSize.width / 2, y: bounds.midY - textSize.height / 2, width: textSize.width, height: textSize.height)
            text.draw(in: rect, withAttributes: attributes)
        }
    }
}

#endif
