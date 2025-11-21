//
//  ToDoItem.swift
//  ToDoList
//
//  Created by Даниил Алексеев on 23.10.2025.
//

import UIKit

struct ToDoItems: Codable {
    var name: String
    var isCompleted: Bool = false
    var id: UUID = UUID()
}
