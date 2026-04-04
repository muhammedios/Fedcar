import WidgetKit
import SwiftUI

// MARK: - Entry

struct FedcarEntry: TimelineEntry {
    let date: Date
    let favCount: Int
    let firstTitle: String
}

// MARK: - Provider

struct FedcarWidgetProvider: TimelineProvider {
    private var defaults: UserDefaults {
        UserDefaults(suiteName: "group.tr.fedcar.app") ?? .standard
    }

    func placeholder(in context: Context) -> FedcarEntry {
        FedcarEntry(date: .now, favCount: 3, firstTitle: "BMW 3.20i 2021")
    }

    func getSnapshot(in context: Context, completion: @escaping (FedcarEntry) -> Void) {
        completion(entry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FedcarEntry>) -> Void) {
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now)!
        completion(Timeline(entries: [entry()], policy: .after(nextUpdate)))
    }

    private func entry() -> FedcarEntry {
        FedcarEntry(
            date: .now,
            favCount: defaults.integer(forKey: "favCount"),
            firstTitle: defaults.string(forKey: "favFirstTitle") ?? ""
        )
    }
}

// MARK: - View

struct FedcarWidgetEntryView: View {
    var entry: FedcarEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        default:
            mediumView
        }
    }

    private var smallView: some View {
        VStack(spacing: 8) {
            Image(systemName: "heart.fill")
                .font(.title)
                .foregroundStyle(.red)
            Text("\(entry.favCount)")
                .font(.largeTitle.bold())
            Text("Favori İlan")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.red)
                Text("\(entry.favCount)")
                    .font(.title.bold())
                Text("Favori")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 80)

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                Text("Son Eklenen")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                if entry.firstTitle.isEmpty {
                    Text("Henüz eklenmedi")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text(entry.firstTitle)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 4)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget

struct FedcarWidget: Widget {
    let kind = "FedcarWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FedcarWidgetProvider()) { entry in
            FedcarWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Fedcar Favoriler")
        .description("Favori ilanlarınızı ana ekranda görün.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
