//
//  BottomSheetVC.swift
//  Todo
//
//  Created by Archana Kumari on 07/10/25.
//

import UIKit

protocol BottomSheetVCDelegate: AnyObject {
    func addButtonTapped(withText text: String?, dueDate: String?)
    func editButtonTapped(withNewDate date: String?, forTodo item: TodoItem)
}

class BottomSheetVC: UIViewController {
    
    var todoItem: TodoItem?
    var isEditEnable: Bool = false
    
    let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
    
    let sidePadding:CGFloat = 20
    
    let taskField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Name"
        textField.translatesAutoresizingMaskIntoConstraints = false
        
        textField.layer.cornerRadius = 10
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.systemGray4.cgColor
        
        textField.textColor = .label
        textField.tintColor = .label
        textField.textAlignment = .center
        textField.font = UIFont.preferredFont(forTextStyle: .title2)
        textField.adjustsFontSizeToFitWidth = true
        textField.minimumFontSize = 12
        
        textField.backgroundColor = .tertiarySystemBackground
        textField.autocorrectionType = .no
        textField.returnKeyType = .go
        return textField
    }()
    
    let dateTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Select Due Date"
        textField.borderStyle = .roundedRect
        return textField
    }()
    
    let datePicker = UIDatePicker()
    
    let cancelButton: UIButton = {
        let button = UIButton()
        button.backgroundColor = .systemOrange
        button.setTitle("Cancel", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.cornerRadius = 10
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
        return button
    }()
    
    let addButton: UIButton = {
        let button = UIButton()
        button.backgroundColor = .systemPurple
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.cornerRadius = 10
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .headline)
        return button
    }()
    
    var delegate: BottomSheetVCDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        configureTaskField()
        configureDateField()
        configureAddButton()
        configureCancelButton()
        configureData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.title = isEditEnable ? "Edit Todo Item" : "Add Todo Item"
        
        configureData()
    }
    
    @objc func datePickerValueChanged() {
        dateTextField.text = dateFormatter.string(from: datePicker.date)
    }
    
    @objc func doneButtonTapped() {
        dateTextField.resignFirstResponder()
    }
    
    @objc func addButtonTapped() {
        if isEditEnable, let todoItem = todoItem {
            delegate?.editButtonTapped(withNewDate: dateTextField.text, forTodo: todoItem)
            isEditEnable = false
        } else {
            delegate?.addButtonTapped(withText: taskField.text, dueDate: dateTextField.text)
        }
        resetValues()
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func cancelButtonTapped(){
        resetValues()
        self.dismiss(animated: true, completion: nil)
    }
    
    func resetValues() {
        taskField.text = isEditEnable ? todoItem?.title : ""
        dateTextField.text = isEditEnable ? dateFormatter.string(from: todoItem?.dueDate ?? .now) : ""
        dateTextField.resignFirstResponder()
    }
    
    func configureData() {
        if isEditEnable {
            taskField.textColor = .secondaryLabel
            taskField.isUserInteractionEnabled = false
            taskField.text = todoItem?.title
            
            dateTextField.text = dateFormatter.string(from: todoItem?.dueDate ?? .now)
            datePicker.date = todoItem?.dueDate ?? .now
        } else {
            taskField.textColor = .label
            taskField.isUserInteractionEnabled = true
            taskField.text = ""
            
            dateTextField.text = ""
            datePicker.date = .now
        }
        
        let title = isEditEnable ? "Edit Todo" : "Add Todo"
        addButton.setTitle(title, for: .normal)
    }
    
    func configureTaskField(){
        view.addSubview(taskField)

        NSLayoutConstraint.activate([
            taskField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            taskField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: sidePadding),
            taskField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -sidePadding),
            taskField.heightAnchor.constraint(equalToConstant: 55)
        ])
    }
    
    func configureDateField() {
        view.addSubview(dateTextField)
        
        dateTextField.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            dateTextField.topAnchor.constraint(equalTo: taskField.bottomAnchor, constant: 10),
            dateTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dateTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: sidePadding),
            dateTextField.widthAnchor.constraint(equalToConstant: 200),
            dateTextField.heightAnchor.constraint(equalToConstant: 55)
        ])
        
        configureDatePicker()
    }
    
    func configureDatePicker() {
        datePicker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        }
        datePicker.addTarget(self, action: #selector(datePickerValueChanged), for: .valueChanged)
        
        // Container with padding
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 260))
        containerView.addSubview(datePicker)
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            datePicker.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            datePicker.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            datePicker.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            datePicker.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10)
        ])
        
        dateTextField.inputView = containerView
        
        // Setup toolbar as before with Done button
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonTapped))
        toolbar.setItems([doneButton], animated: false)
        dateTextField.inputAccessoryView = toolbar
    }
    
    
    func configureAddButton(){
        view.addSubview(addButton)
        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        
        
        NSLayoutConstraint.activate([
            addButton.topAnchor.constraint(equalTo: dateTextField.bottomAnchor, constant: 15),
            addButton.trailingAnchor.constraint(equalTo: dateTextField.trailingAnchor),
            addButton.widthAnchor.constraint(equalToConstant: 175),
            addButton.heightAnchor.constraint(equalToConstant: 55)
        ])
    }
    
    func configureCancelButton(){
        view.addSubview(cancelButton)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            cancelButton.topAnchor.constraint(equalTo: dateTextField.bottomAnchor, constant: 15),
            cancelButton.leadingAnchor.constraint(equalTo: dateTextField.leadingAnchor),
            cancelButton.widthAnchor.constraint(equalToConstant: 175),
            cancelButton.heightAnchor.constraint(equalToConstant: 55)
        ])
    }
}
