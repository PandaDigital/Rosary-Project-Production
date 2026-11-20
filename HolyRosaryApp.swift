// HolyRosaryApp.swift
// The Holy Rosary — iOS App + Widget
// Entry point

import SwiftUI

@main
struct HolyRosaryApp: App {
    @AppStorage(TermsAcknowledgementStore.acknowledgedKey) private var termsAcknowledged = false
    @AppStorage(TermsAcknowledgementStore.acknowledgedAtKey) private var termsAcknowledgedAt = ""

    var body: some Scene {
        WindowGroup {
            if termsAcknowledged,
               let acceptedAt = TermsAcknowledgementStore.date(from: termsAcknowledgedAt) {
                ContentView(termsAcceptedAt: acceptedAt)
            } else {
                TermsAndConditionsView(mode: .accept {
                    termsAcknowledgedAt = TermsAcknowledgementStore.timestampString(for: Date())
                    termsAcknowledged = true
                })
            }
        }
    }
}

private enum TermsAcknowledgementStore {
    static let acknowledgedKey = "termsAndConditionsAcknowledged"
    static let acknowledgedAtKey = "termsAndConditionsAcknowledgedAt"

    static func timestampString(for date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }

    static func date(from timestamp: String) -> Date? {
        ISO8601DateFormatter().date(from: timestamp)
    }
}

struct TermsAndConditionsView: View {
    enum Mode {
        case accept(() -> Void)
        case review(acceptedAt: Date)
    }

    let mode: Mode

    @Environment(\.dismiss) private var dismiss
    @State private var hasCheckedAcknowledgement = false

    private let accentColor = Color(red: 0.533, green: 0.667, blue: 0.800)
    private let backgroundColor = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let panelColor = Color(red: 0.165, green: 0.165, blue: 0.165)
    private let textColor = Color(red: 0.925, green: 0.925, blue: 0.925)
    private let secondaryTextColor = Color(red: 0.776, green: 0.776, blue: 0.776)
    private let mutedTextColor = Color(red: 0.420, green: 0.420, blue: 0.420)

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Terms and Conditions")
                        .font(.custom("Georgia", size: 40))
                        .foregroundColor(accentColor)
                        .lineSpacing(2)
                        .padding(.top, 36)
                        .padding(.bottom, 10)

                    Text("Please review and acknowledge these terms before using Rosary Meditations.")
                        .font(.system(size: 16, weight: .light))
                        .foregroundColor(secondaryTextColor)
                        .lineSpacing(5)
                        .padding(.bottom, 24)

                    termsPanel
                        .padding(.bottom, 22)

                    switch mode {
                    case .accept(let onAccept):
                        acknowledgementToggle
                            .padding(.bottom, 20)

                        actionButton("Accept and Continue", isEnabled: hasCheckedAcknowledgement, action: onAccept)
                            .accessibilityHint("Requires checking the acknowledgement box first.")
                    case .review(let acceptedAt):
                        acceptancePanel(acceptedAt: acceptedAt)
                            .padding(.bottom, 20)

                        actionButton("Close") {
                            dismiss()
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }

    private func acceptancePanel(acceptedAt: Date) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            sectionHeading("Terms Accepted")

            Text(acceptedAt.formatted(date: .long, time: .shortened))
                .font(.system(size: 15, weight: .light))
                .foregroundColor(textColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(panelColor)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(accentColor.opacity(0.35), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func actionButton(
        _ title: LocalizedStringKey,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(isEnabled ? accentColor : mutedTextColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isEnabled ? accentColor : mutedTextColor.opacity(0.55), lineWidth: 1.2)
                )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isEnabled)
        .padding(.bottom, 36)
    }

    private var termsPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            termsSection(
                title: "Devotional Use",
                body: "Rosary Meditations is intended to support personal prayer, reflection, and devotional meditation."
            )

            termsSection(
                title: "Not Recognized by the Catholic Church.",
                body: "While this app is inspired by Catholic teachings and traditions, it has not received official approval (imprimatur, nihil obstat, or other ecclesiastical endorsement) from the Catholic Church."
            )
            
            termsSection(
                title: "No Professional Advice",
                body: "The app does not provide medical, mental health, legal, financial, or other professional advice."
            )
            
            termsSection(
                title: "Personal Responsibility",
                body: "You are responsible for how you use the app and for any notification settings you choose to enable."
            )

            termsSection(
                title: "Local Acknowledgement",
                body: "When you accept these terms, the app stores your acknowledgement and the acceptance timestamp locally on this device."
            )
        }
        .padding(18)
        .background(panelColor)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(accentColor.opacity(0.35), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func termsSection(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            sectionHeading(title)

            Text(body)
                .font(.system(size: 14, weight: .light))
                .foregroundColor(secondaryTextColor)
                .lineSpacing(4)
        }
    }

    private func sectionHeading(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .bold))
            .kerning(1.4)
            .textCase(.uppercase)
            .foregroundColor(accentColor)
    }

    private var acknowledgementToggle: some View {
        Button(action: {
            hasCheckedAcknowledgement.toggle()
        }) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: hasCheckedAcknowledgement ? "checkmark.square.fill" : "square")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(accentColor)
                    .frame(width: 24, height: 24)

                Text("I have read and agree to the Terms and Conditions.")
                    .font(.system(size: 15, weight: .light))
                    .foregroundColor(textColor)
                    .lineSpacing(4)

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("I have read and agree to the Terms and Conditions")
        .accessibilityValue(hasCheckedAcknowledgement ? "Checked" : "Unchecked")
    }
}
