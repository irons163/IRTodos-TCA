//
//  IRTodos_TCATests.swift
//  IRTodos-TCATests
//
//  Created by Phil on 2025/11/19.
//

import Foundation
import Testing
import ComposableArchitecture
@testable import IRTodos_TCA

@Suite(.serialized)
struct IRTodos_TCATests {

    let scheduler = DispatchQueue.test

    @MainActor
    @Test func example() async throws {
        appEnvironment = AppEnvironment(
            mainQueue: scheduler.eraseToAnyScheduler(),
            uuid: {
                fatalError("Should not call this")
            }
        )

        let store = TestStore(
            initialState: AppState(
                todos: [
                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!)
                ]
            )
        ) {
            appReducer
        }

        await store.send(
            .todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!, action: .checkboxTapped)) { state in
                state.todos[0].isCompleted = true
            }
//        try await Task.sleep(for: .seconds(1))
        await scheduler.advance(by: .seconds(1))
        await store.receive(.todoDelayCompleted)
    }

    @MainActor
    @Test func testAddTodo() async throws {
        appEnvironment = AppEnvironment(
            mainQueue: scheduler.eraseToAnyScheduler(),
            uuid: {
                UUID(uuidString: "9E4046DB-2560-41C1-A70C-4B4EE9412433")!
            }
        )

        let store = TestStore(
            initialState: AppState()
        ) {
            appReducer
        }

        await store.send(.addButtonTapped) { state in
            state.todos = [
                Todo(id: UUID(uuidString: "9E4046DB-2560-41C1-A70C-4B4EE9412433")!)
            ]
        }
    }

    @MainActor
    @Test func testTodoSorting() async throws {
        appEnvironment = AppEnvironment(
            mainQueue: scheduler.eraseToAnyScheduler(),
            uuid: {
                fatalError("Should not call this")
            }
        )

        let store = TestStore(
            initialState: AppState(
                todos: [
                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!),
                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!)
                ]
            )
        ) {
            appReducer
        }

//        await store.send(
//            .todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!, action: .checkboxTapped)) { state in
//                state.todos[0].isCompleted = true
//                state.todos.swapAt(0, 1)
////                state.todos = [
////                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!),
////                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!)
////                ]
//            }

        await store.send(
            .todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!, action: .checkboxTapped)) { state in
                state.todos[0].isCompleted = true
            }
//        try await Task.sleep(for: .seconds(1))
        await scheduler.advance(by: .seconds(1))
        await store.receive(.todoDelayCompleted) { state in
            state.todos.swapAt(0, 1)
        }
    }

    @MainActor
    @Test func testTodoSorting2() async throws {
        appEnvironment = AppEnvironment(
            mainQueue: scheduler.eraseToAnyScheduler(),
            uuid: {
                fatalError("Should not call this")
            }
        )

        let store = TestStore(
            initialState: AppState(
                todos: [
                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!),
                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!)
                ]
            )
        ) {
            appReducer
        }

//        await store.send(
//            .todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!, action: .checkboxTapped)) { state in
//                state.todos[0].isCompleted = true
//                state.todos.swapAt(0, 1)
////                state.todos = [
////                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!),
////                    Todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!)
////                ]
//            }

        await store.send(
            .todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!, action: .checkboxTapped)) { state in
                state.todos[0].isCompleted = true
            }
//        try await Task.sleep(for: .seconds(0.5))
        await scheduler.advance(by: .seconds(0.5))
        await store.send(
            .todo(id: UUID(uuidString: "00000000-0000-0000-0000-000000000000")!, action: .checkboxTapped)) { state in
                state.todos[0].isCompleted = false
            }
//        try await Task.sleep(for: .seconds(1))
        await scheduler.advance(by: .seconds(1))
        await store.receive(.todoDelayCompleted)
//        await store.receive(.todoDelayCompleted)
    }
}
