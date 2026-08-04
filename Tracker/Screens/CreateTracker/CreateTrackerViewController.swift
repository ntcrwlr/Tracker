//
//  CreateTrackerViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 22.06.2026.
//

import UIKit

protocol CreateTrackerViewControllerDelegate: AnyObject {
    func didCreateTracker(_ tracker: Tracker, categoryTitle: String)
}

final class CreateTrackerViewController: UIViewController {

    private enum MenuRow: Int, CaseIterable {
        case category
        case schedule
    }
    
    private enum CollectionSection: Int, CaseIterable {
        case emoji
        case color

        var title: String {
            switch self {
            case .emoji:
                return "Emoji"
            case .color:
                return "Цвет"
            }
        }
    }
    
    private var selectedEmojiIndexPath: IndexPath?
    private var selectedColorIndexPath: IndexPath?
    private var selectedCategoryTitle: String?

    private static let disabledButtonColor = UIColor(red: 0.682, green: 0.686, blue: 0.706, alpha: 1)

    weak var delegate: CreateTrackerViewControllerDelegate?

    private var selectedDays = Set<WeekDay>()

    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        return scrollView
    }()

    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Новая привычка"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var nameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.backgroundColor = AppDesign.containerBackgroundColor
        textField.layer.cornerRadius = AppDesign.containerCornerRadius
        textField.layer.masksToBounds = true
        textField.returnKeyType = .done
        textField.font = .systemFont(ofSize: 17)
        textField.translatesAutoresizingMaskIntoConstraints = false

        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftView = paddingView
        textField.leftViewMode = .always

        return textField
    }()

    private lazy var menuContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = AppDesign.containerBackgroundColor
        view.layer.cornerRadius = AppDesign.containerCornerRadius
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var menuTableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        AppDesign.configureTableContainer(tableView)
        tableView.backgroundColor = AppDesign.containerBackgroundColor
        tableView.rowHeight = 75
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "MenuCell")
        return tableView
    }()

    private var menuTableViewHeightConstraint: NSLayoutConstraint?
    private var collectionViewHeightConstraint: NSLayoutConstraint?
    
    private let emojis = [
        "🙂", "😻", "🌺", "🐶", "❤️", "😱",
        "😇", "😡", "🥶", "🤔", "🙌", "🍔",
        "🥦", "🏓", "🥇", "🎸", "🏝", "😪"
    ]

    private let colors: [UIColor] = (1...18).compactMap {
        UIColor(named: "ColorSelection\($0)")
    }
    
    private lazy var collectionView: UICollectionView = {

        let layout = UICollectionViewFlowLayout()

        // Отступы секции от краев коллекции (левый и правый — по 18)
        layout.sectionInset = UIEdgeInsets(top: 24, left: 18, bottom: 24, right: 18)

        // Минимальное расстояние между строками
        layout.minimumLineSpacing = 0

        // Минимальное расстояние между элементами в одном ряду
        layout.minimumInteritemSpacing = 5


        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .white
        collectionView.allowsMultipleSelection = true

        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.register(
            EmojiCollectionViewCell.self,
            forCellWithReuseIdentifier: EmojiCollectionViewCell.reuseIdentifier
        )

        collectionView.register(
            ColorCollectionViewCell.self,
            forCellWithReuseIdentifier: ColorCollectionViewCell.reuseIdentifier
        )

        collectionView.register(
            CollectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: CollectionHeaderView.reuseIdentifier
        )

        return collectionView
    }()

    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Отменить", for: .normal)
        button.setTitleColor(.red, for: .normal)
        button.backgroundColor = .white
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.red.cgColor
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private lazy var createButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Создать", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = Self.disabledButtonColor
        button.layer.cornerRadius = 16
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.isEnabled = false
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white
        setupSubviews()
        setupConstraints()
        setupActions()
        setupKeyboardHandling()
        updateCreateButtonState()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        updateCollectionLayout()
        collectionView.layoutIfNeeded()
        collectionViewHeightConstraint?.constant =
        collectionView.collectionViewLayout.collectionViewContentSize.height
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func scheduleText() -> String {
        if selectedDays.count == 7 {
            return "Каждый день"
        }

        let map: [WeekDay: String] = [
            .monday: "Пн",
            .tuesday: "Вт",
            .wednesday: "Ср",
            .thursday: "Чт",
            .friday: "Пт",
            .saturday: "Сб",
            .sunday: "Вс"
        ]

        return selectedDays
            .sorted { $0.rawValue < $1.rawValue }
            .compactMap { map[$0] }
            .joined(separator: ", ")
    }

    private func setupSubviews() {
        view.addSubview(scrollView)
        view.addSubview(cancelButton)
        view.addSubview(createButton)

        scrollView.addSubview(contentView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(nameTextField)
        contentView.addSubview(menuContainerView)
        menuContainerView.addSubview(menuTableView)
        contentView.addSubview(collectionView)
    }

    private func setupActions() {
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(createButtonTapped), for: .touchUpInside)
        nameTextField.delegate = self
        
        nameTextField.addTarget(
            self,
            action: #selector(textFieldDidChange),
            for: .editingChanged
        )
    }
    
    @objc
    private func textFieldDidChange() {
        updateCreateButtonState()
    }

    private func setupKeyboardHandling() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: cancelButton.topAnchor, constant: -16),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 27),

            nameTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 75),

            menuContainerView.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 24),
            menuContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            menuContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            menuTableView.topAnchor.constraint(equalTo: menuContainerView.topAnchor),
            menuTableView.leadingAnchor.constraint(equalTo: menuContainerView.leadingAnchor),
            menuTableView.trailingAnchor.constraint(equalTo: menuContainerView.trailingAnchor),
            menuTableView.bottomAnchor.constraint(equalTo: menuContainerView.bottomAnchor),

            collectionView.topAnchor.constraint(equalTo: menuContainerView.bottomAnchor, constant: 32),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 28),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -28),
            collectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            cancelButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cancelButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            cancelButton.heightAnchor.constraint(equalToConstant: 60),
            cancelButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.43),

            createButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            createButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            createButton.heightAnchor.constraint(equalToConstant: 60),
            createButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.43)
        ])
        
        collectionViewHeightConstraint = collectionView.heightAnchor.constraint(equalToConstant: 1)
        collectionViewHeightConstraint?.isActive = true

        menuTableViewHeightConstraint = menuTableView.heightAnchor.constraint(equalToConstant: 150)
        menuTableViewHeightConstraint?.isActive = true
        updateMenuTableViewHeight()
    }

    private func makeMenuCellConfiguration(
        title: String,
        subtitle: String? = nil
    ) -> UIListContentConfiguration {
        if let subtitle, !subtitle.isEmpty {
            var configuration = UIListContentConfiguration.subtitleCell()
            configuration.text = title
            configuration.secondaryText = subtitle
            configuration.textProperties.font = .systemFont(ofSize: 17)
            configuration.textProperties.color = .black
            configuration.secondaryTextProperties.font = .systemFont(ofSize: 17)
            configuration.secondaryTextProperties.color = UIColor(
                red: 0.682,
                green: 0.686,
                blue: 0.706,
                alpha: 1
            )
            return configuration
        }

        var configuration = UIListContentConfiguration.cell()
        configuration.text = title
        configuration.textProperties.font = .systemFont(ofSize: 17)
        configuration.textProperties.color = .black
        return configuration
    }

    private func updateMenuTableViewHeight() {
        let categoryRowHeight: CGFloat = selectedCategoryTitle == nil ? 75 : 91
        let scheduleRowHeight: CGFloat = selectedDays.isEmpty ? 75 : 91
        menuTableViewHeightConstraint?.constant = categoryRowHeight + scheduleRowHeight
    }
    
    private func updateCollectionLayout() {
        let totalWidth = collectionView.frame.width
        let itemWidth: CGFloat = 52

        let availableSpace = totalWidth - 18 * 2
        let spacing = (availableSpace - itemWidth * 6) / 5

        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.minimumInteritemSpacing = spacing
            layout.minimumLineSpacing = spacing
        }
    }

    private func updateCreateButtonState() {
        let hasName = !(nameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let hasCategory = selectedCategoryTitle != nil
        let hasSchedule = !selectedDays.isEmpty
        let hasEmoji = selectedEmojiIndexPath != nil
        let hasColor = selectedColorIndexPath != nil
        let isEnabled =
            hasName &&
            hasCategory &&
            hasSchedule &&
            hasEmoji &&
            hasColor

        createButton.isEnabled = isEnabled
        createButton.backgroundColor = isEnabled ? .black : Self.disabledButtonColor
    }

    @objc
    private func cancelButtonTapped() {
        dismiss(animated: true)
    }

    @objc
    private func createButtonTapped() {
        guard createButton.isEnabled,
              let title = nameTextField.text,
              !title.isEmpty,
              let categoryTitle = selectedCategoryTitle else {
            return
        }
        
        guard
            let emojiIndex = selectedEmojiIndexPath?.item,
            let colorIndex = selectedColorIndexPath?.item
        else {
            return
        }

        let tracker = Tracker(
            id: UUID(),
            title: title,
            color: colors[colorIndex],
            emoji: emojis[emojiIndex],
            schedule: Array(selectedDays)
        )

        delegate?.didCreateTracker(tracker, categoryTitle: categoryTitle)
        dismiss(animated: true)
    }

    @objc
    private func categoryButtonTapped() {
        let viewModel = CategoryListViewModel(
            categoryStore: TrackerCategoryStore(context: CoreDataStack.shared.context),
            selectedCategoryTitle: selectedCategoryTitle
        )
        let categoryViewController = CategoryListViewController(viewModel: viewModel)
        categoryViewController.delegate = self
        present(categoryViewController, animated: true)
    }

    @objc
    private func scheduleButtonTapped() {
        let scheduleViewController = ScheduleViewController(selectedDays: selectedDays)
        scheduleViewController.delegate = self
        present(scheduleViewController, animated: true)
    }

    @objc
    private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc
    private func keyboardWillChangeFrame(_ notification: Notification) {
        guard
            let userInfo = notification.userInfo,
            let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
            let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval
        else {
            return
        }

        let keyboardFrameInView = view.convert(keyboardFrame, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrameInView.minY - view.safeAreaInsets.bottom)

        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = overlap
            self.scrollView.verticalScrollIndicatorInsets.bottom = overlap
        }
    }
}

extension CreateTrackerViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        MenuRow.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath)
        let row = MenuRow(rawValue: indexPath.row)

        switch row {
        case .category:
            cell.contentConfiguration = makeMenuCellConfiguration(
                title: "Категория",
                subtitle: selectedCategoryTitle
            )

        case .schedule:
            let subtitle = scheduleText()
            cell.contentConfiguration = makeMenuCellConfiguration(
                title: "Расписание",
                subtitle: subtitle.isEmpty ? nil : subtitle
            )

        case .none:
            break
        }

        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = .clear
        cell.backgroundConfiguration = background
        cell.backgroundColor = .clear
        cell.selectionStyle = .default
        cell.accessoryType = .disclosureIndicator

        return cell
    }
}

extension CreateTrackerViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        AppDesign.applyCellAppearance(to: cell, at: indexPath, in: tableView)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch MenuRow(rawValue: indexPath.row) {
        case .category where selectedCategoryTitle != nil:
            return 91
        case .schedule where !selectedDays.isEmpty:
            return 91
        default:
            return 75
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        switch MenuRow(rawValue: indexPath.row) {
        case .category:
            categoryButtonTapped()
        case .schedule:
            scheduleButtonTapped()
        case .none:
            break
        }
    }
}

extension CreateTrackerViewController: CategoryListViewControllerDelegate {

    func didSelectCategory(title: String) {
        selectedCategoryTitle = title
        updateMenuTableViewHeight()
        menuTableView.reloadRows(
            at: [IndexPath(row: MenuRow.category.rawValue, section: 0)],
            with: .automatic
        )
        updateCreateButtonState()
    }
}

extension CreateTrackerViewController: ScheduleViewControllerDelegate {

    func didSelectDays(_ days: Set<WeekDay>) {
        selectedDays = days
        updateMenuTableViewHeight()
        menuTableView.reloadData()
        updateCreateButtonState()
    }
}

extension CreateTrackerViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

extension CreateTrackerViewController: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        CollectionSection.allCases.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        switch CollectionSection(rawValue: section)! {
        case .emoji:
            return emojis.count
        case .color:
            return colors.count
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        switch CollectionSection(rawValue: indexPath.section)! {
        case .emoji:
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCollectionViewCell.reuseIdentifier,
                for: indexPath
            ) as? EmojiCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.configure(
                with: emojis[indexPath.item],
                isSelected: selectedEmojiIndexPath == indexPath
            )
            return cell
        case .color:
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ColorCollectionViewCell.reuseIdentifier,
                for: indexPath
            ) as? ColorCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.configure(
                with: colors[indexPath.item],
                isSelected: selectedColorIndexPath == indexPath
            )
            return cell
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: CollectionHeaderView.reuseIdentifier,
            for: indexPath
        ) as? CollectionHeaderView else {

            return UICollectionReusableView()
        }
        header.configure(
            title: CollectionSection(rawValue: indexPath.section)!.title
        )
        return header
    }
}

extension CreateTrackerViewController: UICollectionViewDelegateFlowLayout {
    
    // 1. Жестко задаем квадратный размер 52x52, чтобы ячейки не вытягивались в прямоугольники
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 52, height: 52)
    }
    
    // 2. Отступы секции: сверху/снизу по 24, а слева/справа по 18 пунктов от краев экрана
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 24, left: 0, bottom: 24, right: 0)
    }
    
    // 3. Расстояние между СТРОКАМИ (вертикальный отступ) — делаем его равным горизонтальному
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    // 4. Минимальное расстояние между МЕЖДУ ЯЧЕЙКАМИ (горизонтальный отступ)
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    // ДОБАВИТЬ этот метод внутрь UICollectionViewDelegateFlowLayout
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        // Высота заголовка 30 пунктов (подстройте под ваш макет, если нужно больше отступа сверху)
        return CGSize(width: collectionView.frame.width, height: 20)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        guard let section = CollectionSection(rawValue: indexPath.section) else {
            return
        }

        switch section {
        case .emoji:
            let previousIndexPath = selectedEmojiIndexPath
            selectedEmojiIndexPath = indexPath

            var indexPathsToReload = [indexPath]
            if let previousIndexPath, previousIndexPath != indexPath {
                indexPathsToReload.append(previousIndexPath)
            }
            collectionView.reloadItems(at: indexPathsToReload)

        case .color:
            let previousIndexPath = selectedColorIndexPath
            selectedColorIndexPath = indexPath

            var indexPathsToReload = [indexPath]
            if let previousIndexPath, previousIndexPath != indexPath {
                indexPathsToReload.append(previousIndexPath)
            }
            collectionView.reloadItems(at: indexPathsToReload)
        }

        updateCreateButtonState()
    }
}
