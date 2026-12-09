//
//  EventsScreen.swift  — Screen 10
//  Live feed of every SDK event across chat, calls, launcher, KB, notifications.
//

import SwiftUI
import Mobilisten

struct EventsScreen: View {
    @EnvironmentObject private var events: EventsStore

    var body: some View {
        ScreenScaffold(title: "Events", subtitle: "Real-time SDK event stream") {
            HStack {
                (Text("\(events.events.count)").font(.system(size: 13, weight: .semibold)) + Text(" events").font(.dt.subhead))
                    .foregroundColor(.dt.textSecondary)
                Spacer()
                Button(action: { events.clear() }) {
                    HStack(spacing: 5) {
                        Image(systemName: AppIcon.close).font(.system(size: 12))
                        Text("Clear").font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.dt.danger)
                    .opacity(events.events.isEmpty ? 0.4 : 1)
                }
                .disabled(events.events.isEmpty)
                .accessibilityLabel("Clear events")
            }
            .padding(.horizontal, 6)

            Card {
                if events.events.isEmpty {
                    Text("No events yet — interact with the SDK to see them appear here.")
                        .font(.dt.subhead).foregroundColor(.dt.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity).padding(24)
                } else {
                    ForEach(Array(events.events.enumerated()), id: \.element.id) { index, event in
                        if index > 0 { Hairline() }
                        NavigationLink(destination: EventDetailScreen(event: event)) {
                            EventRow(event: event)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .onAppear {
            // Report the current screen name to the SDK for visitor tracking.
            ZohoSalesIQ.Tracking.setPageTitle("Events Console")
            events.markSeen()
        }
    }
}
