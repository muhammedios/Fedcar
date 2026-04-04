//
//  FedcarWidgetBundle.swift
//  FedcarWidget
//
//  Created by Muhammed Yılmaz on 3.04.2026.
//

import WidgetKit
import SwiftUI

@main
struct FedcarWidgetBundle: WidgetBundle {
    var body: some Widget {
        FedcarWidget()
        FedcarWidgetControl()
        FedcarWidgetLiveActivity()
    }
}
