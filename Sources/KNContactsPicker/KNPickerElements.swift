//
//  KNContactPickerButtons.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 13/11/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit)
import UIKit

struct KNPickerElements {
    
    // Standard bar buttons: system style, pointer effect, inherited tint.
    static func selectButton(_ count: Int, action: Selector, target: UIViewController, settings: KNPickerSettings) -> UIBarButtonItem {
        let title = count > 0 ? String(format: settings.selectedContactsPickButtonTitle, count) : settings.defaultPickButtonTitle
        return UIBarButtonItem(title: title, style: .done, target: target, action: action)
    }
    
    static func selectAllButton(action: Selector, target: UIViewController, settings: KNPickerSettings) -> UIBarButtonItem {
        return UIBarButtonItem(title: settings.selectAllContactsButtonTitle, style: .plain, target: target, action: action)
    }
    
    static func clearButton(action: Selector, target: UIViewController, settings: KNPickerSettings) -> UIBarButtonItem {
        return UIBarButtonItem(title: settings.clearSelectionButtonTitle, style: .plain, target: target, action: action)
    }
    
    static func cancelButton(action: Selector, target: UIViewController) -> UIBarButtonItem {
        return UIBarButtonItem(barButtonSystemItem: .cancel, target: target, action: action)
    }
    
    static func pullToDismissAlert(count: Int, contactName: String, settings: KNPickerSettings, controller: KNContactsPickerController) -> UIAlertController {
        let message = (count > 1 && !contactName.isEmpty) ?
            String(format: settings.pullToDismissMessageMultipleContacts, contactName, count.advanced(by: -1)) :
            String(format: settings.pullToDismissMessageSingleContact, contactName)
        
        let alert = UIAlertController(title: settings.pullToDismissAlertTitle, message: message, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: settings.pullToDismissCompleteSelectionButtonTitle,
                                      style: .default) { _ in
                                        controller.presentationDelegate?.contactPickerDidSelect(controller)
        })
        
        alert.addAction(UIAlertAction(title: settings.pullToDismissDiscardSelectionButtonTitle,
                                      style: .destructive) { _ in
                                        controller.presentationDelegate?.contactPickerDidCancel(controller)
        })
        
        alert.addAction(UIAlertAction(title: settings.pullToDismissCancelButtonTitle,
                                      style: .cancel, handler: nil))
        
        return alert
    }
    
    static func searchResultsController(settings: KNPickerSettings, controller: KNContactsPickerController) -> UISearchController {
        
        let searchResultsController = UISearchController(searchResultsController: nil)
        searchResultsController.searchResultsUpdater = controller
        
        searchResultsController.hidesNavigationBarDuringPresentation = false
        searchResultsController.obscuresBackgroundDuringPresentation = false
        searchResultsController.navigationItem.largeTitleDisplayMode = .always
        searchResultsController.searchBar.placeholder = settings.searchBarPlaceholder
        
        controller.definesPresentationContext = true
        
        if #available(iOS 13.0, *) {
            
            let transparentAppearance = UINavigationBarAppearance().copy()
            transparentAppearance.configureWithTransparentBackground()
            
            searchResultsController.navigationItem.standardAppearance = transparentAppearance
            searchResultsController.navigationItem.compactAppearance = transparentAppearance
            searchResultsController.navigationItem.scrollEdgeAppearance = transparentAppearance
        }
        
        return searchResultsController
    }
}
#endif
