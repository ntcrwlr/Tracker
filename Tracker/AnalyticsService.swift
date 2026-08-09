//
//  AnalyticsService.swift
//  Tracker
//
//  Created by Сергей Бушков on 09.08.2026.
//

import AppMetricaCore

protocol AnalyticsServiceProtocol {
    func reportOpen()
    func reportClose()
    func reportClick(item: String)
}

final class AnalyticsService: AnalyticsServiceProtocol {

    func reportOpen() {
        report(event: "open")
    }

    func reportClose() {
        report(event: "close")
    }

    func reportClick(item: String) {
        report(event: "click", item: item)
    }

    private func report(event: String, item: String? = nil) {
        var parameters: [AnyHashable: Any] = [
            "event": event,
            "screen": "Main"
        ]

        if let item {
            parameters["item"] = item
        }

        print("Analytics event:", parameters)

        AppMetrica.reportEvent(
            name: "main",
            parameters: parameters,
            onFailure: { error in
                print("Analytics error:", error.localizedDescription)
            }
        )
    }
}
