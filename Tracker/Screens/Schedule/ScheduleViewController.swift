//
//  ScheduleViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 22.06.2026.
//

protocol ScheduleViewControllerDelegate: AnyObject {
    func didSelectDays(_ days: Set<WeekDay>)
}

import UIKit

final class ScheduleViewController: UIViewController {

    init(selectedDays: Set<WeekDay> = []) {
        self.selectedDays = selectedDays
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("createTracker.schedule", comment: "")
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = AppDesign.labelPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let tableContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = AppDesign.containerBackground
        view.layer.cornerRadius = AppDesign.containerCornerRadius
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let tableView = UITableView()
    weak var delegate: ScheduleViewControllerDelegate?
    private var selectedDays = Set<WeekDay>()

    private let doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("schedule.done", comment: ""), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTableView()
        setupViews()
        setupConstraints()
        setupActions()
        applyAppearance()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        guard traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) else {
            return
        }

        applyAppearance()
        tableView.reloadData()
    }

    private func applyAppearance() {
        view.backgroundColor = AppDesign.backgroundMain
        titleLabel.textColor = AppDesign.labelPrimary
        tableContainerView.backgroundColor = AppDesign.containerBackground
        AppDesign.configureTableContainer(tableView)
    }

    @objc
    private func doneButtonTapped() {
        delegate?.didSelectDays(selectedDays)
        dismiss(animated: true)
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        AppDesign.configureTableContainer(tableView)
        tableView.backgroundColor = AppDesign.containerBackground

        tableView.register(
            ScheduleCell.self,
            forCellReuseIdentifier: ScheduleCell.identifier
        )
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 75
    }

    private func setupActions() {
        doneButton.addTarget(
            self,
            action: #selector(doneButtonTapped),
            for: .touchUpInside
        )
    }

    private func setupViews() {
        view.addSubview(titleLabel)
        view.addSubview(tableContainerView)
        tableContainerView.addSubview(tableView)
        view.addSubview(doneButton)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),

            tableContainerView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            tableContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            tableView.topAnchor.constraint(equalTo: tableContainerView.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: tableContainerView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: tableContainerView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: tableContainerView.bottomAnchor),
            tableView.heightAnchor.constraint(equalToConstant: 75 * 7),

            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}

extension ScheduleViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        WeekDay.allCases.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ScheduleCell.identifier,
            for: indexPath
        ) as? ScheduleCell else {
            return UITableViewCell()
        }

        let day = WeekDay.allCases[indexPath.row]

        cell.switchChanged = { [weak self] isOn in
            guard let self else { return }

            if isOn {
                self.selectedDays.insert(day)
            } else {
                self.selectedDays.remove(day)
            }
        }

        cell.configure(day: day, isSelected: selectedDays.contains(day))

        return cell
    }
}

extension ScheduleViewController: UITableViewDelegate {

    
}
