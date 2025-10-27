//
//  BaseViewController.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 25.10.2025.
//
import Combine
import UIKit

class BaseViewController<VM: BaseViewModel>: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private var tableView: UITableView = .init(frame: .zero, style: .plain)
    let viewModel: VM
    private var sections: [BaseSection] = []
    private var registeredReuseIds = Set<String>()
    var cancellables = Set<AnyCancellable>()
    private lazy var loadingView = LoadingView()
    private var topConstraint: NSLayoutConstraint?
    private var bottomConstraint: NSLayoutConstraint?
    private var leadingConstraint: NSLayoutConstraint?
    private var trailingConstraint: NSLayoutConstraint?
    
    init(_ viewModel: VM) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .secondarySystemBackground
        setupTableView()
        setupStateBinding()
        registerDynamicBackgroundColor()
        setBackgroundColor()
    }
    
    func reloadTable() {
        tableView.reloadData()
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let selectedItem = sections[indexPath.section].rows[indexPath.row]
        if selectedItem.contextMenuActions == nil {
            return nil
        }
        else {
            return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
                UIMenu(title: "", children: selectedItem.contextMenuActions!)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard sections.indices.contains(section) else { return 0 }
        return sections[section].rows.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard sections.indices.contains(section) else { return nil }
        return sections[section].title
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        sections[section].header
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        sections[section].footer
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = sections[indexPath.section].rows[indexPath.row]
        return row.dequeueAndConfigure(from: tableView, at: indexPath)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        sections[indexPath.section].rows[indexPath.row].didSelect()
    }
}

// MARK: - Usable but cant be overridden methods
extension BaseViewController {
    func setupUI(animated: Bool = false) {
        guard !sections.isEmpty else { return }

        sections.flatMap { $0.rows }.forEach { row in
            if registeredReuseIds.insert(row.reuseId).inserted {
                row.register(on: tableView)
            }
        }

        if animated {
            tableView.performBatchUpdates({
                tableView.reloadSections(IndexSet(integersIn: 0 ..< max(1, sections.count)), with: .automatic)
            }, completion: nil)
        }
        else {
            tableView.reloadData()
        }
    }

    func addSection(_ rows: [BaseSectionRowProtocol], title: String? = nil, header: UIView? = nil, footer: UIView? = nil) {
        let section = BaseSection(title: title, header: header, footer: footer, rows)
        sections.append(section)
        setupUI()
    }

    func scrollToBottom(_ animated: Bool = false) {
        let sectionCount = tableView.numberOfSections
        guard sectionCount > 0 else { return }
        let lastSection = sectionCount - 1
        let rowCount = tableView.numberOfRows(inSection: lastSection)
        guard rowCount > 0 else { return }
        let lastRow = rowCount - 1
        let indexPath = IndexPath(row: lastRow, section: lastSection)
        tableView.scrollToRow(at: indexPath, at: .top, animated: animated)
    }
    
    func changeTableStyle(_ style: UITableView.Style) {
        tableView.removeFromSuperview()
        tableView = UITableView(frame: .zero, style: style)
        setupTableView()
    }
    
    func changeTableSeperatorStyle(_ style: UITableViewCell.SeparatorStyle) {
        tableView.separatorStyle = style
    }
    
    func setAllPadding(
        top: CGFloat = 0,
        bottom: CGFloat = 12,
        leading: CGFloat = 0,
        trailing: CGFloat = 0
    ) {
        topConstraint?.constant = top
        bottomConstraint?.constant = bottom
        leadingConstraint?.constant = leading
        trailingConstraint?.constant = trailing
    }
    
    func setHorizontalPadding(_ horizontal: CGFloat) {
        leadingConstraint?.constant = horizontal
        trailingConstraint?.constant = -horizontal
    }
    
    func setVerticalPadding(_ vertical: CGFloat) {
        topConstraint?.constant = vertical
        bottomConstraint?.constant = -vertical
    }
}

// MARK: - Private Methods
extension BaseViewController {
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.backgroundView = nil
        tableView.rowHeight = UITableView.automaticDimension
        tableView.cornerConfiguration = .corners(radius: 0)
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        topConstraint = tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        bottomConstraint = tableView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -12)
        leadingConstraint = tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor)
        trailingConstraint = tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        NSLayoutConstraint.activate([topConstraint, bottomConstraint, leadingConstraint, trailingConstraint].compactMap { $0 })
    }
    
    private func showLoading() {
        if loadingView.superview == nil {
            view.addSubview(loadingView)
            loadingView.setupCenterLayout()
            loadingView.startAnimating()
            tableView.isUserInteractionEnabled = false
        }
        else {
            loadingView.startAnimating()
            tableView.isUserInteractionEnabled = false
        }
    }
    
    private func hideLoading() {
        loadingView.stopAnimating()
        tableView.isUserInteractionEnabled = true
    }
    
    private func setupStateBinding() {
        viewModel.$state
            .dropFirst()
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .receive(on: RunLoop.main)
            .sink { [weak self] newState in
                guard let self else { return }
                self.handleStateChange(newState)
            }
            .store(in: &cancellables)
    }
    
    private func handleStateChange(_ state: ViewModelState) {
        switch state {
        case .loading:
            showLoading()
        default:
            hideLoading()
        }
    }
    
    private func registerDynamicBackgroundColor() {
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, _: UITraitCollection) in
            self.setBackgroundColor()
        }
    }

    private func setBackgroundColor() {
        if traitCollection.userInterfaceStyle == .light {
            view.backgroundColor = .secondarySystemBackground
        }
        else {
            view.backgroundColor = .systemBackground
        }
    }
}
