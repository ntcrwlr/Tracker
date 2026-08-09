//
//  StatisticsViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 23.06.2026.
//

import UIKit

final class StatisticsViewController: UIViewController {

    private lazy var categoryStore = TrackerCategoryStore(context: CoreDataStack.shared.context)
    private lazy var recordStore = TrackerRecordStore(context: CoreDataStack.shared.context)

    private let contentLayoutGuide = UILayoutGuide()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("tab.statistics", comment: "")
        label.font = .systemFont(ofSize: 34, weight: .bold)
        label.textColor = AppDesign.labelPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let cardsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private lazy var metricCards: [StatisticsMetricCardView] = [
        makeMetricCard(),
        makeMetricCard(),
        makeMetricCard(),
        makeMetricCard()
    ]

    private let emptyStateStackView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "cry"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = NSLocalizedString("statistics.emptyState", comment: "")
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = AppDesign.labelPrimary
        label.textAlignment = .center
        label.numberOfLines = 0

        let stackView = UIStackView(arrangedSubviews: [imageView, label])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.isHidden = true

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80)
        ])

        return stackView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        categoryStore.delegate = self
        recordStore.delegate = self

        setupViews()
        setupConstraints()
        applyAppearance()
        reloadStatistics()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyAppearance()
        reloadStatistics()
        
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        guard traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) else {
            return
        }

        applyAppearance()
        setNeedsStatusBarAppearanceUpdate()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        traitCollection.userInterfaceStyle == .dark ? .lightContent : .darkContent
    }

    private func setupViews() {
        metricCards.forEach { cardsStackView.addArrangedSubview($0) }

        view.addSubview(titleLabel)
        view.addSubview(cardsStackView)
        view.addLayoutGuide(contentLayoutGuide)
        view.addSubview(emptyStateStackView)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 1),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            contentLayoutGuide.topAnchor.constraint(equalTo: titleLabel.bottomAnchor),
            contentLayoutGuide.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            contentLayoutGuide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentLayoutGuide.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            cardsStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 77),
            cardsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cardsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            emptyStateStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateStackView.centerYAnchor.constraint(equalTo: contentLayoutGuide.centerYAnchor)
        ])
    }

    private func makeMetricCard() -> StatisticsMetricCardView {
        let card = StatisticsMetricCardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(greaterThanOrEqualToConstant: 90).isActive = true
        return card
    }

    private func applyAppearance() {
        titleLabel.text = NSLocalizedString("tab.statistics", comment: "")

        view.backgroundColor = AppDesign.backgroundMain
        titleLabel.textColor = AppDesign.labelPrimary
        emptyStateStackView.arrangedSubviews.compactMap { $0 as? UILabel }.forEach {
            $0.text = NSLocalizedString("statistics.emptyState", comment: "")
            $0.textColor = AppDesign.labelPrimary
        }
        applyNavigationBarAppearance()
    }

    private func reloadStatistics() {
        do {
            let categories = try categoryStore.fetchCategories()
            let records = try recordStore.fetchRecords()
            let metrics = StatisticsCalculator.calculate(categories: categories, records: records)
            updateUI(with: metrics)
        } catch {
            assertionFailure("Failed to load statistics: \(error)")
        }
    }

    private func updateUI(with metrics: StatisticsMetrics) {
        let isEmpty = metrics.isEmpty

        cardsStackView.isHidden = isEmpty
        emptyStateStackView.isHidden = !isEmpty

        guard !isEmpty else { return }

        let titles = [
            NSLocalizedString("statistics.bestPeriod", comment: ""),
            NSLocalizedString("statistics.idealDays", comment: ""),
            NSLocalizedString("statistics.completedTrackers", comment: ""),
            NSLocalizedString("statistics.averageValue", comment: "")
        ]

        let values = [
            metrics.bestPeriod,
            metrics.idealDays,
            metrics.completedTrackers,
            metrics.averageValue
        ]

        for (index, card) in metricCards.enumerated() {
            card.configure(value: values[index], title: titles[index])
        }
    }
}

extension StatisticsViewController: StoreDelegate {

    func storeDidUpdate() {
        reloadStatistics()
    }
}
