//
//  ContentView.swift
//  IRTodos-TCA
//
//  Created by Phil on 2025/11/19.
//

import SwiftUI
import ComposableArchitecture
import Combine

struct Todo: Equatable, Identifiable {
    let id: UUID
    var isCompleted: Bool = false
    var description: String = ""
}

enum TodoAction: Equatable {
    case checkboxTapped
    case textFieldChanged(String)
}

let todoReducer = Reduce<Todo, TodoAction> { state, action in
    switch action {
    case .checkboxTapped:
        state.isCompleted.toggle()
        return .none
    case .textFieldChanged(let text):
        state.description = text
        return .none
    }
}

struct AppState: Equatable {
    var todos: IdentifiedArrayOf<Todo> = []
}

enum AppAction: Equatable {
    case addButtonTapped
    case todo(id: Todo.ID, action: TodoAction)
    case todoDelayCompleted
}

struct AppEnvironment {
    var mainQueue: AnySchedulerOf<DispatchQueue>
    var uuid: () -> UUID
}

var appEnvironment = AppEnvironment(
    mainQueue: DispatchQueue.main.eraseToAnyScheduler(),
    uuid: UUID.init
)

let appReducer = Reduce<AppState, AppAction> { state, action in
    switch action {
    case .addButtonTapped:
        state.todos.insert(Todo(id: appEnvironment.uuid()), at: 0)
        return .none

    case let .todo(id, todoAction):
        // 取出並以子 reducer 處理
        guard var todo = state.todos[id: id] else {
            return .none
        }
        let effect = todoReducer.reduce(into: &todo, action: todoAction)
        state.todos[id: id] = todo

        switch todoAction {
        case .checkboxTapped:
            struct CancelDelayId: Hashable {}
            // 延遲後再排序
            return .merge(
                // 把子 effect（若有）映射回父 action
                effect.map { AppAction.todo(id: id, action: $0) },

                // 送出延遲排序動作（debounce 可在連續點擊時取消先前的）
                .send(.todoDelayCompleted)
                .debounce(
                    id: CancelDelayId(),
                    for: .seconds(1),
                    scheduler: appEnvironment.mainQueue
                )
            )
//            return .merge(
//                // 把子 effect（若有）映射回父 action
//                effect.map { AppAction.todo(id: id, action: $0) },
//
//                // 送出延遲排序動作
//                .run { send in
//                    try await Task.sleep(nanoseconds: 1_000_000_000) // 1s
//                    await send(.todoDelayCompleted)
//                }
//                .cancellable(id: CancelDelayId(), cancelInFlight: true)
//            )

        case .textFieldChanged:
            // 只回傳子 effect
            return effect.map { AppAction.todo(id: id, action: $0) }
        }

    case .todoDelayCompleted:
        // 延遲後的排序：未完成在上，完成在下，其他順序保持穩定
        state.todos = .init(
            uniqueElements:
                state.todos
                    .enumerated()
                    .sorted { lhs, rhs in
                        if lhs.element.isCompleted != rhs.element.isCompleted {
                            return !lhs.element.isCompleted && rhs.element.isCompleted
                        }
                        return lhs.offset < rhs.offset
                    }
                    .map(\.element)
        )
        return .none
    }
}

struct ContentView: View {
    let store: Store<AppState, AppAction>

    var body: some View {
        WithViewStore(self.store, observe: { $0 }) { viewStore in
            NavigationView {
                List {
                    ForEachStore(
                        store.scope(
                            state: \.todos,
                            action: AppAction.todo
                        )
                    ) { todoStore in
                        TodoView(todoStore: todoStore)
                    }
                }
                .navigationTitle("Todos")
                .navigationBarItems(trailing: Button("Add", action: {
                    viewStore.send(.addButtonTapped)
                }))
            }
        }
    }
}

struct TodoView: View {
    let todoStore: Store<Todo, TodoAction>
    var body: some View {
        WithViewStore(todoStore, observe: { $0 }) { todoViewStore in
            HStack {
                Button {
                    todoViewStore.send(.checkboxTapped)
                } label: {
                    Image(systemName: todoViewStore.isCompleted ? "checkmark.square" : "square")
                }

                TextField(
                    "untitled",
                    text: todoViewStore.binding(
                        get: { $0.description },
                        send: { .textFieldChanged($0) }
                    )
                )
                .foregroundStyle(todoViewStore.isCompleted ? .gray : .black)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    ContentView(
        store: Store(initialState: AppState(todos: [Todo(id: UUID(), description: "aaa")])) {
            appReducer
        }
    )
}
