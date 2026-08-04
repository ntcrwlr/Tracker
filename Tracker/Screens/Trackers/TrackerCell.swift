//
//  TrackerCell.swift
//  Tracker
//
//  Created by Сергей Бушков on 22.06.2026.
//

import UIKit

final class TrackerCell: UICollectionViewCell {
    
    static let identifier = "TrackerCell"
    
    private let titleLabel = UILabel()
    private let emojiLabel = UILabel()
    private let daysLabel = UILabel()
    private let plusButton = UIButton(type: .system)
    var onPlusButtonTapped: (() -> Void)?
    private let cardView = UIView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupUI()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        onPlusButtonTapped = nil
    }
    
    private func setupUI() {
        plusButton.addTarget(
            self,
            action: #selector(plusButtonTapped),
            for: .touchUpInside
        )
        
        cardView.backgroundColor = .systemBlue
        cardView.layer.cornerRadius = 16
        cardView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(cardView)
        
        emojiLabel.font = .systemFont(ofSize: 16)
        emojiLabel.textAlignment = .center
        emojiLabel.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        emojiLabel.layer.cornerRadius = 12
        emojiLabel.layer.masksToBounds = true
        
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.numberOfLines = 2
        
        daysLabel.font = .systemFont(ofSize: 12, weight: .medium)
        daysLabel.textColor = .black
        daysLabel.text = "0 дней"
        
        plusButton.setImage(UIImage(systemName: "plus"), for: .normal)
        plusButton.tintColor = .white
        plusButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.7)
        plusButton.layer.cornerRadius = 17
        
        [emojiLabel, titleLabel, daysLabel, plusButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }
    
    private func setupConstraints() {
        
        NSLayoutConstraint.activate([
            
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.heightAnchor.constraint(equalToConstant: 90),
            
            emojiLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            emojiLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            emojiLabel.widthAnchor.constraint(equalToConstant: 24),
            emojiLabel.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
            
            daysLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            daysLabel.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 16),
            
            plusButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            plusButton.centerYAnchor.constraint(equalTo: daysLabel.centerYAnchor),
            plusButton.widthAnchor.constraint(equalToConstant: 34),
            plusButton.heightAnchor.constraint(equalToConstant: 34),
        ])
    }
    
    func configure(
        with tracker: Tracker,
        completedDays: Int,
        isCompleted: Bool,
        canComplete: Bool
    ) {
        titleLabel.text = tracker.title
        emojiLabel.text = tracker.emoji
        cardView.backgroundColor = tracker.color
        plusButton.backgroundColor = tracker.color
        plusButton.isEnabled = canComplete
        plusButton.alpha = canComplete ? 1 : 0.3
        daysLabel.text = "\(completedDays) \(Self.daysText(for: completedDays))"
        
        let imageName = isCompleted
        ? "checkmark"
        : "plus"
        
        plusButton.setImage(
            UIImage(systemName: imageName),
            for: .normal
        )
    }
    
    private static func daysText(for count: Int) -> String {
        let lastTwoDigits = count % 100
        let lastDigit = count % 10
        
        if lastTwoDigits >= 11 && lastTwoDigits <= 14 {
            return "дней"
        }
        
        switch lastDigit {
        case 1:
            return "день"
        case 2...4:
            return "дня"
        default:
            return "дней"
        }
    }
    
    @objc
    private func plusButtonTapped() {
        onPlusButtonTapped?()
    }
}
