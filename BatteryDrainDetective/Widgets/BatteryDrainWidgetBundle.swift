//
//  BatteryDrainWidgetBundle.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import WidgetKit
import SwiftUI

#if WIDGET_EXTENSION
@main
struct BatteryDrainWidgetBundle: WidgetBundle {
    var body: some Widget {
        BatteryDrainWidget()
    }
}
#endif
