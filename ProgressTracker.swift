// ProgressTracker.swift
// Saves and restores the user's last mystery set and page using UserDefaults

import Foundation
import SwiftUI

// MARK: - Progress Store

class RosaryProgress: ObservableObject {
    static let shared = RosaryProgress()

    private let mysteryKey = "lastMysteryType"
    private let pageKey    = "lastPageIndex"
    private let dateKey    = "lastSavedDate"

    @Published var lastMysteryType: MysteryType?
    @Published var lastPageIndex: Int = 0

    private init() {
        load()
    }

    func save(mystery: MysteryType, page: Int) {
        lastMysteryType = mystery
        lastPageIndex   = page
        UserDefaults.standard.set(mystery.rawValue, forKey: mysteryKey)
        UserDefaults.standard.set(page, forKey: pageKey)
        UserDefaults.standard.set(Date(), forKey: dateKey)
    }

    func clear() {
        lastMysteryType = nil
        lastPageIndex   = 0
        UserDefaults.standard.removeObject(forKey: mysteryKey)
        UserDefaults.standard.removeObject(forKey: pageKey)
        UserDefaults.standard.removeObject(forKey: dateKey)
    }

    var lastSavedDate: Date? {
        UserDefaults.standard.object(forKey: dateKey) as? Date
    }

    var resumeSummary: String? {
        guard let mystery = lastMysteryType,
              let date = lastSavedDate else { return nil }

        let page = lastPageIndex
        let pageLabel: String
        if page < mystery.mysteries.count {
            pageLabel = mystery.mysteries[page].title
        } else {
            pageLabel = "St. Joseph Prayer"
        }

        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        let timeAgo = formatter.localizedString(for: date, relativeTo: Date())

        return "Resume: \(mystery.shortName) · \(pageLabel) · \(timeAgo)"
    }

    private func load() {
        guard let raw = UserDefaults.standard.string(forKey: mysteryKey),
              let mystery = MysteryType(rawValue: raw) else { return }
        lastMysteryType = mystery
        lastPageIndex   = UserDefaults.standard.integer(forKey: pageKey)
    }
}
