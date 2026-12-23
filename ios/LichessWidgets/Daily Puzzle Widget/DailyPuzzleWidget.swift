import SwiftUI
import WidgetKit

private let displayName = "Daily Puzzle"
private let widgetDescription = "Today's shogi puzzle from lishogi.org."

struct DailyPuzzleWidget: Widget {
    let kind = "DailyPuzzleLargeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailyPuzzleProvider()) { entry in
            DailyPuzzleWidgetView(entry: entry)
                .containerBackground(.background, for: .widget)
        }
        .contentMarginsDisabled()
        .configurationDisplayName(displayName)
        .description(widgetDescription)
        .supportedFamilies([.systemLarge])
    }
}
