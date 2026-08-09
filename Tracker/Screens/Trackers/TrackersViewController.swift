//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 07.06.2026.
//

import UIKit

final class TrackersViewController: UIViewController {

    var categories: [TrackerCategory] = []
    var visibleCategories: [TrackerCategory] = []
    var completedTrackers: [TrackerRecord] = []
    var currentDate = Date()

    private lazy var categoryStore = TrackerCategoryStore(context: CoreDataStack.shared.context)
    private lazy var recordStore = TrackerRecordStore(context: CoreDataStack.shared.context)

    private var completedTrackerIDs = Set<UUID>()
    private var searchText = ""
    private var currentFilter: TrackerFilter = .all
    
    private let analyticsService: AnalyticsServiceProtocol = AnalyticsService()

    private let filterButtonBottomInset: CGFloat = 74
    private let filtersButtonActiveColor = UIColor.red
    private let filtersButtonInactiveColor = UIColor.white
    private let filtersButtonBackgroundColor = UIColor(red: 0.216, green: 0.447, blue: 0.898, alpha: 1)

    private let searchPlaceholderLayoutGuide = UILayoutGuide()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppDesign.backgroundMain

        categoryStore.delegate = self
        recordStore.delegate = self

        setupNavigationBar()
        setupViews()
        setupConstraints()
        setupCollectionView()
        applyAppearance()

        datePicker.date = currentDate
        reloadDataFromStore()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        guard traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) else {
            return
        }

        applyAppearance()
        setNeedsStatusBarAppearanceUpdate()

        if let tabBar = tabBarController?.tabBar {
            AppDesign.configureTabBarAppearance(tabBar)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyAppearance()
        analyticsService.reportOpen()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        analyticsService.reportClose()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        view.bringSubviewToFront(filtersButton)
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        traitCollection.userInterfaceStyle == .dark ? .lightContent : .darkContent
    }

    private let plusButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(
            pointSize: 20,
            weight: .bold
        )
        button.setImage(UIImage(systemName: "plus", withConfiguration: config), for: .normal)
        button.tintColor = AppDesign.labelPrimary
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("trackers.title", comment: "")
        label.textColor = AppDesign.labelPrimary
        label.font = .systemFont(ofSize: 34, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let searchTextField: UISearchTextField = {
        let textField = UISearchTextField()
        textField.placeholder = NSLocalizedString("trackers.search.placeholder", comment: "")
        textField.backgroundColor = AppDesign.searchFieldBackground
        textField.layer.cornerRadius = 10
        textField.layer.masksToBounds = true
        textField.font = .systemFont(ofSize: 17, weight: .regular)
        textField.textColor = AppDesign.labelPrimary
        textField.tintColor = AppDesign.searchPlaceholder
        if let searchIcon = textField.leftView as? UIImageView {
            searchIcon.image = searchIcon.image?.withRenderingMode(.alwaysTemplate)
            searchIcon.tintColor = AppDesign.searchPlaceholder
        }
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    private let emptyStateStackView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "error"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = NSLocalizedString("trackers.emptyState", comment: "")
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = AppDesign.labelPrimary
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

    private let searchEmptyStateStackView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "Hm"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = NSLocalizedString("trackers.searchEmptyState", comment: "")
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = AppDesign.labelPrimary
        label.textAlignment = .center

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

    private lazy var datePickerContainer: UIView = {
        let container = UIView()
        container.backgroundColor = .clear
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.locale = Locale.current
        picker.backgroundColor = .clear
        picker.tintColor = AppDesign.labelPrimary
        picker.setContentHuggingPriority(.required, for: .horizontal)
        picker.setContentCompressionResistancePriority(.required, for: .horizontal)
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

        collectionView.backgroundColor = AppDesign.backgroundMain
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.alwaysBounceVertical = true

        return collectionView
    }()

    private lazy var filtersButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("filters.button", comment: ""), for: .normal)
        button.setTitleColor(filtersButtonInactiveColor, for: .normal)
        button.backgroundColor = filtersButtonBackgroundColor
        button.layer.cornerRadius = 16
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isHidden = true
        button.layer.zPosition = 1
        return button
    }()

    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: plusButton)

        datePickerContainer.addSubview(datePicker)
        NSLayoutConstraint.activate([
            plusButton.widthAnchor.constraint(equalToConstant: 42),
            plusButton.heightAnchor.constraint(equalToConstant: 42),

            datePicker.topAnchor.constraint(equalTo: datePickerContainer.topAnchor),
            datePicker.bottomAnchor.constraint(equalTo: datePickerContainer.bottomAnchor),
            datePicker.leadingAnchor.constraint(equalTo: datePickerContainer.leadingAnchor),
            datePicker.trailingAnchor.constraint(equalTo: datePickerContainer.trailingAnchor),
            datePickerContainer.heightAnchor.constraint(equalToConstant: 34)
        ])

        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePickerContainer)
    }

    private func applyAppearance() {
        applyLocalizedStrings()

        view.backgroundColor = AppDesign.backgroundMain
        collectionView.backgroundColor = AppDesign.backgroundMain
        titleLabel.textColor = AppDesign.labelPrimary
        plusButton.tintColor = AppDesign.labelPrimary

        searchTextField.backgroundColor = AppDesign.searchFieldBackground
        searchTextField.textColor = AppDesign.labelPrimary
        searchTextField.tintColor = AppDesign.searchPlaceholder
        searchTextField.attributedPlaceholder = NSAttributedString(
            string: NSLocalizedString("trackers.search.placeholder", comment: ""),
            attributes: [.foregroundColor: AppDesign.searchPlaceholder]
        )

        if let searchIcon = searchTextField.leftView as? UIImageView {
            searchIcon.tintColor = AppDesign.searchPlaceholder
        }

        datePickerContainer.backgroundColor = .clear
        datePicker.overrideUserInterfaceStyle = .unspecified
        datePicker.backgroundColor = .clear
        datePicker.tintColor = AppDesign.labelPrimary
        datePicker.layer.cornerRadius = 0
        datePicker.layer.masksToBounds = false

        emptyStateStackView.arrangedSubviews.compactMap { $0 as? UILabel }.forEach {
            $0.textColor = AppDesign.labelPrimary
        }
        searchEmptyStateStackView.arrangedSubviews.compactMap { $0 as? UILabel }.forEach {
            $0.textColor = AppDesign.labelPrimary
        }

        applyNavigationBarAppearance()
    }

    private func applyLocalizedStrings() {
        titleLabel.text = NSLocalizedString("trackers.title", comment: "")
        filtersButton.setTitle(NSLocalizedString("filters.button", comment: ""), for: .normal)

        emptyStateStackView.arrangedSubviews.compactMap { $0 as? UILabel }.forEach {
            $0.text = NSLocalizedString("trackers.emptyState", comment: "")
        }
        searchEmptyStateStackView.arrangedSubviews.compactMap { $0 as? UILabel }.forEach {
            $0.text = NSLocalizedString("trackers.searchEmptyState", comment: "")
        }

        collectionView.reloadData()
    }

    private func setupViews() {
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        plusButton.addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)
        datePicker.addTarget(self, action: #selector(datePickerValueChanged), for: .valueChanged)
        filtersButton.addTarget(self, action: #selector(filtersButtonTapped), for: .touchUpInside)

        view.addSubview(collectionView)
        view.addSubview(titleLabel)
        view.addSubview(searchTextField)
        view.addLayoutGuide(searchPlaceholderLayoutGuide)
        view.addSubview(emptyStateStackView)
        view.addSubview(searchEmptyStateStackView)
        view.addSubview(filtersButton)
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(
            TrackerCell.self,
            forCellWithReuseIdentifier: TrackerCell.identifier
        )
        collectionView.register(
            CollectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: CollectionHeaderView.reuseIdentifier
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

            searchPlaceholderLayoutGuide.topAnchor.constraint(equalTo: searchTextField.bottomAnchor),
            searchPlaceholderLayoutGuide.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),
            searchPlaceholderLayoutGuide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchPlaceholderLayoutGuide.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            emptyStateStackView.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            emptyStateStackView.centerYAnchor.constraint(
                equalTo: searchPlaceholderLayoutGuide.centerYAnchor
            ),

            searchEmptyStateStackView.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            searchEmptyStateStackView.centerYAnchor.constraint(
                equalTo: searchPlaceholderLayoutGuide.centerYAnchor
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
            ),

            filtersButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filtersButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            filtersButton.widthAnchor.constraint(equalToConstant: 114),
            filtersButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private var hasTrackersForSelectedDay: Bool {
        guard let selectedWeekDay = WeekDay(date: currentDate) else { return false }

        return categories.contains { category in
            category.trackers.contains { tracker in
                tracker.schedule.isEmpty || tracker.schedule.contains(selectedWeekDay)
            }
        }
    }

    private func matchesCurrentFilter(_ tracker: Tracker) -> Bool {
        switch currentFilter {
        case .all:
            return true
        case .completed:
            return isTrackerCompleted(tracker)
        case .incomplete:
            return !isTrackerCompleted(tracker)
        }
    }

    private func updateFilterButtonAppearance() {
        let titleColor = currentFilter.isActive
            ? filtersButtonActiveColor
            : filtersButtonInactiveColor
        filtersButton.setTitleColor(titleColor, for: .normal)
    }

    private func updateFilterButtonVisibility() {
        let shouldShow = hasTrackersForSelectedDay
        filtersButton.isHidden = !shouldShow

        let inset = shouldShow ? filterButtonBottomInset : 0
        collectionView.contentInset.bottom = inset
        collectionView.verticalScrollIndicatorInsets.bottom = inset
    }

    private func reloadDataFromStore() {
        do {
            categories = try categoryStore.fetchCategories()
            completedTrackers = try recordStore.fetchRecords()
            updateCompletedTrackerIDs()
            updateVisibleCategories()
        } catch {
            assertionFailure("Failed to load data: \(error)")
        }
    }

    private func updateVisibleCategories() {
        guard let selectedWeekDay = WeekDay(date: currentDate) else {
            visibleCategories = []
            updateCollectionView()
            return
        }

        visibleCategories = categories.compactMap { category in
            let filteredTrackers = category.trackers.filter { tracker in
                let matchesSchedule = tracker.schedule.isEmpty || tracker.schedule.contains(selectedWeekDay)
                let matchesSearch = searchText.isEmpty || tracker.title.localizedCaseInsensitiveContains(searchText)
                let matchesFilter = matchesCurrentFilter(tracker)
                return matchesSchedule && matchesSearch && matchesFilter
            }

            guard !filteredTrackers.isEmpty else { return nil }

            return TrackerCategory(title: category.title, trackers: filteredTrackers)
        }

        updateCollectionView()
    }

    private func updateCollectionView() {
        let isEmpty = visibleCategories.isEmpty
        let isSearching = !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let showsNothingFoundStub = isEmpty && (isSearching || currentFilter.isActive)

        collectionView.isHidden = isEmpty
        emptyStateStackView.isHidden = !(isEmpty && !showsNothingFoundStub)
        searchEmptyStateStackView.isHidden = !showsNothingFoundStub

        updateFilterButtonVisibility()
        updateFilterButtonAppearance()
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

        let record = TrackerRecord(
            trackerID: tracker.id,
            date: currentDate
        )

        do {
            if completedTrackerIDs.contains(tracker.id) {
                try recordStore.deleteRecord(record)
            } else {
                try recordStore.addRecord(record)
            }
            reloadDataFromStore()
        } catch {
            assertionFailure("Failed to toggle tracker: \(error)")
        }
    }

    private func isFutureDate(_ date: Date) -> Bool {
        Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: Date())
    }

    func addTracker(_ tracker: Tracker, toCategoryWithTitle title: String) {
        do {
            try categoryStore.addTracker(tracker, toCategoryTitle: title)
            reloadDataFromStore()
        } catch {
            assertionFailure("Failed to save tracker: \(error)")
        }
    }

    private func updateTracker(_ tracker: Tracker, categoryTitle: String) {
        do {
            try categoryStore.updateTracker(tracker, toCategoryTitle: categoryTitle)
            reloadDataFromStore()
        } catch {
            assertionFailure("Failed to update tracker: \(error)")
        }
    }

    private func deleteTracker(_ tracker: Tracker) {
        do {
            try categoryStore.deleteTracker(id: tracker.id)
            reloadDataFromStore()
        } catch {
            assertionFailure("Failed to delete tracker: \(error)")
        }
    }

    private func editTracker(_ tracker: Tracker, categoryTitle: String) {
        let editViewController = CreateTrackerViewController(
            tracker: tracker,
            categoryTitle: categoryTitle
        )
        editViewController.delegate = self
        present(editViewController, animated: true)
    }

    private func confirmDeleteTracker(_ tracker: Tracker) {
        let alert = UIAlertController(
            title: nil,
            message: NSLocalizedString("deleteTracker.message", comment: ""),
            preferredStyle: .actionSheet
        )

        alert.addAction(
            UIAlertAction(
                title: NSLocalizedString("contextMenu.delete", comment: ""),
                style: .destructive
            ) { [weak self] _ in
                self?.deleteTracker(tracker)
            }
        )

        alert.addAction(
            UIAlertAction(
                title: NSLocalizedString("createTracker.cancel", comment: ""),
                style: .cancel
            )
        )

        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(
                x: view.bounds.midX,
                y: view.bounds.midY,
                width: 0,
                height: 0
            )
            popover.permittedArrowDirections = []
        }

        present(alert, animated: true)
    }

    private func tracker(at indexPath: IndexPath) -> (tracker: Tracker, categoryTitle: String) {
        let category = visibleCategories[indexPath.section]
        let tracker = category.trackers[indexPath.item]
        return (tracker, category.title)
    }

    @objc private func datePickerValueChanged() {
        currentDate = datePicker.date
        updateCompletedTrackerIDs()
        updateVisibleCategories()
    }

    @objc private func searchTextChanged() {
        searchText = searchTextField.text ?? ""
        updateVisibleCategories()
    }

    @objc private func plusButtonTapped() {
        analyticsService.reportClick(item: "add_track")
        let createViewController = CreateTrackerViewController()
        createViewController.delegate = self
        present(createViewController, animated: true)
    }

    @objc private func filtersButtonTapped() {
        analyticsService.reportClick(item: "filter")
        let filtersViewController = FiltersViewController(currentFilter: currentFilter)
        filtersViewController.delegate = self
        present(filtersViewController, animated: true)
    }

    private func applyFilterOption(_ option: FilterListOption) {
        switch option {
        case .all:
            currentFilter = .all
        case .today:
            currentFilter = .all
            currentDate = Date()
            datePicker.date = currentDate
            updateCompletedTrackerIDs()
        case .completed:
            currentFilter = .completed
        case .incomplete:
            currentFilter = .incomplete
        }

        updateVisibleCategories()
    }
}

extension TrackersViewController: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        visibleCategories[section].trackers.count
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

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]

        cell.configure(
            with: tracker,
            completedDays: completedDaysCount(for: tracker),
            isCompleted: isTrackerCompleted(tracker),
            canComplete: !isFutureDate(currentDate)
        )

        cell.onPlusButtonTapped = { [weak self] in
            self?.analyticsService.reportClick(item: "track")
            self?.toggleTracker(tracker)
        }
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                  ofKind: kind,
                  withReuseIdentifier: CollectionHeaderView.reuseIdentifier,
                  for: indexPath
              ) as? CollectionHeaderView else {
            return UICollectionReusableView()
        }

        header.configure(title: visibleCategories[indexPath.section].title)
        return header
    }
}

extension TrackersViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        let item = tracker(at: indexPath)

        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in

            let editAction = UIAction(
                title: NSLocalizedString("contextMenu.edit", comment: "")
            ) { [weak self] _ in
                self?.analyticsService.reportClick(item: "edit")
                self?.editTracker(
                    item.tracker,
                    categoryTitle: item.categoryTitle
                )
            }

            let deleteAction = UIAction(
                title: NSLocalizedString("contextMenu.delete", comment: ""),
                attributes: .destructive
            ) { [weak self] _ in
                self?.analyticsService.reportClick(item: "delete")
                self?.confirmDeleteTracker(item.tracker)
            }

            return UIMenu(children: [
                editAction,
                deleteAction
            ])
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 30)
    }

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

    func didCreateTracker(_ tracker: Tracker, categoryTitle: String) {
        addTracker(tracker, toCategoryWithTitle: categoryTitle)
    }

    func didUpdateTracker(_ tracker: Tracker, categoryTitle: String) {
        updateTracker(tracker, categoryTitle: categoryTitle)
    }
}

extension TrackersViewController: FiltersViewControllerDelegate {

    func didSelectFilter(_ option: FilterListOption) {
        applyFilterOption(option)
    }
}

extension TrackersViewController: StoreDelegate {

    func storeDidUpdate() {
        reloadDataFromStore()
    }
}
