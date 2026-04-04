//
//  FedcarWidgetLiveActivity.swift
//  FedcarWidget
//
//  Created by Muhammed Yılmaz on 3.04.2026.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct FedcarWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct FedcarWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FedcarWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension FedcarWidgetAttributes {
    fileprivate static var preview: FedcarWidgetAttributes {
        FedcarWidgetAttributes(name: "World")
    }
}

extension FedcarWidgetAttributes.ContentState {
    fileprivate static var smiley: FedcarWidgetAttributes.ContentState {
        FedcarWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: FedcarWidgetAttributes.ContentState {
         FedcarWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: FedcarWidgetAttributes.preview) {
   FedcarWidgetLiveActivity()
} contentStates: {
    FedcarWidgetAttributes.ContentState.smiley
    FedcarWidgetAttributes.ContentState.starEyes
}
