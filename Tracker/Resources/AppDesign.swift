//
//  AppDesign.swift
//  Tracker
//
//  Created by Сергей Бушков on 28.06.2026.
//

import UIKit

enum AppDesign {

    static var backgroundMain: UIColor {
        UIColor(named: "BackgroundMain") ?? .systemBackground
    }

    static var labelPrimary: UIColor {
        UIColor(named: "LabelPrimary") ?? .label
    }

    static var searchFieldBackground: UIColor {
        UIColor(named: "SearchFieldBackground") ?? .secondarySystemBackground
    }

    static var searchPlaceholder: UIColor {
        UIColor(named: "SearchPlaceholder") ?? .placeholderText
    }

    static var datePickerBackground: UIColor {
        UIColor(named: "DatePickerBackground") ?? .clear
    }

    static var datePickerTint: UIColor {
        UIColor(named: "DatePickerTint") ?? .label
    }

    static var tabBarUnselected: UIColor {
        UIColor(named: "TabBarUnselected") ?? .systemGray
    }

    static var containerBackground: UIColor {
        UIColor(named: "ContainerBackground") ?? containerBackgroundColor
    }

    static var adaptiveSeparatorColor: UIColor {
        UIColor(named: "SeparatorColor") ?? separatorColor
    }

    static let containerBackgroundColor = UIColor(
        red: 246 / 255,
        green: 247 / 255,
        blue: 249 / 255,
        alpha: 1
    )
    static let selectionBackgroundColor = UIColor(
        red: 230 / 255,
        green: 232 / 255,
        blue: 235 / 255,
        alpha: 1
    )
    static let containerCornerRadius: CGFloat = 16
    static let separatorColor = UIColor(
        red: 0.902,
        green: 0.902,
        blue: 0.922,
        alpha: 1
    )

    static let collectionItemsPerRow: CGFloat = 6
    static let collectionItemHeight: CGFloat = 52
    static let collectionLineSpacing: CGFloat = 0
    static let collectionInteritemSpacing: CGFloat = 0
    static let collectionSectionHeaderHeight: CGFloat = 32

    static func collectionItemSize(for collectionViewWidth: CGFloat) -> CGSize {
        let totalSpacing = collectionInteritemSpacing * (collectionItemsPerRow - 1)
        let itemWidth = floor((collectionViewWidth - totalSpacing) / collectionItemsPerRow)
        return CGSize(width: itemWidth, height: collectionItemHeight)
    }

    static func configureTableContainer(_ tableView: UITableView) {
        tableView.backgroundColor = .clear
        tableView.separatorColor = adaptiveSeparatorColor
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.isScrollEnabled = false
        tableView.tableFooterView = UIView()
        tableView.sectionHeaderHeight = 0
        tableView.sectionFooterHeight = 0
    }

    static func applyCellAppearance(to cell: UITableViewCell, at indexPath: IndexPath, in tableView: UITableView) {
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = containerBackground

        let isLastRow = indexPath.row == tableView.numberOfRows(inSection: indexPath.section) - 1
        if isLastRow {
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        } else {
            cell.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        }
    }

    static func configureTabBarAppearance(_ tabBar: UITabBar) {
        let selectedColor = UIColor(red: 0.216, green: 0.447, blue: 0.898, alpha: 1)
        let unselectedColor = tabBarUnselected

        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = unselectedColor
        tabBar.backgroundColor = backgroundMain

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = backgroundMain
        appearance.shadowColor = .clear

        [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance].forEach { itemAppearance in
            itemAppearance.normal.iconColor = unselectedColor
            itemAppearance.normal.titleTextAttributes = [.foregroundColor: unselectedColor]
            itemAppearance.selected.iconColor = selectedColor
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: selectedColor]
        }

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
}
