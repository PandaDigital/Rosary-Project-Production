// RosaryWidget.swift
// WidgetKit Extension — Small (2×2) and Medium (4×2) widgets
//
// ADD THIS FILE to a new "Widget Extension" target in Xcode (not the main app target).
// The RosaryModel.swift file must be in BOTH targets (check its Target Membership).

import WidgetKit
import SwiftUI

// MARK: - Timeline Provider

struct RosaryProvider: TimelineProvider {

    func placeholder(in context: Context) -> RosaryEntry {
        RosaryEntry(date: Date(), mysteryType: .glorious, todayMystery: Mystery.glorious[0])
    }

    func getSnapshot(in context: Context, completion: @escaping (RosaryEntry) -> Void) {
        let type = todaysMysteryType()
        let entry = RosaryEntry(date: Date(), mysteryType: type, todayMystery: type.mysteries[0])
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RosaryEntry>) -> Void) {
        let type = todaysMysteryType()
        let mystery = type.mysteries[0]
        let entry = RosaryEntry(date: Date(), mysteryType: type, todayMystery: mystery)

        // Refresh daily at midnight
        let midnight = Calendar.current.nextDate(after: Date(),
                                                  matching: DateComponents(hour: 0, minute: 0),
                                                  matchingPolicy: .nextTime)!
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }
}

// MARK: - Entry

struct RosaryEntry: TimelineEntry {
    let date: Date
    let mysteryType: MysteryType
    let todayMystery: Mystery
}

// MARK: - Small Widget (2×2)

struct RosarySmallWidgetView: View {
    let entry: RosaryEntry

    private var accent: Color { entry.mysteryType.accent }
    private let bg      = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let textPrimary   = Color(red: 0.925, green: 0.925, blue: 0.925)
    private let textSecondary = Color(red: 0.776, green: 0.776, blue: 0.776)
    private let textMuted     = Color(red: 0.420, green: 0.420, blue: 0.420)

    var body: some View {
        ZStack {
            bg

            VStack(alignment: .leading, spacing: 0) {
                Text(dayLabel)
                    .font(.system(size: 9, weight: .medium))
                    .kerning(1.8)
                    .textCase(.uppercase)
                    .foregroundColor(accent.opacity(0.85))
                    .padding(.bottom, 6)

                Text(entry.mysteryType.shortName)
                    .font(.custom("Georgia", size: 22))
                    .foregroundColor(accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.bottom, 4)

                Text("Mysteries")
                    .font(.custom("Georgia-Italic", size: 15))
                    .foregroundColor(textPrimary.opacity(0.6))
                    .padding(.bottom, 10)

                Rectangle()
                    .fill(accent.opacity(0.5))
                    .frame(height: 1)
                    .padding(.bottom, 10)

                Text(entry.todayMystery.title)
                    .font(.system(size: 11, weight: .light))
                    .foregroundColor(textSecondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                Spacer()

                HStack(spacing: 4) {
                    Text("✦")
                        .font(.system(size: 7))
                        .foregroundColor(accent.opacity(0.6))
                    Text("The Holy Rosary")
                        .font(.system(size: 8, weight: .regular))
                        .kerning(0.5)
                        .foregroundColor(textMuted)
                }
            }
            .padding(14)
        }
        .widgetURL(URL(string: "holyrosary://open?mystery=\(entry.mysteryType.rawValue)"))
    }

    private var dayLabel: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE"
        return fmt.string(from: entry.date)
    }
}

// MARK: - Medium Widget (4×2)

struct RosaryMediumWidgetView: View {
    let entry: RosaryEntry

    private var accent: Color { entry.mysteryType.accent }
    private let bg          = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let textPrimary = Color(red: 0.925, green: 0.925, blue: 0.925)
    private let textMuted   = Color(red: 0.420, green: 0.420, blue: 0.420)

    var body: some View {
        ZStack {
            bg

            HStack(spacing: 0) {
                // Left panel
                VStack(alignment: .leading, spacing: 0) {
                    Text(dayLabel.uppercased())
                        .font(.system(size: 8.5, weight: .medium))
                        .kerning(1.6)
                        .foregroundColor(accent.opacity(0.85))
                        .padding(.bottom, 6)

                    Text("The \(entry.mysteryType.shortName)")
                        .font(.custom("Georgia", size: 20))
                        .foregroundColor(accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text("Mysteries")
                        .font(.custom("Georgia-Italic", size: 14))
                        .foregroundColor(textPrimary.opacity(0.55))
                        .padding(.bottom, 10)

                    Rectangle()
                        .fill(accent.opacity(0.45))
                        .frame(height: 1)
                        .padding(.bottom, 10)

                    Text(entry.mysteryType.days)
                        .font(.system(size: 9, weight: .regular))
                        .kerning(0.5)
                        .foregroundColor(textMuted)
                        .lineLimit(2)

                    Spacer()

                    HStack(spacing: 4) {
                        Text("✦")
                            .font(.system(size: 7))
                            .foregroundColor(accent.opacity(0.6))
                        Text("The Holy Rosary")
                            .font(.system(size: 8))
                            .foregroundColor(textMuted)
                    }
                }
                .padding(.leading, 16)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)

                // Vertical divider
                Rectangle()
                    .fill(accent.opacity(0.2))
                    .frame(width: 1)
                    .padding(.vertical, 12)

                // Right panel
                VStack(alignment: .leading, spacing: 6) {
                    Text("TODAY'S MYSTERIES")
                        .font(.system(size: 7.5, weight: .bold))
                        .kerning(1.4)
                        .foregroundColor(accent)
                        .padding(.bottom, 2)

                    ForEach(Array(entry.mysteryType.mysteries.prefix(5).enumerated()), id: \.offset) { idx, m in
                        HStack(alignment: .top, spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(accent.opacity(idx == 0 ? 1 : 0.18))
                                    .frame(width: 12, height: 12)
                                Text("\(idx + 1)")
                                    .font(.system(size: 7, weight: .bold))
                                    .foregroundColor(idx == 0 ? .black : accent)
                            }

                            Text(m.title)
                                .font(.system(size: 9.5, weight: idx == 0 ? .medium : .light))
                                .foregroundColor(idx == 0 ? textPrimary : textMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }

                    Spacer()
                }
                .padding(.leading, 12)
                .padding(.trailing, 14)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .widgetURL(URL(string: "holyrosary://open?mystery=\(entry.mysteryType.rawValue)"))
    }

    private var dayLabel: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMM d"
        return fmt.string(from: entry.date)
    }
}

// MARK: - Widget Configuration

struct RosaryWidget: Widget {
    let kind: String = "RosaryWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RosaryProvider()) { entry in
            RosaryWidgetEntryView(entry: entry)
                .containerBackground(Color(red: 0.102, green: 0.102, blue: 0.102), for: .widget)
        }
        .configurationDisplayName("The Holy Rosary")
        .description("Today's mysteries at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Entry View (dispatches by family)

struct RosaryWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: RosaryEntry

    var body: some View {
        switch family {
        case .systemSmall:
            RosarySmallWidgetView(entry: entry)
        case .systemMedium:
            RosaryMediumWidgetView(entry: entry)
        default:
            RosaryMediumWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget Bundle (if this is your only widget extension)

@main
struct RosaryWidgetBundle: WidgetBundle {
    var body: some Widget {
        RosaryWidget()
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    RosaryWidget()
} timeline: {
    RosaryEntry(date: .now, mysteryType: .luminous, todayMystery: Mystery.luminous[0])
}

#Preview("Medium", as: .systemMedium) {
    RosaryWidget()
} timeline: {
    RosaryEntry(date: .now, mysteryType: .luminous, todayMystery: Mystery.luminous[0])
}
