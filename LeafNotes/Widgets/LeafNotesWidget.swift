//
//  LeafNotesWidget.swift
//  LeafNotes Widgets
//
//  Widgets for iOS and macOS showing latest notes
//

import WidgetKit
import SwiftUI

// MARK: - Widget Provider

struct LeafNotesWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(date: Date(), notes: Note.sampleNotes)
    }

    func getSnapshot(in context: Context, completion: @escaping (NoteEntry) -> Void) {
        let notes = NotesService.loadNotesFromAppGroup()
        let entry = NoteEntry(date: Date(), notes: notes)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NoteEntry>) -> Void) {
        let notes = NotesService.loadNotesFromAppGroup()
        let entry = NoteEntry(date: Date(), notes: notes)

        // Update every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }
}

// MARK: - Timeline Entry

struct NoteEntry: TimelineEntry {
    let date: Date
    let notes: [Note]
}

// MARK: - Small Widget View

struct SmallWidgetView: View {
    let entry: NoteEntry

    var body: some View {
        ZStack {
            LeafTheme.cream

            if let latestNote = entry.notes.first {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 16))
                            .foregroundColor(LeafTheme.earthyGreen)

                        Spacer()

                        if latestNote.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 10))
                                .foregroundColor(LeafTheme.burntAmber)
                        }
                    }

                    Text(latestNote.title)
                        .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                        .foregroundColor(LeafTheme.deepOlive)
                        .lineLimit(2)

                    Spacer()

                    Text(latestNote.snippet)
                        .font(LeafTheme.roundedFont(size: 12))
                        .foregroundColor(LeafTheme.earthyGreen)
                        .lineLimit(3)

                    Spacer()

                    Text(latestNote.timestamp.formatted(date: .abbreviated, time: .omitted))
                        .font(LeafTheme.roundedFont(size: 10))
                        .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
                }
                .padding()
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 30))
                        .foregroundColor(LeafTheme.earthyGreen)

                    Text("No Notes")
                        .font(LeafTheme.roundedFont(size: 14, weight: .semibold))
                        .foregroundColor(LeafTheme.deepOlive)
                }
            }
        }
    }
}

// MARK: - Medium Widget View

struct MediumWidgetView: View {
    let entry: NoteEntry

    var body: some View {
        ZStack {
            LeafTheme.cream

            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 20))
                        .foregroundColor(LeafTheme.earthyGreen)

                    Text("LeafNotes")
                        .font(LeafTheme.roundedFont(size: 18, weight: .bold))
                        .foregroundColor(LeafTheme.deepOlive)

                    Spacer()

                    Text("\(entry.notes.count)")
                        .font(LeafTheme.roundedFont(size: 14, weight: .semibold))
                        .foregroundColor(LeafTheme.earthyGreen)
                }

                Divider()
                    .background(LeafTheme.earthyGreen.opacity(0.3))

                // Notes List
                if entry.notes.isEmpty {
                    Spacer()
                    Text("No notes yet")
                        .font(LeafTheme.roundedFont(size: 14))
                        .foregroundColor(LeafTheme.earthyGreen)
                        .frame(maxWidth: .infinity, alignment: .center)
                    Spacer()
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(entry.notes.prefix(5)) { note in
                            HStack {
                                Circle()
                                    .fill(LeafTheme.goldenSand)
                                    .frame(width: 6, height: 6)

                                Text(note.title)
                                    .font(LeafTheme.roundedFont(size: 14))
                                    .foregroundColor(LeafTheme.deepOlive)
                                    .lineLimit(1)

                                Spacer()

                                if note.isPinned {
                                    Image(systemName: "pin.fill")
                                        .font(.system(size: 8))
                                        .foregroundColor(LeafTheme.burntAmber)
                                }
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Large Widget View

struct LargeWidgetView: View {
    let entry: NoteEntry

    var body: some View {
        ZStack {
            LeafTheme.cream

            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 24))
                        .foregroundColor(LeafTheme.earthyGreen)

                    Text("LeafNotes")
                        .font(LeafTheme.roundedFont(size: 20, weight: .bold))
                        .foregroundColor(LeafTheme.deepOlive)

                    Spacer()

                    Text("\(entry.notes.count) notes")
                        .font(LeafTheme.roundedFont(size: 14, weight: .semibold))
                        .foregroundColor(LeafTheme.earthyGreen)
                }

                Divider()
                    .background(LeafTheme.earthyGreen.opacity(0.3))

                // Notes Grid
                if entry.notes.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "note.text")
                            .font(.system(size: 40))
                            .foregroundColor(LeafTheme.earthyGreen.opacity(0.5))

                        Text("No notes yet")
                            .font(LeafTheme.roundedFont(size: 16))
                            .foregroundColor(LeafTheme.earthyGreen)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(entry.notes.prefix(10)) { note in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(note.title)
                                            .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                                            .foregroundColor(LeafTheme.deepOlive)
                                            .lineLimit(1)

                                        if note.isPinned {
                                            Image(systemName: "pin.fill")
                                                .font(.system(size: 10))
                                                .foregroundColor(LeafTheme.burntAmber)
                                        }

                                        Spacer()
                                    }

                                    Text(note.snippet)
                                        .font(LeafTheme.roundedFont(size: 13))
                                        .foregroundColor(LeafTheme.earthyGreen)
                                        .lineLimit(2)

                                    Text(note.timestamp.formatted(date: .abbreviated, time: .shortened))
                                        .font(LeafTheme.roundedFont(size: 11))
                                        .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.8))
                                        .shadow(color: LeafTheme.earthyGreen.opacity(0.1), radius: 4)
                                )
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Widget Configuration

struct LeafNotesWidget: Widget {
    let kind: String = "LeafNotesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LeafNotesWidgetProvider()) { entry in
            LeafNotesWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("LeafNotes")
        .description("View your latest notes at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Entry View

struct LeafNotesWidgetEntryView: View {
    @Environment(\.widgetFamily) var widgetFamily
    let entry: NoteEntry

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        @unknown default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget Bundle

@main
struct LeafNotesWidgetBundle: WidgetBundle {
    var body: some Widget {
        LeafNotesWidget()
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    LeafNotesWidget()
} timeline: {
    NoteEntry(date: .now, notes: Note.sampleNotes)
}

#Preview(as: .systemMedium) {
    LeafNotesWidget()
} timeline: {
    NoteEntry(date: .now, notes: Note.sampleNotes)
}

#Preview(as: .systemLarge) {
    LeafNotesWidget()
} timeline: {
    NoteEntry(date: .now, notes: Note.sampleNotes)
}
