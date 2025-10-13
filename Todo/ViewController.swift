//
//  ViewController.swift
//  Todo
//
//  Created by Archana Kumari on 07/10/25.
//

import UIKit

class ViewController: UIViewController {
    
    var todoList: [TodoItem] = []
    
    let todoListTableView = UITableView()
    let addTodoBottomSheet = BottomSheetVC()
    private var tableViewHeightConstraint: NSLayoutConstraint!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        self.title = "My Todos"
        
        fetchTodoList()
        configureAddTodoBottomSheet()
        configureRightButton()
        configureTableView()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTableviewheightConstraint()
    }

    func fetchTodoList() {
        todoList = try! TodoItemDataManager.shared.fetchTodoList()
    }
    
    @objc func addTodoButtonTapped() {
        addTodoBottomSheet.isEditEnable = false
        addTodoBottomSheet.todoItem = nil
        openBottomSheet()
    }
    
    func openBottomSheet(forTodoItem item: TodoItem? = nil, isEditing: Bool = false) {
        if isEditing {
            addTodoBottomSheet.todoItem = item
            addTodoBottomSheet.isEditEnable = true
        }
        let navVC = UINavigationController(rootViewController: addTodoBottomSheet)
        navVC.modalPresentationStyle = .pageSheet
        
        if let sheet = navVC.sheetPresentationController {
            sheet.detents = [.custom ( resolver:  { context in 0.4 * context.maximumDetentValue } ) ]
            sheet.preferredCornerRadius = 24
            sheet.prefersGrabberVisible = true
        }
        present(navVC, animated: true, completion: nil)
    }
    
    func updateTableviewheightConstraint() {
        todoListTableView.layoutIfNeeded()
        let tableHeight = todoListTableView.contentSize.height
        tableViewHeightConstraint.constant = tableHeight
    }
}

// VIEWS CONFIGURATION
private extension ViewController {
    
    func configureAddTodoBottomSheet() {
        addTodoBottomSheet.delegate = self
    }
    
    func configureRightButton() {
        let addTodoButton = UIButton()
        addTodoButton.setTitle("Add Todo", for: .normal)
        addTodoButton.setTitleColor(.systemPurple, for: .normal)
        addTodoButton.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
        addTodoButton.addTarget(self, action: #selector(addTodoButtonTapped), for: .touchUpInside)
        let customBarButton = UIBarButtonItem(customView: addTodoButton)
        
        navigationItem.rightBarButtonItem = customBarButton
    }
    
    func configureTableView() {
        todoListTableView.register(TodoItemTVC.self, forCellReuseIdentifier: TodoItemTVC.reuseId)
        todoListTableView.dataSource = self
        todoListTableView.delegate = self
        
        todoListTableView.translatesAutoresizingMaskIntoConstraints = false
        
        todoListTableView.layer.cornerRadius = 10
        todoListTableView.layer.borderColor = UIColor.systemGray5.cgColor
        todoListTableView.layer.borderWidth = 1
        
        todoListTableView.isScrollEnabled = false
        
        view.addSubview(todoListTableView)
        
        tableViewHeightConstraint = todoListTableView.heightAnchor.constraint(equalToConstant: 100)
        
        NSLayoutConstraint.activate([
            todoListTableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            todoListTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            todoListTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            todoListTableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            tableViewHeightConstraint
        ])
    }
}

// TableView Delegate and DataSource
extension ViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todoList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TodoItemTVC.reuseId) as? TodoItemTVC else {
            return UITableViewCell()
        }
        cell.setData(with: todoList[indexPath.row].title, dueDate: todoList[indexPath.row].dueDate)
        return cell
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let todoItem = todoList[indexPath.item]
        
        let deleteAction = makeDeleteAction(for: todoItem, at: indexPath, tableView: tableView)
        let editAction = editAction(for: todoItem, at: indexPath, tableView: tableView)
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction, editAction])
        configuration.performsFirstActionWithFullSwipe = true
        return configuration
    }
}

// Actions
private extension ViewController {
    
    func editAction(for todoItem: TodoItem, at indexPath: IndexPath, tableView: UITableView) -> UIContextualAction {
        let action = UIContextualAction(style: .destructive, title: "Edit") { [weak self] (_, _, completionHandler) in
            guard let self = self else { return }
            openBottomSheet(forTodoItem: todoItem, isEditing: true)
            completionHandler(true)
        }
        action.backgroundColor = .systemPurple
        return action
    }

    func makeDeleteAction(for todoItem: TodoItem, at indexPath: IndexPath, tableView: UITableView) -> UIContextualAction {
        let action = UIContextualAction(style: .destructive, title: "Delete") { [weak self] (_, _, completionHandler) in
            guard let self = self else { return }
            try? TodoItemDataManager.shared.deleteTodoItem(todoItem)
            fetchTodoList()
            tableView.deleteRows(at: [indexPath], with: .automatic)
            completionHandler(true)
        }
        action.backgroundColor = .systemRed
        return action
    }
}

extension ViewController: BottomSheetVCDelegate {

    func addButtonTapped(withText text: String?, dueDate: String?) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        guard let title = text, let dueDate = dueDate, let date = dateFormatter.date(from: dueDate) else { return }
        let todoItem = TodoItem(title: title, dueDate: date)
        try! TodoItemDataManager.shared.addTodo(withTodoitem: todoItem)
        
        fetchTodoList()
        todoListTableView.reloadData()
    }
    
    func editButtonTapped(withNewDate date: String?, forTodo item: TodoItem) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        guard let dueDate = date, let newDueDate = dateFormatter.date(from: dueDate) else { return }
        try! TodoItemDataManager.shared.updateTodoItem(withNewDate: newDueDate, item: item)
        
        fetchTodoList()
        todoListTableView.reloadData()
    }
}

