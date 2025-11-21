//
//  IRTodos_TCAApp.swift
//  IRTodos-TCA
//
//  Created by Phil on 2025/11/19.
//

import SwiftUI
import ComposableArchitecture

@main
struct IRTodos_TCAApp: App {
    private let store = Store(
        initialState: AppState(),
        reducer: { appReducer }
    )

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
