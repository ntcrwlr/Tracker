//
//  ScheduleCell.swift
//  Tracker
//
//  Created by Сергей Бушков on 22.06.2026.
//

import UIKit

final class ScheduleCell: UITableViewCell {

    static let identifier = "ScheduleCell"
    var switchChanged: ((Bool) -> Void)?

    let dayLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17)
        label.textColor = AppDesign.labelPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let switchControl: UISwitch = {
        let control = UISwitch()
        control.onTintColor = .systemBlue
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    override init(style: UITableViewCell.CellStyle,
                  reuseIdentifier: String?) {

        super.init(style: style,
                   reuseIdentifier: reuseIdentifier)

        backgroundColor = .clear
        contentView.backgroundColor = AppDesign.containerBackground
        selectionStyle = .none

        contentView.addSubview(dayLabel)
        contentView.addSubview(switchControl)
        
        switchControl.addAction(
            UIAction { [weak self] action in

                guard let self else { return }

                self.switchChanged?(
                    self.switchControl.isOn
                )

            },
            for: .valueChanged
        )

        NSLayoutConstraint.activate([

            dayLabel.centerYAnchor.constraint(
                equalTo: contentView.centerYAnchor
            ),
            dayLabel.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: 16
            ),

            switchControl.centerYAnchor.constraint(
                equalTo: contentView.centerYAnchor
            ),
            switchControl.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -16
            )
        ])
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    func configure(day: WeekDay, isSelected: Bool) {
        dayLabel.text = day.title
        dayLabel.textColor = AppDesign.labelPrimary
        switchControl.isOn = isSelected
    }
}
