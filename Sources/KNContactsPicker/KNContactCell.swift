//
//  KNContactCell.swift
//  KNContactsPicker
//
//  Created by Dragos-Robert Neagu on 27/10/2019.
//  Copyright © 2019 Dragos-Robert Neagu. All rights reserved.
//

#if canImport(UIKit)
import UIKit

// Dynamic Type, system colours and the inherited tint: the checkmark of a selected contact takes it.
class KNContactCell: UITableViewCell {
    private var disabled: Bool = false

    private let profileImageView: UIImageView = {
        let img = UIImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        img.contentMode = .scaleAspectFill
        img.translatesAutoresizingMaskIntoConstraints = false
        img.layer.cornerRadius = 20
        img.clipsToBounds = true
        return img
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    private let containerView: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        return view
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        self.contentView.addSubview(profileImageView)
        self.containerView.addArrangedSubview(nameLabel)
        self.containerView.addArrangedSubview(subtitleLabel)
        self.contentView.addSubview(containerView)

        // The row is as tall as its text, and at least as the 40 pt image.
        NSLayoutConstraint.activate([
            profileImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            profileImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            profileImageView.widthAnchor.constraint(equalToConstant: 40),
            profileImageView.heightAnchor.constraint(equalToConstant: 40),
            profileImageView.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 5),
            profileImageView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -5),

            containerView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            containerView.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: 10),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            containerView.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8),
        ])

        self.selectionStyle = .none
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        if (!disabled) {
            super.setSelected(selected, animated: animated)
            self.accessoryType = selected ? .checkmark : .none
        }
    }

    func setDisabled(disabled: Bool) {
        self.disabled = disabled
        self.isUserInteractionEnabled = !disabled
        self.nameLabel.textColor = disabled ? .secondaryLabel : .label
        if disabled { self.accessoryType = .none }
    }

    // VoiceOver says "dimmed"; the subtitle can say why (`disabledContactSubtitle`).
    override var accessibilityTraits: UIAccessibilityTraits {
        get { disabled ? super.accessibilityTraits.union(.notEnabled) : super.accessibilityTraits }
        set { super.accessibilityTraits = newValue }
    }

    // `displayScale`: the table's, a dequeued cell may not have its traits yet.
    func set(contactModel: KNContactCellModel, displayScale: CGFloat) {
        self.nameLabel.text = contactModel.getName()
        self.subtitleLabel.text = contactModel.getSubtitle()
        // Only on change: a stack view can lose count of repeated `isHidden` and keep a label hidden.
        let hidesSubtitle = self.subtitleLabel.text?.isEmpty ?? true
        if self.subtitleLabel.isHidden != hidesSubtitle { self.subtitleLabel.isHidden = hidesSubtitle }

        let image = contactModel.getImage(with: self.profileImageView.bounds, scale: displayScale)
        self.profileImageView.image = image
    }
}
#endif
