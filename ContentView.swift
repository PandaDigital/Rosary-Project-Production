// ContentView.swift
// Home screen — shows today's mystery and allows browsing all sets

import SwiftUI
import UserNotifications

struct ContentView: View {
    @State private var activeMystery: MysteryType? = nil
    @State private var resumePage: Int = 0
    @State private var showAllMysteries = false
    @State private var showSettings = false
    @StateObject private var progress = RosaryProgress.shared
    let termsAcceptedAt: Date
    let today = todaysMysteryType()
    private let homeAccent = Color(red: 0.533, green: 0.667, blue: 0.800)

    var body: some View {
        ZStack {
            if let mystery = activeMystery {
                MysterySetView(type: mystery, onBack: { activeMystery = nil })
                    .transition(.move(edge: .trailing))
            } else {
                homeView
                    .transition(.move(edge: .leading))
                    .accentColor(homeAccent)
                    .tint(homeAccent)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: activeMystery)
        .sheet(isPresented: $showAllMysteries) {
            mysteryPicker
        }
        .sheet(isPresented: $showSettings) {
            DailyReminderSettingsView(accentColor: homeAccent, termsAcceptedAt: termsAcceptedAt)
        }
    }

    private var homeView: some View {
        ZStack {
            Color(red: 0.102, green: 0.102, blue: 0.102).ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    dateBadge
                        .padding(.top, 24)
                        .padding(.horizontal, 24)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("The Holy\nRosary")
                            .font(.custom("Georgia", size: 58))
                            .foregroundColor(homeAccent)
                            .lineSpacing(2)
                            .onTapGesture(count: 3) {
                                showAllMysteries = true
                            }

                        Text("Meditations for each day")
                            .font(.custom("Georgia-Italic", size: 20))
                            .foregroundColor(Color(red: 0.925, green: 0.925, blue: 0.925).opacity(0.55))
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 24)

                    Rectangle()
                        .fill(
                            LinearGradient(colors: [homeAccent.opacity(0.45), .clear],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(height: 1)
                        .padding(.top, 24)
                        .padding(.horizontal, 24)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Each day of the week is traditionally dedicated to a particular set of mysteries. Select today's mysteries to begin your meditation, or explore others.")
                            .font(.system(size: 16, weight: .light))
                            .foregroundColor(Color(red: 0.776, green: 0.776, blue: 0.776))
                            .lineSpacing(6)

                        PrayerIconHintLine(accentColor: homeAccent)
                    }
                        .padding(.top, 28)
                        .padding(.horizontal, 24)

                    // Resume banner
                    if let summary = progress.resumeSummary,
                       let lastMystery = progress.lastMysteryType {
                        Button(action: {
                            resumePage = progress.lastPageIndex
                            activeMystery = lastMystery
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(lastMystery.accent)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Continue where you left off")
                                        .font(.system(size: 11, weight: .bold))
                                        .kerning(0.5)
                                        .foregroundColor(lastMystery.accent)
                                    Text(summary)
                                        .font(.system(size: 11, weight: .light))
                                        .foregroundColor(Color(red: 0.776, green: 0.776, blue: 0.776))
                                        .lineLimit(1)
                                }

                                Spacer()

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(red: 0.420, green: 0.420, blue: 0.420))
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .background(Color(red: 0.165, green: 0.165, blue: 0.165))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(lastMystery.accent.opacity(0.4), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.top, 20)
                        .padding(.horizontal, 24)
                    }

                    VStack(spacing: 14) {
                        ForEach(visibleMysteries) { mystery in
                            MysteryCardView(mystery: mystery, isToday: mystery == today)
                                .onTapGesture {
                                    if mystery == today {
                                        activeMystery = mystery
                                    }
                                }
                        }
                    }
                    .padding(.top, 28)
                    .padding(.horizontal, 24)

                    Button(action: {
                        showSettings = true
                    }) {
                        HStack(spacing: 9) {
                            Image(systemName: "gearshape")
                                .font(.system(size: 24, weight: .regular))

                            Text("Settings")
                                .font(.custom("Georgia-Italic", size: 17))
                        }
                        .foregroundColor(homeAccent)
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 22)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 42)
                    .accessibilityLabel("Settings")
                }
            }
        }
    }

    private var mysteryPicker: some View {
        ZStack {
            Color(red: 0.102, green: 0.102, blue: 0.102).ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Browse All Mysteries")
                    .font(.custom("Georgia-Italic", size: 22))
                    .foregroundColor(homeAccent)
                    .padding(.top, 32)
                    .padding(.bottom, 24)

                ForEach(MysteryType.allCases) { mystery in
                    Button(action: {
                        showAllMysteries = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            activeMystery = mystery
                        }
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(mystery.displayName)
                                    .font(.custom("Georgia", size: 20))
                                    .foregroundColor(mystery.accent)
                                Text(mystery.days)
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(Color(red: 0.420, green: 0.420, blue: 0.420))
                            }
                            Spacer()
                            if mystery == today {
                                Text("TODAY")
                                    .font(.system(size: 9, weight: .bold))
                                    .kerning(1.5)
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(mystery.accent)
                                    .clipShape(Capsule())
                            }
                            Image(systemName: "arrow.right")
                                .foregroundColor(Color(red: 0.420, green: 0.420, blue: 0.420))
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 18)
                        .background(Color(red: 0.165, green: 0.165, blue: 0.165))
                        .overlay(
                            Rectangle()
                                .fill(Color.white.opacity(0.05))
                                .frame(height: 1),
                            alignment: .bottom
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                Spacer()
            }
        }
    }

    private var visibleMysteries: [MysteryType] {
        MysteryType.allCases.filter { mystery in
            switch mystery {
            case .advent, .christmas, .stJoseph:
                return mystery == today
            case .adoration:
                return false
            default:
                return true
            }
        }
    }

    private var dateBadge: some View {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        let dateStr = formatter.string(from: Date())

        return HStack(spacing: 8) {
            Circle()
                .fill(homeAccent)
                .frame(width: 6, height: 6)
            Text(dateStr)
                .font(.system(size: 11, weight: .regular))
                .kerning(2)
                .textCase(.uppercase)
                .foregroundColor(homeAccent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(Color(red: 0.200, green: 0.200, blue: 0.200))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Mystery Card

struct MysteryCardView: View {
    let mystery: MysteryType
    let isToday: Bool

    private let cardBg   = Color(red: 0.165, green: 0.165, blue: 0.165)
    private let mutedCol = Color(red: 0.420, green: 0.420, blue: 0.420)

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            // Left accent bar
            Rectangle()
                .fill(mystery.accent)
                .frame(width: 3)
                .opacity(isToday ? 1 : 0)

            VStack(alignment: .leading, spacing: 5) {
                Text(mystery.days.uppercased())
                    .font(.system(size: 10.5, weight: .regular))
                    .kerning(2.2)
                    .foregroundColor(isToday ? mystery.accent : mutedCol)

                Text(mystery.displayName)
                    .font(.custom("Georgia", size: 24))
                    .foregroundColor(mystery.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(mystery.subtitle)
                    .font(.custom("Georgia-Italic", size: 13.5))
                    .foregroundColor(mutedCol)
                    .lineLimit(2)

                if isToday {
                    HStack(spacing: 5) {
                        Text("✦")
                            .font(.system(size: 8))
                        Text("TODAY'S MYSTERIES")
                            .font(.system(size: 9, weight: .bold))
                            .kerning(1.5)
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(mystery.accent)
                    .clipShape(Capsule())
                    .padding(.top, 4)
                }
            }
            .padding(.leading, isToday ? 14 : 18)
            .padding(.vertical, 20)

            Spacer()

            if isToday {
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(mutedCol)
                    .padding(.trailing, 20)
            }
        }
        .background(cardBg)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isToday ? mystery.accent.opacity(0.8) : Color.white.opacity(0.08),
                    lineWidth: 1
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .opacity(isToday ? 1 : 0.38)
        .grayscale(isToday ? 0 : 0.5)
    }
}

private struct DailyReminderSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("dailyRosaryReminderEnabled") private var reminderEnabled = false
    @AppStorage("dailyRosaryReminderHour") private var reminderHour = 8
    @AppStorage("dailyRosaryReminderMinute") private var reminderMinute = 0

    let accentColor: Color
    let termsAcceptedAt: Date

    @State private var showTerms = false
    @State private var selectedTime = Date()
    @State private var pendingEnabled = false
    @State private var statusMessage: String?

    private let backgroundColor = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let panelColor = Color(red: 0.165, green: 0.165, blue: 0.165)
    private let textColor = Color(red: 0.925, green: 0.925, blue: 0.925)
    private let mutedTextColor = Color(red: 0.776, green: 0.776, blue: 0.776)
    private static let reminderIdentifier = "dailyRosaryReminder"

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text("Daily Reminder")
                        .font(.custom("Georgia-Italic", size: 26))
                        .foregroundColor(accentColor)

                    Spacer()

                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(accentColor)
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .accessibilityLabel("Close")
                }

                VStack(spacing: 18) {
                    Toggle(isOn: $pendingEnabled) {
                        Text("Daily reminder")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(textColor)
                    }
                    .tint(accentColor)

                    DatePicker(
                        "Time",
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .frame(maxWidth: .infinity)
                    .disabled(!pendingEnabled)
                    .opacity(pendingEnabled ? 1 : 0.45)
                }
                .padding(18)
                .background(panelColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(accentColor.opacity(0.45), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))

                if let statusMessage {
                    Text(statusMessage)
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(mutedTextColor)
                        .lineSpacing(4)
                }

                termsButton

                Spacer()

                Button(action: saveReminder) {
                    Text(pendingEnabled ? "Set Reminder" : "Turn Off Reminder")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(accentColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(accentColor, lineWidth: 1.2)
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showTerms) {
            TermsAndConditionsView(mode: .review(acceptedAt: termsAcceptedAt))
        }
        .onAppear {
            pendingEnabled = reminderEnabled
            selectedTime = storedReminderDate
        }
    }

    private var termsButton: some View {
        Button {
            showTerms = true
        } label: {
            HStack {
                Text("Terms and Conditions")
                    .font(.system(size: 15, weight: .regular))
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .regular))
                    .accessibilityHidden(true)
            }
            .foregroundColor(accentColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .background(panelColor)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(accentColor.opacity(0.45), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var storedReminderDate: Date {
        let calendar = Calendar.current
        let now = Date()
        return calendar.date(
            bySettingHour: reminderHour,
            minute: reminderMinute,
            second: 0,
            of: now
        ) ?? now
    }

    private func saveReminder() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        reminderHour = components.hour ?? reminderHour
        reminderMinute = components.minute ?? reminderMinute

        guard pendingEnabled else {
            reminderEnabled = false
            removeReminder()
            dismiss()
            return
        }

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                guard granted else {
                    reminderEnabled = false
                    pendingEnabled = false
                    statusMessage = "Notifications are turned off in Settings."
                    return
                }

                reminderEnabled = true
                scheduleReminder(hour: reminderHour, minute: reminderMinute)
                dismiss()
            }
        }
    }

    private func scheduleReminder(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "The Holy Rosary"
        content.body = "It is time for your daily Rosary meditation."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: hour, minute: minute),
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: Self.reminderIdentifier,
            content: content,
            trigger: trigger
        )

        removeReminder()
        UNUserNotificationCenter.current().add(request)
    }

    private func removeReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [Self.reminderIdentifier]
        )
    }
}

private struct InlinePrayerGuideIcon: View {
    let accentColor: Color
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24)
                .stroke(accentColor, lineWidth: max(1.2, size * 0.065))

            Image("RosaryPrayerGuideIcon")
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundColor(accentColor)
                .scaleEffect(1.35)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct PrayerIconHintLine: View {
    let accentColor: Color
    private let textColor = Color(red: 0.776, green: 0.776, blue: 0.776)
    private let leadingWords = "For instructions on how to pray the Rosary, or help with the prayers look for this "
        .split(separator: " ")
        .map(String.init)

    var body: some View {
        WrappingInlineLayout(horizontalSpacing: 4, verticalSpacing: 6) {
            ForEach(Array(leadingWords.enumerated()), id: \.offset) { _, word in
                Text(word)
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(textColor)
            }

            HStack(alignment: .center, spacing: 0) {
                Text("icon")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(textColor)

                Color.clear
                    .frame(width: 6)

                InlinePrayerGuideIcon(accentColor: accentColor, size: 24.6)

                Text(".")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(textColor)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("For instructions on how to pray the Rosary, or help with the prayers look for this icon.")
    }
}

private struct WrappingInlineLayout: Layout {
    let horizontalSpacing: CGFloat
    let verticalSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let layout = arrangedSubviews(for: subviews, maxWidth: maxWidth)
        return layout.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let layout = arrangedSubviews(for: subviews, maxWidth: bounds.width)

        for item in layout.items {
            let yOffset = (item.lineHeight - item.size.height) / 2
            subviews[item.index].place(
                at: CGPoint(x: bounds.minX + item.origin.x, y: bounds.minY + item.origin.y + yOffset),
                proposal: ProposedViewSize(item.size)
            )
        }
    }

    private func arrangedSubviews(for subviews: Subviews, maxWidth: CGFloat) -> (items: [Item], size: CGSize) {
        var items: [Item] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        var currentLineStart = 0
        var widestLine: CGFloat = 0

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let spacing = x == 0 ? 0 : horizontalSpacing

            if x > 0, x + spacing + size.width > maxWidth {
                updateLineHeight(lineHeight, in: &items, from: currentLineStart)
                widestLine = max(widestLine, x)
                y += lineHeight + verticalSpacing
                x = 0
                lineHeight = 0
                currentLineStart = items.count
            }

            let origin = CGPoint(x: x == 0 ? 0 : x + horizontalSpacing, y: y)
            items.append(Item(index: index, origin: origin, size: size, lineHeight: max(lineHeight, size.height)))
            x = origin.x + size.width
            lineHeight = max(lineHeight, size.height)
        }

        updateLineHeight(lineHeight, in: &items, from: currentLineStart)

        widestLine = max(widestLine, x)
        return (items, CGSize(width: min(widestLine, maxWidth), height: y + lineHeight))
    }

    private func updateLineHeight(_ lineHeight: CGFloat, in items: inout [Item], from startIndex: Int) {
        guard startIndex < items.count else { return }
        for index in startIndex..<items.count {
            items[index].lineHeight = lineHeight
        }
    }

    private struct Item {
        let index: Int
        let origin: CGPoint
        let size: CGSize
        var lineHeight: CGFloat
    }
}

#Preview {
    ContentView(termsAcceptedAt: .now)
}
