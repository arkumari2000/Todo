//
//  TodoItem.swift
//  Todo
//
//  Created by Archana Kumari on 07/10/25.
//

import Foundation
import SwiftData

@Model
class TodoItem {
    var title: String
    var dueDate: Date
    var desc: String
    
    init(title: String, dueDate: Date = .distantFuture, desc: String = "") {
        self.title = title
        self.dueDate = dueDate
        self.desc = desc
    }
}
