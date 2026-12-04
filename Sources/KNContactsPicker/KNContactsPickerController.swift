//
//  KNContactsTableViewController.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 22/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit) && canImport(Contacts)
import UIKit
import Contacts
import SwiftUI

protocol KNContactsPickerControllerPresentationDelegate: AnyObject {
    func contactPickerDidCancel(_ picker: KNContactsPickerController)
    func contactPickerDidSelect(_ picker: KNContactsPickerController)
    // Swiped down without a selection: already dismissed.
    func contactPickerWasDismissed(_ picker: KNContactsPickerController)
    // More contacts were shared with the app (limited access).
    func contactPickerNeedsReload(_ picker: KNContactsPickerController)
}

class KNContactsPickerController: UITableViewController {
    public var settings: KNPickerSettings = KNPickerSettings()
    public weak var delegate: KNContactPickingDelegate?
    public weak var presentationDelegate: KNContactsPickerControllerPresentationDelegate?
    
    private let CELL_ID = "KNContactCell"
    private let formatter =  CNContactFormatter()
    // Decoded thumbnails and drawn initials, by contact identifier.
    private let imageCache = NSCache<NSString, UIImage>()
    
    var searchResultsController: UISearchController?
    var contacts: [CNContact] = []
    var filteredContacts: [CNContact] = []
    var sortedContacts: [String: [CNContact]] = [:]
    var sections: [String] = []
    
    // Limited access (iOS 18): a notice above the list.
    var showsLimitedAccessNotice = false {
        didSet {
            if showsLimitedAccessNotice != oldValue { self.updateLimitedAccessNotice() }
        }
    }
    private var limitedAccessNotice: UIHostingController<KNLimitedAccessNotice>?
    
    private var selectedContacts: Set<CNContact> = [] {
        willSet(newValue) {
            self.configureButtons(count: newValue.count)
        }
        didSet{
            // Selection and disabled states of the visible rows; the others are set when shown.
            self.tableView.reconfigureRows(at: self.tableView.indexPathsForVisibleRows ?? [])
        }
    }
    
    var shouldDisableSelection: Bool {
        get { return settings.selectionMode == .singleDeselectOthers && selectedContacts.count == 1 }
    }
    
    var isSearchBarEmpty: Bool {
        return searchResultsController?.searchBar.text?.isEmpty ?? true
    }
    
    var isFiltering: Bool {
        return (searchResultsController?.isActive ?? false) && !isSearchBarEmpty
    }
    
    override open func viewDidLoad() {
        super.viewDidLoad()
        
        self.tableView.register(KNContactCell.self, forCellReuseIdentifier: CELL_ID)
        self.navigationItem.largeTitleDisplayMode = .always
        self.navigationItem.title = settings.pickerTitle
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 60
        
        self.searchResultsController = KNPickerElements.searchResultsController(settings: settings, controller: self)
        self.navigationItem.searchController = searchResultsController
        self.navigationItem.largeTitleDisplayMode = .always
        self.navigationItem.hidesSearchBarWhenScrolling = false
        
        self.configureButtons(count: self.selectedContacts.count)
        
        // Until the contacts are loaded: `KNContactsPicker` removes it.
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.startAnimating()
        self.tableView.backgroundView = spinner
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.sizeLimitedAccessNotice()
    }
    
    private func updateLimitedAccessNotice() {
        if let notice = limitedAccessNotice {
            notice.willMove(toParent: nil)
            self.tableView.tableHeaderView = nil
            notice.removeFromParent()
            self.limitedAccessNotice = nil
        }
        guard showsLimitedAccessNotice else { return }
        
        let notice = UIHostingController(rootView: KNLimitedAccessNotice(settings: settings) { [weak self] in
            guard let self = self else { return }
            self.presentationDelegate?.contactPickerNeedsReload(self)
        })
        notice.view.backgroundColor = .clear
        self.addChild(notice)
        self.tableView.tableHeaderView = notice.view
        notice.didMove(toParent: self)
        self.limitedAccessNotice = notice
        self.sizeLimitedAccessNotice()
    }
    
    // A table header view doesn't size itself.
    private func sizeLimitedAccessNotice() {
        guard let notice = limitedAccessNotice, let header = self.tableView.tableHeaderView else { return }
        let width = self.tableView.bounds.width
        let size = CGSize(width: width, height: notice.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height)
        guard header.frame.size != size else { return }
        header.frame.size = size
        self.tableView.tableHeaderView = header
    }
    
    func configureButtons(count: Int) {
        self.navigationItem.rightBarButtonItem = KNPickerElements.selectButton(count, action: #selector(completeSelection), target: self, settings: settings)
        
        var leftItems = [KNPickerElements.cancelButton(action: #selector(cancelPicking), target: self)]
        if count > 0 {
            leftItems.append(KNPickerElements.clearButton(action: #selector(clearSelected), target: self, settings: settings))
        }
        else if (settings.showSelectAllContactsButton && settings.selectionMode == .multiple) {
            leftItems.append(KNPickerElements.selectAllButton(action: #selector(selectAllSelected), target: self, settings: settings))
        }
        self.navigationItem.leftBarButtonItems = leftItems
    }
    
    // Escape on a hardware keyboard (iPad, Mac).
    override var keyCommands: [UIKeyCommand]? {
        [UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(cancelPicking))]
    }
    
    // With a selection, the same choice as a swipe down; otherwise closes.
    @objc func cancelPicking() {
        guard presentedViewController == nil else { return }
        if selectedContacts.isEmpty {
            self.presentationDelegate?.contactPickerDidCancel(self)
        } else {
            self.confirmCancel(from: self.navigationItem.leftBarButtonItems?.first)
        }
    }
    
    public func getSelectedContacts() -> [CNContact] {
        return Array(selectedContacts)
    }
    
    @objc func selectAllSelected() {
        let contactsToAdd = isFiltering ? filteredContacts : contacts
        selectedContacts = Set(contactsToAdd.filter { !settings.conditionToDisableContact($0) })
    }
    
    @objc func completeSelection() {
        self.presentationDelegate?.contactPickerDidSelect(self)
    }
    
    @objc func clearSelected() {
        self.selectedContacts.removeAll()
    }
    
    fileprivate func toggleSelected(_ contact: CNContact) {
        if (settings.selectionMode == .singleReselect) {
            self.clearSelected()
            selectedContacts.insert(contact)
        }
        else if selectedContacts.contains(contact) {
            selectedContacts.remove(contact)
        } else {
            selectedContacts.insert(contact)
        }
    }
    
    fileprivate func confirmCancel(from anchor: UIBarButtonItem?) {
        let firstContactsName = selectedContacts.first?.getFullName(using: formatter) ?? ""
        
        let alert = KNPickerElements.pullToDismissAlert(count: selectedContacts.count,
                                                        contactName: firstContactsName,
                                                        settings: settings,
                                                        controller: self)
        
        alert.popoverPresentationController?.barButtonItem = anchor
        
        self.present(alert, animated: true, completion: nil)
    }
    fileprivate func getContact(at indexPath: IndexPath) -> CNContact {
        if isFiltering {
            return self.filteredContacts[indexPath.row]
        }
        else {
            let sectionContact = self.sortedContacts[self.sections[indexPath.section]]
            return sectionContact![indexPath.row]
        }
    }
    
    // MARK: Table View Sections
    override open func numberOfSections(in tableView: UITableView) -> Int {
        return isFiltering ? 1 : self.sections.count
    }
    
    override open func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return isFiltering ? settings.searchResultSectionTitle : self.sections[section]
    }
    
    // MARK: Table View Rows
    override open func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isFiltering ? self.filteredContacts.count : self.sortedContacts[self.sections[section]]?.count ?? 0
    }
    
    override open func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CELL_ID, for: indexPath) as! KNContactCell
        let contact = self.getContact(at: indexPath)
        let contactModel = KNContactCellModel(contact: contact, settings: settings, formatter: formatter, imageCache: imageCache)
        
        let disabled = ( shouldDisableSelection && !selectedContacts.contains(contact) ) || settings.conditionToDisableContact(contact)
        
        let selected = selectedContacts.contains(contact)
        cell.set(contactModel: contactModel)
        
        cell.setDisabled(disabled: disabled)
        cell.setSelected(selected, animated: false)
        return cell
    }
    
    override open func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // The selection is `selectedContacts`; the table's own one would outlive `reconfigureRows`.
        tableView.deselectRow(at: indexPath, animated: false)
        let contact = self.getContact(at: indexPath)
        self.toggleSelected(contact)
    }
    
    // MARK: Section Index Title
    override func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        return isFiltering ? nil : self.sections
    }
    
    override func tableView(_ tableView: UITableView, sectionForSectionIndexTitle title: String, at index: Int) -> Int {
        return index
    }
    
}

// MARK: SEARCH RESULTS UPDATING
extension KNContactsPickerController: UISearchResultsUpdating {
    
    func filterContentForSearchText(_ searchText: String) {
        // `contacts` is already in the `displayContactsSortedBy` order.
        self.filteredContacts = KNContactUtils.filter(self.contacts, searchText: searchText, formatter: formatter)
    }
    
    
    public func updateSearchResults(for searchController: UISearchController) {
        self.filterContentForSearchText(searchController.searchBar.text!)
        self.tableView.reloadData()
    }
}

// MARK: PRESENTATION DELEGATE
extension KNContactsPickerController: UIAdaptivePresentationControllerDelegate {
    
    func presentationControllerShouldDismiss(_ presentationController: UIPresentationController) -> Bool {
        return selectedContacts.count == 0
    }
    
    func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) {
        self.confirmCancel(from: self.navigationItem.rightBarButtonItem)
    }
    
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        self.presentationDelegate?.contactPickerWasDismissed(self)
    }
    
}

#endif
