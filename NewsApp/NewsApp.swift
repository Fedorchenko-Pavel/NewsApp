//
//  NewsApp.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI
import CoreData

@main
struct NewsApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
