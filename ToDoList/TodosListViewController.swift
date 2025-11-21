import UIKit

class TodosListViewController: UIViewController {
    
    private var todos: [ToDoItems] = []
    
    private lazy var label: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = LocalizedStrings.topLabelTitle.rawValue
        label.textColor = .black
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: LocalizedStrings.todoCellIdentifier.rawValue)
        tableView.allowsSelection = true
        return tableView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
        loadTodos()
    }
    
    private func configure() {
        renderingTableView()
        renderingTopLabel()
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(didTapPlusButton))
    }
    
    @objc func didTapPlusButton() {
        openAlert()
    }
    
    private func openAlert() {
        let alert = UIAlertController(title: LocalizedStrings.createTodoTitle.rawValue, message: "", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = LocalizedStrings.enterTodoPlaceholder.rawValue
        }
        let saveAction = UIAlertAction(title: LocalizedStrings.saveButton.rawValue, style: .default) { _ in
            if let textName = alert.textFields?.first?.text, !textName.isEmpty {
                self.addToDo(name: textName)
            }
        }
        let cancelAction = UIAlertAction(title: LocalizedStrings.cancelButton.rawValue, style: .cancel, handler: nil)
        alert.addAction(saveAction)
        alert.addAction(cancelAction)
        present(alert, animated: true, completion: nil)
    }
    
    private func addToDo(name: String) {
        todos.append(ToDoItems(name: name))
        saveTodos()
        let indexPath = IndexPath(row: todos.count - 1, section: 0)
        tableView.insertRows(at: [indexPath], with: .automatic)
    }
    
    private func renderingTableView() {
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
        ])
    }
    
    private func renderingTopLabel() {
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: view.topAnchor, constant: 65),
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
}
    
extension TodosListViewController: UITableViewDelegate, UITableViewDataSource  {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        todos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LocalizedStrings.todoCellIdentifier.rawValue, for: indexPath)
        let toDoItem = todos[indexPath.row]
        cell.textLabel?.text = toDoItem.name
        cell.accessoryType = toDoItem.isCompleted ? .checkmark : .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        todos[indexPath.row].isCompleted.toggle()
        saveTodos()
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            todos.remove(at: indexPath.row)
            saveTodos()
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
    
    private func saveTodos() {
        if let encodedData = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(encodedData, forKey: "todos")
        }
    }
    
    private func loadTodos() {
        if let savedData = UserDefaults.standard.data(forKey: "todos"),
           let decodedTodos = try? JSONDecoder().decode([ToDoItems].self, from: savedData) {
            todos = decodedTodos
        }
    }
}

