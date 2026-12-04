//
//  MainTabView.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Головна", systemImage: "house")
                }
            
            CategoriesView()
                .tabItem {
                    Label("Категорії", systemImage: "square.grid.2x2")
                }
            
            FavoritesView()
                .tabItem {
                    Label("Обране", systemImage: "heart")
                }
        }
    }
}
