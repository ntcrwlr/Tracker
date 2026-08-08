//
//  FiltersViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 08.08.2026.
//

import UIKit

protocol FiltersViewControllerDelegate: AnyObject {
    func didSelectFilter(_ option: FilterListOption)
}

final class FiltersViewController: UIViewController {

    weak var delegate: FiltersViewControllerDelegate?

    private let currentFilter: TrackerFilter

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("filters.title", comment: "")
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

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        AppDesign.configureTableContainer(tableView)
        tableView.backgroundColor = AppDesign.containerBackground
        tableView.rowHeight = 75
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "FilterCell")
        return tableView
    }()

    init(currentFilter: TrackerFilter) {
        self.currentFilter = currentFilter
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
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
        tableView.backgroundColor = AppDesign.containerBackground
    }

    private func setupViews() {
        view.addSubview(titleLabel)
        view.addSubview(tableContainerView)
        tableContainerView.addSubview(tableView)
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
            tableView.heightAnchor.constraint(equalToConstant: 75 * CGFloat(FilterListOption.allCases.count))
        ])
    }
}

extension FiltersViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        FilterListOption.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterCell", for: indexPath)
        guard let option = FilterListOption(rawValue: indexPath.row) else {
            return cell
        }

        var configuration = UIListContentConfiguration.cell()
        configuration.text = option.title
        configuration.textProperties.font = .systemFont(ofSize: 17)
        configuration.textProperties.color = AppDesign.labelPrimary
        cell.contentConfiguration = configuration
        cell.accessoryType = option.showsCheckmark(for: currentFilter) ? .checkmark : .none
        cell.tintColor = UIColor(red: 0.216, green: 0.447, blue: 0.898, alpha: 1)
        cell.selectionStyle = .default

        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = .clear
        cell.backgroundConfiguration = background
        cell.backgroundColor = .clear

        return cell
    }
}

extension FiltersViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        AppDesign.applyCellAppearance(to: cell, at: indexPath, in: tableView)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        guard let option = FilterListOption(rawValue: indexPath.row) else { return }

        delegate?.didSelectFilter(option)
        dismiss(animated: true)
    }
}
