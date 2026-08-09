//
//  CategoryListViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 03.08.2026.
//

import UIKit

protocol CategoryListViewControllerDelegate: AnyObject {
    func didSelectCategory(title: String)
}

final class CategoryListViewController: UIViewController {

    weak var delegate: CategoryListViewControllerDelegate?

    private let viewModel: CategoryListViewModel
    private var tableViewHeightConstraint: NSLayoutConstraint?

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("category.title", comment: "")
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
        tableView.backgroundColor = .clear
        tableView.separatorColor = AppDesign.adaptiveSeparatorColor
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.rowHeight = 75
        tableView.dataSource = self
        tableView.delegate = self
        tableView.isScrollEnabled = false
        tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.identifier)
        return tableView
    }()

    private let emptyStateStackView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "error"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = NSLocalizedString("category.emptyState", comment: "")
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = AppDesign.labelPrimary
        label.textAlignment = .center
        label.numberOfLines = 0

        let stackView = UIStackView(arrangedSubviews: [imageView, label])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80)
        ])

        return stackView
    }()

    private let addButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("category.add", comment: ""), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    init(viewModel: CategoryListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupSubviews()
        setupConstraints()
        setupBindings()
        setupActions()
        applyAppearance()
        viewModel.viewDidLoad()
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
    }

    private func setupSubviews() {
        view.addSubview(titleLabel)
        view.addSubview(tableContainerView)
        tableContainerView.addSubview(tableView)
        view.addSubview(emptyStateStackView)
        view.addSubview(addButton)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),

            tableContainerView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            tableContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableContainerView.bottomAnchor.constraint(lessThanOrEqualTo: addButton.topAnchor, constant: -24),

            tableView.topAnchor.constraint(equalTo: tableContainerView.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: tableContainerView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: tableContainerView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: tableContainerView.bottomAnchor),

            emptyStateStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),

            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            addButton.heightAnchor.constraint(equalToConstant: 60)
        ])

        tableViewHeightConstraint = tableView.heightAnchor.constraint(equalToConstant: 0)
        tableViewHeightConstraint?.isActive = true
    }

    private func setupBindings() {
        viewModel.onCategoriesChange = { [weak self] in
            self?.updateCategories()
        }

        viewModel.onSelectionChange = { [weak self] title in
            self?.delegate?.didSelectCategory(title: title)
            self?.dismiss(animated: true)
        }

        viewModel.onError = { [weak self] message in
            self?.showError(message)
        }
    }

    private func setupActions() {
        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
    }

    private func updateCategories() {
        tableContainerView.isHidden = viewModel.isEmpty
        emptyStateStackView.isHidden = !viewModel.isEmpty

        let rowHeight = tableView.rowHeight
        let maxVisibleRows: CGFloat = 6
        let contentHeight = CGFloat(viewModel.numberOfCategories) * rowHeight
        let visibleHeight = min(contentHeight, maxVisibleRows * rowHeight)

        tableViewHeightConstraint?.constant = visibleHeight
        tableView.isScrollEnabled = viewModel.numberOfCategories > Int(maxVisibleRows)

        tableView.reloadData()
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("alert.ok", comment: ""), style: .default))
        present(alert, animated: true)
    }

    @objc
    private func addButtonTapped() {
        let newCategoryViewModel = NewCategoryViewModel(
            categoryStore: TrackerCategoryStore(context: CoreDataStack.shared.context)
        )
        let newCategoryViewController = NewCategoryViewController(viewModel: newCategoryViewModel)

        newCategoryViewController.onCategoryAdded = { [weak self] in
            self?.viewModel.reloadCategories()
        }

        present(newCategoryViewController, animated: true)
    }
}

extension CategoryListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfCategories
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.identifier,
            for: indexPath
        ) as? CategoryCell else {
            return UITableViewCell()
        }

        let cellViewModel = viewModel.cellViewModel(at: indexPath.row)
        cell.configure(
            title: cellViewModel.title,
            isSelected: cellViewModel.isSelected
        )
        return cell
    }
}

extension CategoryListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        AppDesign.applyCellAppearance(to: cell, at: indexPath, in: tableView)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.didSelectCategory(at: indexPath.row)
    }
}
