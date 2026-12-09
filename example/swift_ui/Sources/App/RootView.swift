//
//  RootView.swift
//  Sample-SwiftUI
//
//  Navigation host (iOS 15 compatible). Every screen renders its own ScreenScaffold
//  header, so the navigation bar stays hidden. Screen order/titles match the
//  11-screen inventory.
//

import SwiftUI

struct RootView: View {
    var body: some View {
        NavigationView {
            HomeScreen()
        }
        .navigationViewStyle(.stack)
    }
}
