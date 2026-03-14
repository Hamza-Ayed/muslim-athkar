//
//  PrayerWidgetBundle.swift
//  PrayerWidget
//
//  Created by Hamza Aleghwairyeen on 14/03/2026.
//

import WidgetKit
import SwiftUI

@main
struct PrayerWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerWidget()
        PrayerWidgetControl()
        PrayerWidgetLiveActivity()
    }
}
