//
//  WikiFlickApp.swift
//  WikiFlick
//
//  Created by Scott Si on 4/9/25.
//

import SwiftUI

@main
struct WikiFlickApp: App {
    @StateObject private var articleViewModel = ArticleViewModel()
    @StateObject private var cityViewModel = CityViewModel()

    var body: some Scene {
        WindowGroup {
            TabView {
                CityCollectionView(viewModel: cityViewModel)
                    .tabItem {
                        Label("Cities", systemImage: "building.2.fill")
                    }

                DiscoveryView(viewModel: articleViewModel)
                    .tabItem {
                        Label("Discover", systemImage: "safari")
                    }

                LibraryView(viewModel: articleViewModel)
                    .tabItem {
                        Label("Library", systemImage: "book.fill")
                    }
            }
        }
    }
}
