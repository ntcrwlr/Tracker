//
//  ViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 07.06.2026.
//

import UIKit

final class TrackersViewController: UIViewController {

    private static let defaultCategoryTitle = "Важное"

    var categories: [TrackerCategory] = [
        TrackerCategory(
            title: defaultCategoryTitle,
            trackers: [
                Tracker(
                    id: UUID(),
                    title: "Пить воду",
                    color: .systemBlue,
                    emoji: "💧",
                    schedule: [.monday, .tuesday, .wednesday, .thursday, .friday]
                ),
                Tracker(
                    id: UUID(),
                    title: "Прогулка",
                    color: .systemGreen,
                    emoji: "🚶",
                    schedule: [.saturday, .sunday]
                )
            ]
        )
    ]
    var completedTrackers: [TrackerRecord] = []
    var currentDate = Date()

    private var completedTrackerIDs = Set<UUID>()
    private var searchText = ""

    private var visibleTrackers: [Tracker] {
        guard let selectedWeekDay = WeekDay(date: currentDate) else {
            return []
        }

        return categories
            .flatMap { $0.trackers }
            .filter { tracker in
                tracker.schedule.isEmpty || tracker.schedule.contains(selectedWeekDay)
            }
            .filter { tracker in
                searchText.isEmpty || tracker.title.localizedCaseInsensitiveContains(searchText)
            }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        setupNavigationBar()
        setupViews()
        setupConstraints()
        setupCollectionView()

        datePicker.date = currentDate
        updateCompletedTrackerIDs()
        updateVisibleTrackers()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    private let plusButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(
            pointSize: 20,
            weight: .bold
        )
        button.setImage(UIImage(systemName: "plus", withConfiguration: config), for: .normal)
        button.tintColor = .black
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Трекеры"
        label.textColor = .black
        label.font = .systemFont(ofSize: 34, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let searchTextField: UISearchTextField = {
        let textField = UISearchTextField()
        textField.placeholder = "Поиск"
        textField.backgroundColor = UIColor(red: 0.902, green: 0.902, blue: 0.922, alpha: 1)
        textField.layer.cornerRadius = 10
        textField.layer.masksToBounds = true
        textField.font = .systemFont(ofSize: 17, weight: .regular)
        textField.textColor = .black
        textField.tintColor = UIColor(red: 0.682, green: 0.686, blue: 0.706, alpha: 1)
        if let searchIcon = textField.leftView as? UIImageView {
            searchIcon.image = searchIcon.image?.withRenderingMode(.alwaysTemplate)
            searchIcon.tintColor = UIColor(red: 0.682, green: 0.686, blue: 0.706, alpha: 1)
        }
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    private let emptyStateStackView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "error"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "Что будем отслеживать?"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .black
        label.textAlignment = .center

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

    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.locale = Locale(identifier: "ru_RU")
        return picker
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 9
        layout.minimumLineSpacing = 16

        let collectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )

        collectionView.backgroundColor = .white
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        return collectionView
    }()

    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: plusButton)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)

        NSLayoutConstraint.activate([
            plusButton.widthAnchor.constraint(equalToConstant: 42),
            plusButton.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    private func setupViews() {
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        plusButton.addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)
        datePicker.addTarget(self, action: #selector(datePickerValueChanged), for: .valueChanged)

        view.addSubview(collectionView)
        view.addSubview(titleLabel)
        view.addSubview(searchTextField)
        view.addSubview(emptyStateStackView)
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(
            TrackerCell.self,
            forCellWithReuseIdentifier: TrackerCell.identifier
        )
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 1
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),

            searchTextField.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 7
            ),
            searchTextField.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),
            searchTextField.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ),
            searchTextField.heightAnchor.constraint(equalToConstant: 36),

            emptyStateStackView.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            emptyStateStackView.centerYAnchor.constraint(
                equalTo: view.centerYAnchor,
                constant: -20
            ),

            collectionView.topAnchor.constraint(
                equalTo: searchTextField.bottomAnchor,
                constant: 24
            ),
            collectionView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),
            collectionView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ),
            collectionView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            )
        ])
    }

    private func updateVisibleTrackers() {
        let isEmpty = visibleTrackers.isEmpty
        emptyStateStackView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
        collectionView.reloadData()
    }

    private func updateCompletedTrackerIDs() {
        completedTrackerIDs = Set(
            completedTrackers
                .filter { Calendar.current.isDate($0.date, inSameDayAs: currentDate) }
                .map(\.trackerID)
        )
    }

    private func isTrackerCompleted(_ tracker: Tracker) -> Bool {
        completedTrackerIDs.contains(tracker.id)
    }

    private func completedDaysCount(for tracker: Tracker) -> Int {
        completedTrackers.filter {
            $0.trackerID == tracker.id
        }.count
    }

    private func toggleTracker(_ tracker: Tracker) {
        guard !isFutureDate(currentDate) else { return }

        if completedTrackerIDs.contains(tracker.id) {
            completedTrackers = completedTrackers.filter {
                !($0.trackerID == tracker.id &&
                  Calendar.current.isDate($0.date, inSameDayAs: currentDate))
            }
            completedTrackerIDs.remove(tracker.id)
        } else {
            completedTrackers = completedTrackers + [
                TrackerRecord(
                    trackerID: tracker.id,
                    date: currentDate
                )
            ]
            completedTrackerIDs.insert(tracker.id)
        }

        collectionView.reloadData()
    }

    private func isFutureDate(_ date: Date) -> Bool {
        Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: Date())
    }

    func addTracker(_ tracker: Tracker, toCategoryWithTitle title: String) {
        if let categoryIndex = categories.firstIndex(where: { $0.title == title }) {
            let currentCategory = categories[categoryIndex]
            let updatedCategory = TrackerCategory(
                title: currentCategory.title,
                trackers: currentCategory.trackers + [tracker]
            )
            categories = categories.enumerated().map { index, category in
                index == categoryIndex ? updatedCategory : category
            }
        } else {
            categories = categories + [
                TrackerCategory(title: title, trackers: [tracker])
            ]
        }

        updateVisibleTrackers()
    }

    @objc private func datePickerValueChanged() {
        currentDate = datePicker.date
        updateCompletedTrackerIDs()
        updateVisibleTrackers()
    }

    @objc private func searchTextChanged() {
        searchText = searchTextField.text ?? ""
        updateVisibleTrackers()
    }

    @objc private func plusButtonTapped() {
        let createViewController = CreateTrackerViewController()
        createViewController.delegate = self
        present(createViewController, animated: true)
    }
}

extension TrackersViewController: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        visibleTrackers.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.identifier,
            for: indexPath
        ) as? TrackerCell else {
            return UICollectionViewCell()
        }

        let tracker = visibleTrackers[indexPath.item]

        cell.configure(
            with: tracker,
            completedDays: completedDaysCount(for: tracker),
            isCompleted: isTrackerCompleted(tracker),
            canComplete: !isFutureDate(currentDate)
        )

        cell.onPlusButtonTapped = { [weak self] in
            self?.toggleTracker(tracker)
        }

        return cell
    }
}

extension TrackersViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = (collectionView.bounds.width - 9) / 2

        return CGSize(
            width: width,
            height: 148
        )
    }
}

extension TrackersViewController: CreateTrackerViewControllerDelegate {

    func didCreateTracker(_ tracker: Tracker) {
        addTracker(tracker, toCategoryWithTitle: Self.defaultCategoryTitle)
    }
}
