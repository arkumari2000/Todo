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
}

extension ViewController: BottomSheetVCDelegate {

    func addButtonTapped(withText text: String?, dueDate: String?) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        guard let title = text, let dueDate = dueDate, let date = dateFormatter.date(from: dueDate) else { return }
        let todoItem = TodoItem(title: title, dueDate: date)
        TodoItemDataManager.shared.addTodo(withTodoitem: todoItem)
        
        fetchTodoList()
        todoListTableView.reloadData()
    }
}

