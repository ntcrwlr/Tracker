//
//  ColorCollectionViewCell.swift
//  Tracker
//
//  Created by Сергей Бушков on 28.06.2026.
//

import UIKit

final class ColorCollectionViewCell: UICollectionViewCell {

    static let reuseIdentifier = "ColorCollectionViewCell"

    private let colorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private var color: UIColor?

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.layer.cornerRadius = 8
        contentView.layer.borderWidth = 0

        contentView.addSubview(colorView)

        NSLayoutConstraint.activate([
            colorView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            colorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            colorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            colorView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with color: UIColor, isSelected: Bool) {
        self.color = color
        colorView.backgroundColor = color
        updateSelectionAppearance(isSelected: isSelected)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        color = nil
        contentView.layer.borderWidth = 0
    }

    private func updateSelectionAppearance(isSelected: Bool) {
        contentView.layer.borderWidth = isSelected ? 3 : 0
        contentView.layer.borderColor = color?.cgColor
    }
}
