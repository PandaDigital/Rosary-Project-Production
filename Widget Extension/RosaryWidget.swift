// RosaryWidget.swift
// WidgetKit Extension — Small (2×2), Medium (4×2), and Large (4×4) widgets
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
            //bg

            VStack(alignment: .leading, spacing: 0) {
                Text("The Holy Rosary")
                    .font(.system(size: 8.5, weight: .regular))
                    .kerning(0.8)
                    .textCase(.uppercase)
                    .foregroundColor(.white)
                    .padding(.bottom, 5)

                Text(dayLabel)
                    .font(.system(size: 9, weight: .medium))
                    .kerning(1.8)
                    .textCase(.uppercase)
                    .foregroundColor(accent.opacity(0.85))
                    .padding(.bottom, 6)

                Text(entry.mysteryType.displayName)
                    .font(.custom("Georgia", size: 23))
                    .foregroundColor(accent)
                    .lineLimit(2)
                    .minimumScaleFactor(0.54)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)

                Rectangle()
                    .fill(accent.opacity(0.5))
                    .frame(height: 1)
                    .padding(.bottom, 10)

                Spacer()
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
            //bg

            HStack(spacing: 0) {
                // Left panel
                VStack(alignment: .leading, spacing: 0) {
                    Text("The Holy Rosary")
                        .font(.system(size: 8.5, weight: .regular))
                        .kerning(0.8)
                        .textCase(.uppercase)
                        .foregroundColor(.white)
                        .padding(.bottom, 5)

                    Text(dayLabel.uppercased())
                        .font(.system(size: 8.5, weight: .medium))
                        .kerning(1.6)
                        .foregroundColor(accent.opacity(0.85))
                        .padding(.bottom, 6)

                    Text(entry.mysteryType.displayName)
                        .font(.custom("Georgia", size: 17))
                        .foregroundColor(accent)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 5)

                    Spacer()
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
                VStack(alignment: .leading, spacing: 4) {
                    Text("TODAY'S MYSTERIES")
                        .font(.system(size: 7.5, weight: .bold))
                        .kerning(1.4)
                        .foregroundColor(accent)
                        .padding(.bottom, 2)

                    ForEach(Array(entry.mysteryType.mysteries.prefix(5).enumerated()), id: \.offset) { idx, m in
                        HStack(alignment: .top, spacing: 5) {
                            ZStack {
                                Circle()
                                    .fill(accent.opacity(idx == 0 ? 1 : 0.18))
                                    .frame(width: 11, height: 11)
                                Text("\(idx + 1)")
                                    .font(.system(size: 6.5, weight: .bold))
                                    .foregroundColor(idx == 0 ? .black : accent)
                            }

                            Text(m.title)
                                .font(.system(size: 11.5, weight: idx == 0 ? .medium : .light))
                                .foregroundColor(idx == 0 ? textPrimary : textMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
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

// MARK: - Large Widget (4×4)

struct RosaryLargeWidgetView: View {
    let entry: RosaryEntry
    var scale: CGFloat = 1
    var mysteryLineLimit = 1

    private var accent: Color { entry.mysteryType.accent }
    private let bg            = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let textPrimary   = Color(red: 0.925, green: 0.925, blue: 0.925)
    private let textSecondary = Color(red: 0.776, green: 0.776, blue: 0.776)
    private let textMuted     = Color(red: 0.420, green: 0.420, blue: 0.420)

    var body: some View {
        ZStack {
            //bg

            VStack(alignment: .leading, spacing: 0) {
                Text("The Holy Rosary")
                    .font(.system(size: 9 * scale, weight: .regular))
                    .kerning(1)
                    .textCase(.uppercase)
                    .foregroundColor(.white)
                    .padding(.bottom, 5 * scale)

                Text(dayLabel.uppercased())
                    .font(.system(size: 8.5 * scale, weight: .medium))
                    .kerning(1.8)
                    .foregroundColor(accent.opacity(0.85))
                    .padding(.bottom, 7 * scale)

                Text(entry.mysteryType.displayName)
                    .font(.custom("Georgia", size: 25 * scale))
                    .foregroundColor(accent)
                    .lineLimit(2)
                    .minimumScaleFactor(0.62)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10 * scale)

                Rectangle()
                    .fill(accent.opacity(0.45))
                    .frame(height: 1)
                    .padding(.bottom, 9 * scale)

                Text("TODAY'S MYSTERIES")
                    .font(.system(size: 8.5 * scale, weight: .bold))
                    .kerning(1.6)
                    .foregroundColor(accent)
                    .padding(.bottom, 6 * scale)

                VStack(spacing: 4 * scale) {
                    ForEach(Array(entry.mysteryType.mysteries.prefix(5).enumerated()), id: \.offset) { idx, mystery in
                        HStack(alignment: .firstTextBaseline, spacing: 9 * scale) {
                            ZStack {
                                Circle()
                                    .fill(accent.opacity(idx == 0 ? 1 : 0.18))
                                    .frame(width: 15 * scale, height: 15 * scale)
                                Text("\(idx + 1)")
                                    .font(.system(size: 8 * scale, weight: .bold))
                                    .foregroundColor(idx == 0 ? .black : accent)
                            }
                            .frame(width: 15 * scale, height: 15 * scale)

                            VStack(alignment: .leading, spacing: 2 * scale) {
                                Text(mystery.title)
                                    .font(.system(size: 14.2 * scale, weight: idx == 0 ? .semibold : .regular))
                                    .foregroundColor(idx == 0 ? textPrimary : textSecondary)
                                    .lineLimit(mysteryLineLimit)
                                    .minimumScaleFactor(0.65)
                                    .fixedSize(horizontal: false, vertical: mysteryLineLimit > 1)

                                Text(mystery.virtue)
                                    .font(.custom("Georgia-Italic", size: 9.6 * scale))
                                    .foregroundColor(idx == 0 ? accent.opacity(0.9) : textMuted)
                                    .lineLimit(mysteryLineLimit)
                                    .minimumScaleFactor(0.75)
                                    .fixedSize(horizontal: false, vertical: mysteryLineLimit > 1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18 * scale)
            .padding(.vertical, 30 * scale)
        }
        .widgetURL(URL(string: "holyrosary://open?mystery=\(entry.mysteryType.rawValue)"))
    }

    private var dayLabel: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMMM d"
        return fmt.string(from: entry.date)
    }
}

// MARK: - Extra Large Portrait Widget

struct RosaryExtraLargePortraitWidgetView: View {
    let entry: RosaryEntry

    var body: some View {
        GeometryReader { geometry in
            let scale = min(1.65, max(1, geometry.size.height / 385))
            ViewThatFits(in: .vertical) {
                RosaryLargeWidgetView(entry: entry, scale: scale, mysteryLineLimit: 2)
                    .fixedSize(horizontal: false, vertical: true)
                RosaryLargeWidgetView(entry: entry, scale: max(1, scale * 0.94), mysteryLineLimit: 2)
                    .fixedSize(horizontal: false, vertical: true)
                RosaryLargeWidgetView(entry: entry, scale: max(1, scale * 0.88), mysteryLineLimit: 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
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
        .supportedFamilies(supportedFamilies)
    }

    private var supportedFamilies: [WidgetFamily] {
        let families: [WidgetFamily] = [.systemSmall, .systemMedium, .systemLarge]
        if #available(iOS 27.0, *) {
            return families + [.systemExtraLargePortrait]
        }
        return families
    }
}

// MARK: - Entry View (dispatches by family)

struct RosaryWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: RosaryEntry

    var body: some View {
        if #available(iOS 27.0, *), family == .systemExtraLargePortrait {
            RosaryExtraLargePortraitWidgetView(entry: entry)
        } else {
            switch family {
            case .systemSmall:
                RosarySmallWidgetView(entry: entry)
            case .systemLarge:
                RosaryLargeWidgetView(entry: entry)
            default:
                RosaryMediumWidgetView(entry: entry)
            }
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

#Preview("Large", as: .systemLarge) {
    RosaryWidget()
} timeline: {
    RosaryEntry(date: .now, mysteryType: .luminous, todayMystery: Mystery.luminous[0])
}
