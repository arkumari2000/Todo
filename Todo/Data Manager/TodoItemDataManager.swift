//
//  TodoItemDataManager.swift
//  Todo
//
//  Created by Archana Kumari on 07/10/25.
//

import Foundation
import SwiftData

@MainActor
class TodoItemDataManager {
    static let shared = try! TodoItemDataManager()
    
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }
    
    init() throws {
        self.container = try ModelContainer(for: TodoItem.self)
    }
    
    func fetchTodoList() throws -> [TodoItem] {
        let descriptor = FetchDescriptor<TodoItem>()
        return try context.fetch(descriptor)
    }
    
    func addTodo(withTodoitem todoItem: TodoItem) throws {
        context.insert(todoItem)
        try context.save()
    }
    
    func deleteTodoItem(_ item: TodoItem) throws {
        context.delete(item)
        try context.save()
    }
    
    func updateTodoItem(withNewDate dueDate: Date, item: TodoItem) throws {
        item.dueDate = dueDate
        try context.save()
    }
}
