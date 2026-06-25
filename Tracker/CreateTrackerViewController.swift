//
//  CreateTrackerViewController.swift
//  Tracker
//
//  Created by Сергей Бушков on 22.06.2026.
//

import UIKit

protocol CreateTrackerViewControllerDelegate: AnyObject {
    func didCreateTracker(_ tracker: Tracker)
}

final class CreateTrackerViewController: UIViewController {

    private enum MenuRow: Int, CaseIterable {
        case category
        case schedule
    }

    private static let fieldBackgroundColor = UIColor(red: 0.965, green: 0.969, blue: 0.976, alpha: 1)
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
        textField.backgroundColor = Self.fieldBackgroundColor
        textField.layer.cornerRadius = 16
        textField.layer.masksToBounds = true
        textField.returnKeyType = .done
        textField.font = .systemFont(ofSize: 17)
        textField.translatesAutoresizingMaskIntoConstraints = false

        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftView = paddingView
        textField.leftViewMode = .always

        return textField
    }()

    private lazy var menuTableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.isScrollEnabled = false
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.separatorColor = UIColor(red: 0.902, green: 0.902, blue: 0.922, alpha: 1)
        tableView.backgroundColor = Self.fieldBackgroundColor
        tableView.rowHeight = 75
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "MenuCell")
        return tableView
    }()

    private var menuTableViewHeightConstraint: NSLayoutConstraint?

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
        contentView.addSubview(menuTableView)
    }

    private func setupActions() {
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(createButtonTapped), for: .touchUpInside)
        nameTextField.delegate = self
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

            menuTableView.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 24),
            menuTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            menuTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            menuTableView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),

            cancelButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cancelButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            cancelButton.heightAnchor.constraint(equalToConstant: 60),
            cancelButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.43),

            createButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            createButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            createButton.heightAnchor.constraint(equalToConstant: 60),
            createButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.43)
        ])

        menuTableViewHeightConstraint = menuTableView.heightAnchor.constraint(equalToConstant: 150)
        menuTableViewHeightConstraint?.isActive = true
        updateMenuTableViewHeight()
    }

    private func updateMenuTableViewHeight() {
        let scheduleRowHeight: CGFloat = selectedDays.isEmpty ? 75 : 91
        menuTableViewHeightConstraint?.constant = 75 + scheduleRowHeight
    }

    private func updateCreateButtonState() {
        let isEnabled = !selectedDays.isEmpty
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
              !title.isEmpty else {
            return
        }

        let tracker = Tracker(
            id: UUID(),
            title: title,
            color: .systemBlue,
            emoji: "⭐️",
            schedule: Array(selectedDays)
        )

        delegate?.didCreateTracker(tracker)
        dismiss(animated: true)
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
            var configuration = UIListContentConfiguration.cell()
            configuration.text = "Категория"
            configuration.textProperties.font = .systemFont(ofSize: 17)
            configuration.textProperties.color = .black
            cell.contentConfiguration = configuration

        case .schedule:
            var configuration = UIListContentConfiguration.subtitleCell()
            configuration.text = "Расписание"
            configuration.textProperties.font = .systemFont(ofSize: 17)
            configuration.textProperties.color = .black

            let subtitle = scheduleText()
            configuration.secondaryText = subtitle.isEmpty ? nil : subtitle
            configuration.secondaryTextProperties.font = .systemFont(ofSize: 17)
            configuration.secondaryTextProperties.color = UIColor(
                red: 0.682,
                green: 0.686,
                blue: 0.706,
                alpha: 1
            )
            cell.contentConfiguration = configuration

        case .none:
            break
        }

        cell.backgroundColor = Self.fieldBackgroundColor
        cell.selectionStyle = row == .schedule ? .default : .none
        cell.accessoryType = .disclosureIndicator

        return cell
    }
}

extension CreateTrackerViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard MenuRow(rawValue: indexPath.row) == .schedule, !selectedDays.isEmpty else {
            return 75
        }

        return 91
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        guard MenuRow(rawValue: indexPath.row) == .schedule else { return }

        scheduleButtonTapped()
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
