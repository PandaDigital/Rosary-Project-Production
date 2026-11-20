// MysterySetView.swift
// Paged view through all 5 mysteries in a set + closing St. Joseph prayer

import SwiftUI
import Darwin

struct MysterySetView: View {
    let type: MysteryType
    let onBack: () -> Void
    @State private var currentPage = 0

    // Pages: 5 mysteries + 1 St. Joseph closing = 6
    private var totalPages: Int { type.mysteries.count + 1 }
    private var isLastMystery: Bool { currentPage == type.mysteries.count - 1 }
    private var isStJoseph: Bool { currentPage == type.mysteries.count }

    var body: some View {
        ZStack {
            Color.rosaryBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                topBar

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(type.mysteries.enumerated()), id: \.offset) { index, mystery in
                        MysteryPageView(
                            mystery: mystery,
                            mysteryType: type,
                            pageNumber: index + 1,
                            totalPages: type.mysteries.count,
                            isLast: index == type.mysteries.count - 1,
                            onNext: { withAnimation { currentPage = index + 1 } }
                        )
                        .tag(index)
                    }

                    StJosephPageView(accentColor: type.accent, onBack: { onBack() })
                        .tag(type.mysteries.count)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.35), value: currentPage)
            }
        }
        .navigationBarHidden(true)
    }

    private var topBar: some View {
        HStack {
            Button(action: { onBack() }) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("The Holy Rosary")
                        .font(.custom("Georgia-Italic", size: 17))
                        .kerning(1.2)
                        .textCase(.uppercase)
                }
                .foregroundColor(type.accent)
            }

            Spacer()

            // Dot indicators
            HStack(spacing: 7) {
                ForEach(0..<totalPages, id: \.self) { i in
                    Circle()
                        .fill(i == currentPage ? type.accent : Color.rosaryMuted)
                        .frame(width: i == currentPage ? 8 : 5, height: i == currentPage ? 8 : 5)
                        .animation(.spring(response: 0.3), value: currentPage)
                        .onTapGesture { withAnimation { currentPage = i } }
                }
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 54)
        .background(Color(hex: "#212121"))
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

// MARK: - Individual Mystery Page

struct MysteryPageView: View {
    let mystery: Mystery
    let mysteryType: MysteryType
    let pageNumber: Int
    let totalPages: Int
    let isLast: Bool
    let onNext: () -> Void
    @State private var showPrayerGuide = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .center, spacing: 12) {
                        // Mystery tag
                        HStack(spacing: 8) {
                            Circle()
                                .fill(mysteryType.accent)
                                .frame(width: 16, height: 16)
                                .overlay(
                                    Text("\(pageNumber)")
                                        .font(.system(size: 9.5, weight: .bold))
                                        .foregroundColor(.black)
                                )
                            Text("\(mystery.number) \(mysteryType.shortName) Mystery")
                                .font(.system(size: 11.5, weight: .regular))
                                .kerning(1.8)
                                .textCase(.uppercase)
                                .foregroundColor(.rosaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.rosaryElevated)
                        .overlay(
                            Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                        .clipShape(Capsule())

                        Spacer(minLength: 12)

                        prayerGuideButton
                    }
                    .padding(.bottom, 22)

                    // Title
                    Text(mystery.title)
                        .font(.custom("Georgia", size: min(52, 420 / CGFloat(mystery.title.count) * 6)))
                        .foregroundColor(mysteryType.accent)
                        .lineSpacing(3)
                        .padding(.bottom, 8)

                    // Virtue
                    Text(mystery.virtue)
                        .font(.custom("Georgia-Italic", size: 20))
                        .foregroundColor(.rosaryText.opacity(0.65))
                        .padding(.bottom, 36)

                    // Accent line
                    Rectangle()
                        .fill(
                            LinearGradient(colors: [mysteryType.accent.opacity(0.45), .clear],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(height: 1)
                        .padding(.bottom, 36)

                    // Body
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(mystery.body, id: \.self) { paragraph in
                            InlineMarkdownText(
                                paragraph,
                                baseFont: .system(size: 20, weight: .light),
                                boldFont: .system(size: 20, weight: .bold),
                                color: .rosarySecondary,
                                lineSpacing: 7
                            )
                        }
                    }
                    .padding(.bottom, 28)

                    // Prayer card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PRAYER INTENTION")
                            .font(.system(size: 10.5, weight: .bold))
                            .kerning(2)
                            .foregroundColor(mysteryType.accent)

                        InlineMarkdownText(
                            mystery.prayer,
                            baseFont: .custom("Georgia-Italic", size: 17.5),
                            boldFont: .custom("Georgia-BoldItalic", size: 17.5),
                            color: .rosaryText,
                            lineSpacing: 6
                        )
                    }
                    .padding(24)
                    .background(Color.rosaryCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .overlay(
                        Rectangle()
                            .fill(mysteryType.accent)
                            .frame(width: 3)
                            .clipShape(RoundedRectangle(cornerRadius: 8)),
                        alignment: .leading
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.bottom, 32)
                }
                .padding(24)

                mysteryFooter
            }
        }
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showPrayerGuide) {
            RosaryPrayerGuideModal(accentColor: mysteryType.accent)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    @ViewBuilder
    private var mysteryFooter: some View {
        if isLast {
            VStack(alignment: .leading, spacing: 14) {
                mysteryFooterMetadata

                // St. Joseph ornament — tappable to advance to the prayer page
                Button(action: onNext) {
                    VStack(spacing: 10) {
                        Rectangle()
                            .fill(mysteryType.accent)
                            .frame(width: 40, height: 1)
                            .opacity(0.5)
                        Text("St. Joseph, Terror of Demons")
                            .font(.custom("Georgia-Italic", size: 26))
                            .foregroundColor(mysteryType.accent)
                        Text("PRAY FOR US")
                            .font(.system(size: 11, weight: .regular))
                            .kerning(2)
                            .foregroundColor(Color(red: 0.925, green: 0.925, blue: 0.925))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 18)
                    .padding(.bottom, 8)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .mysteryFooterStyle()
        } else {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    mysteryFooterMetadata

                    Spacer()

                    Button(action: onNext) {
                        HStack(spacing: 8) {
                            Text("Next Mystery")
                                .font(.system(size: 15, weight: .bold))
                                .kerning(0.5)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 13)
                        .background(mysteryType.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(color: mysteryType.accent.opacity(0.3), radius: 10, x: 0, y: 4)
                    }
                }
            }
            .mysteryFooterStyle()
        }
    }

    private var prayerGuideButton: some View {
        Button(action: { showPrayerGuide = true }) {
            RosaryPrayerGuideIcon(accentColor: mysteryType.accent, size: 42)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("Open rosary prayers")
        .accessibilityHint("Shows instructions and prayers for the Rosary")
    }

    private var mysteryFooterMetadata: some View {
        VStack(alignment: .leading, spacing: 4) {
            mysteryCountLabel

            if let bibleVerseReference {
                Text(bibleVerseReference)
                    .font(.custom("Georgia-Italic", size: 13))
                    .foregroundColor(.rosarySecondary)
                    .lineLimit(2)
            }
        }
    }

    private var mysteryCountLabel: some View {
        Text("Mystery \(pageNumber) of \(totalPages)")
            .font(.custom("Georgia-Italic", size: 13))
            .foregroundColor(Color(red: 0.420, green: 0.420, blue: 0.420))
    }

    private var bibleVerseReference: String? {
        MysteryVerseReferences.reference(for: mysteryType, pageNumber: pageNumber)
    }
}

private extension View {
    func mysteryFooterStyle() -> some View {
        self
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 48)
            .overlay(
                Rectangle()
                    .fill(Color.white.opacity(0.04))
                    .frame(height: 1),
                alignment: .top
            )
    }
}

private struct RosaryPrayerGuideIcon: View {
    let accentColor: Color
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24)
                .stroke(accentColor, lineWidth: max(1.5, size * 0.065))

            Image("RosaryPrayerGuideIcon")
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundColor(accentColor)
                .scaleEffect(1.35)
        }
        .frame(width: size, height: size)
        .contentShape(RoundedRectangle(cornerRadius: size * 0.24))
    }
}

private enum MysteryVerseReferences {
    static func reference(for mysteryType: MysteryType, pageNumber: Int) -> String? {
        switch mysteryType {
        case .glorious:
            return [
                "Johns 20.8",
                "Acts 1:7-9",
                "Acts 2: 3-4",
                "1 Thessalonians 4:14",
                "Revelation 12:1"
            ][safe: pageNumber - 1]
        case .joyful:
            return [
                "Luke 1:26-28",
                "Luke 1:39-41",
                "Luke 2:7",
                "Luke 2:27-30",
                "Luke 2:45-47"
            ][safe: pageNumber - 1]
        case .sorrowful:
            return [
                "Matthew 26:39",
                "Matthew 27:26",
                "Matthew 27: 28-29",
                "Matthew 27:31-32",
                "Matthew 27:50-51"
            ][safe: pageNumber - 1]
        case .luminous:
            return [
                "Matthew 3:16",
                "John 2:45, 11",
                "Mark 1: 14-15",
                "Luke 9:29-35",
                "Matthew 26:26-27"
            ][safe: pageNumber - 1]
        case .advent:
            return [
                "Isaiah 9: 5-6",
                "Luke 1:26-28",
                "Luke 1:5-25",
                "Matthew 1:18-25",
                "Luke 1:57-66"
            ][safe: pageNumber - 1]
        case .christmas:
            return [
                "Luke 2:8-20",
                "Luke 2:21",
                "Matthew 2:1-12",
                "Matthew 2:16-18",
                "Matthew 2:13-15"
            ][safe: pageNumber - 1]
        case .stJoseph:
            return [
                "Matthew 1:18-25",
                "Luke 2:7",
                "Matthew 2:13-15",
                "Luke 2:51-52",
                nil
            ][safe: pageNumber - 1] ?? nil
        case .adoration:
            return [
                "Exodus 12: 3- 30",
                "Luke 22:17-20",
                "John 6:53-57",
                "John 6: 27-35",
                "Luke 24: 13-35"
            ][safe: pageNumber - 1]
        }
    }
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

private struct RosaryPrayerGuideModal: View {
    let accentColor: Color
    @Environment(\.dismiss) private var dismiss
    @State private var expandedSections: Set<String> = []

    var body: some View {
        ZStack {
            Color.rosaryBg.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Rosary Prayers")
                            .font(.custom("Georgia", size: 30))
                            .foregroundColor(accentColor)

                        Text("Tap a title to expand")
                            .font(.system(size: 11, weight: .regular))
                            .kerning(1.4)
                            .textCase(.uppercase)
                            .foregroundColor(.rosaryMuted)
                    }

                    Spacer()

                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(accentColor)
                            .frame(width: 36, height: 36)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(accentColor.opacity(0.35), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .accessibilityLabel("Close")
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)
                .padding(.bottom, 18)
                .background(Color(hex: "#212121"))
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 1),
                    alignment: .bottom
                )

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(RosaryPrayerGuide.sections) { section in
                            RosaryPrayerSectionRow(
                                section: section,
                                accentColor: accentColor,
                                isExpanded: expandedSections.contains(section.id),
                                onToggle: {
                                    withAnimation(.easeInOut(duration: 0.22)) {
                                        if expandedSections.contains(section.id) {
                                            expandedSections.remove(section.id)
                                        } else {
                                            expandedSections.insert(section.id)
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 18)
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}

private struct RosaryPrayerSectionRow: View {
    let section: RosaryPrayerSection
    let accentColor: Color
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    Text(section.title)
                        .font(.custom("Georgia", size: 19))
                        .foregroundColor(isExpanded ? accentColor : .rosaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(isExpanded ? accentColor : .rosaryMuted)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(18)
            }
            .buttonStyle(PlainButtonStyle())

            if isExpanded {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(section.paragraphs, id: \.self) { paragraph in
                        RosaryPrayerParagraphText(paragraph: paragraph)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 18)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.rosaryCard)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isExpanded ? accentColor.opacity(0.4) : Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct RosaryPrayerParagraphText: View {
    let paragraph: String

    var body: some View {
        formattedText
            .lineSpacing(6)
    }

    private var formattedText: Text {
        markedSegments.reduce(Text("")) { text, segment in
            text + Text(segment.text)
                .font(.system(size: 16.5, weight: segment.isBold ? .bold : .light))
                .foregroundColor(.rosarySecondary)
        }
    }

    private var markedSegments: [(text: String, isBold: Bool)] {
        var segments: [(text: String, isBold: Bool)] = []
        var remaining = paragraph[...]
        var isBold = false

        while let markerRange = remaining.range(of: "**") {
            let text = String(remaining[..<markerRange.lowerBound])
            if !text.isEmpty {
                segments.append((text, isBold))
            }
            isBold.toggle()
            remaining = remaining[markerRange.upperBound...]
        }

        if !remaining.isEmpty {
            segments.append((String(remaining), isBold))
        }

        return segments
    }
}

private struct RosaryPrayerSection: Identifiable {
    let title: String
    let content: String

    var id: String { title }

    var paragraphs: [String] {
        content
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}

private enum RosaryPrayerGuide {
    static let sections: [RosaryPrayerSection] = [
        RosaryPrayerSection(
            title: "How to Pray the Rosary",
            content: """
Start with the **Sign of the Cross** on the Crucifix.


On the first bead, recite the **Apostles' Creed** and the **Our Father**.


On the first of the three beads, pray for an increase in Faith and recite a **Hail Mary**.


On the second of the three beads, pray for an increase in Hope and recite a **Hail Mary**.


On the third of the three beads, pray for an increase in Charity and recite a **Hail Mary**.


Then recite a **Glory Be** and the **Fatima Prayer**.


At the last bead before the breastplate, read the first mystery, and offer your prayers for the prayer intention. Recite an **Our Father**, then a **Hail Mary** for each of the ten grouped beads. After the last **Hail Mary**, recite a **Glory Be** and the **Fatima Prayer**.

After the last repetition, pray the **Salve Regina (Hail Holy Queen)** and then **Rosary Prayer**.

Conclude with the **Sign of the Cross**.
"""
        ),
        RosaryPrayerSection(
            title: "Sign of the Cross",
            content: """
In the name of the Father, and of the Son, and of the Holy Spirit. Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Apostles' Creed",
            content: """
I believe in God, the Father Almighty, 
Creator of Heaven and earth; and in 
Jesus Christ, His only Son Our Lord,
Who was conceived by the Holy Spirit, 
born of the Virgin Mary, suffered under 
Pontius Pilate, was crucified, died, 
and was buried. He descended into hell; 
the third day He rose again from the dead;
He ascended into Heaven, and is seated 
at the right hand of God, the Father almighty; 
from thence He shall come to judge the 
living and the dead.
I believe in the Holy Spirit, 
the holy Catholic Church, 
the communion of saints, 
the forgiveness of sins, 
the resurrection of the 
body and life everlasting. Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Our Father",
            content: """
Our Father, who art in Heaven, 
hallowed be thy name. Thy kingdom come, 
thy will be done, on earth, as it is 
in Heaven. Give us this day our daily bread 
and forgive us our trespasses as we
forgive those who trespass against us; 
and lead us not into temptation, 
but deliver us from evil. Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Hail Mary",
            content: """
Hail Mary,
Full of Grace,
The Lord is with thee. Blessed art 
thou among women,and blessed is the fruit
of thy womb, Jesus.
Holy Mary, Mother of God,
pray for us sinners now,
and at the hour of our death. Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Glory Be",
            content: """
Glory be to the Father,
and to the Son,
and to the Holy Spirit.
As it was in the beginning, is now,
and ever shall be,
world without end. Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Fatima Prayer",
            content: """
O my Jesus, forgive us our sins, save us from 
the fire of hell, lead all souls to Heaven, 
especially those who are in most need of Thy mercy. 
Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Salve Regina (Hail, Holy Queen)",
            content: """
Hail, holy Queen, mother of Mercy.
Hail, our life, our sweetness and our hope.
To thee do we cry, poor banished children of Eve;
to thee do we send up our sighs, mourning and weeping,
in this vale of tears. Turn then, most gracious advocate,
thine eyes of mercy toward us; and after this our exile, show unto us
the blessed fruit of thy womb, Jesus.
O clement, O loving,
O sweet virgin Mary.
Pray for us O Holy Mother of God
That we may be made worthy of the promise of Christ. Amen.
"""
        ),
        RosaryPrayerSection(
            title: "Rosary Prayer",
            content: """
Let us pray.

O God, whose only begotten Son, by His life, death, and resurrection, has purchased for us the rewards of eternal life, grant, we beseech Thee, that meditating upon these mysteries of the Most Holy Rosary of the Blessed Virgin Mary, we may imitate what they contain and obtain what they promise, through the same Christ our Lord. Amen.
"""
        )
    ]
}

// MARK: - St. Joseph Closing Page

struct StJosephPageView: View {
    let accentColor: Color
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // Tag
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 16, height: 16)
                        .overlay(
                            Image(systemName: "cross.fill")
                                .font(.system(size: 7))
                                .foregroundColor(.white)
                        )
                    Text("Closing Prayer")
                        .font(.system(size: 12.5, weight: .regular))
                        .kerning(1.8)
                        .textCase(.uppercase)
                        .foregroundColor(.rosaryText)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Color.rosaryElevated)
                .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1))
                .clipShape(Capsule())
                .padding(.bottom, 22)

                // Title
                Text("St. Joseph")
                    .font(.custom("Georgia", size: 52))
                    .foregroundColor(accentColor)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 4)

                Text("Terror of Demons")
                    .font(.custom("Georgia", size: 36))
                    .fontWeight(.ultraLight)
                    .foregroundColor(accentColor)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom, 28)

                // Accent line
                Rectangle()
                    .fill(
                        LinearGradient(colors: [accentColor.opacity(0.45), .clear],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(height: 1)
                    .padding(.bottom, 32)

                // Prayer text
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(stjosephPrayer.components(separatedBy: "\n\n"), id: \.self) { para in
                        InlineMarkdownText(
                            para,
                            baseFont: .system(size: 20, weight: .light),
                            boldFont: .system(size: 20, weight: .bold),
                            color: .rosarySecondary,
                            lineSpacing: 7
                        )
                    }
                }
                .padding(.bottom, 48)

                // Closing ornament
                VStack(spacing: 12) {
                    Rectangle()
                        .fill(accentColor)
                        .frame(width: 40, height: 1)
                        .opacity(0.5)
                    Text("St. Joseph, Terror of Demons")
                        .font(.custom("Georgia-Italic", size: 26))
                        .foregroundColor(accentColor)
                    Text("PRAY FOR US")
                        .font(.system(size: 11, weight: .regular))
                        .kerning(2)
                        .foregroundColor(.rosaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 48)
            }
            .padding(24)

            // Back button
            Button(action: onBack) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .medium))
                    Text("Back to Mysteries")
                        .font(.system(size: 14, weight: .regular))
                        .kerning(0.3)
                }
                .foregroundColor(.rosaryMuted)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 18)

            Button(action: closeApp) {
                Text("Close")
                    .font(.system(size: 15, weight: .regular))
                    .kerning(0.5)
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
            .padding(.horizontal, 24)
            .padding(.bottom, 56)
        }
        .scrollIndicators(.hidden)
    }

    private func closeApp() {
        exit(0)
    }
}

// MARK: - Inline Markdown Text

private struct InlineMarkdownText: View {
    let string: String
    let baseFont: Font
    let boldFont: Font
    let color: Color
    let lineSpacing: CGFloat

    init(_ string: String, baseFont: Font, boldFont: Font, color: Color, lineSpacing: CGFloat) {
        self.string = string
        self.baseFont = baseFont
        self.boldFont = boldFont
        self.color = color
        self.lineSpacing = lineSpacing
    }

    var body: some View {
        parsedText
            .foregroundColor(color)
            .lineSpacing(lineSpacing)
    }

    private var parsedText: Text {
        let segments = InlineMarkdownParser.parse(string)
        guard let first = segments.first else { return Text("") }

        return segments.dropFirst().reduce(text(for: first)) { partial, segment in
            partial + text(for: segment)
        }
    }

    private func text(for segment: InlineMarkdownParser.Segment) -> Text {
        var value = Text(segment.text)
            .font(segment.isBold ? boldFont : baseFont)

        if segment.isItalic {
            value = value.italic()
        }

        return value
    }
}

private enum InlineMarkdownParser {
    struct Segment {
        let text: String
        let isBold: Bool
        let isItalic: Bool
    }

    static func parse(_ string: String) -> [Segment] {
        var segments: [Segment] = []
        var index = string.startIndex

        while index < string.endIndex {
            if string[index...].hasPrefix("***"),
               let end = string[index...].dropFirst(3).range(of: "***")?.lowerBound {
                let contentStart = string.index(index, offsetBy: 3)
                segments.append(Segment(text: String(string[contentStart..<end]), isBold: true, isItalic: true))
                index = string.index(end, offsetBy: 3)
            } else if string[index...].hasPrefix("**"),
                      let end = string[index...].dropFirst(2).range(of: "**")?.lowerBound {
                let contentStart = string.index(index, offsetBy: 2)
                segments.append(Segment(text: String(string[contentStart..<end]), isBold: true, isItalic: false))
                index = string.index(end, offsetBy: 2)
            } else if string[index] == "*",
                      let end = string[string.index(after: index)...].firstIndex(of: "*") {
                let contentStart = string.index(after: index)
                segments.append(Segment(text: String(string[contentStart..<end]), isBold: false, isItalic: true))
                index = string.index(after: end)
            } else {
                let nextMarkers = ["***", "**", "*"].compactMap { marker in
                    string[index...].range(of: marker)?.lowerBound
                }
                let end = nextMarkers.min() ?? string.endIndex
                segments.append(Segment(text: String(string[index..<end]), isBold: false, isItalic: false))
                index = end
            }
        }

        return segments
    }
}
