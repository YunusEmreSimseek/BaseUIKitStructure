//
//  TestViewController.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 25.10.2025.
//
import UIKit

final class TestViewController: BaseViewController<TestViewModel> {
    init() { super.init(TestViewModel()) }
    
    // MARK: - UI Components
    private var labelRow = LabelRow()
    private var buttonRow = ButtonRow()
    private var stackRow = StackRow()
    private var reloadButtonRow = ButtonRow()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    // MARK: - Setup
    private func setup() {
        configureLabelRow()
        configureButtonRow()
        configureStackRow()
        configureReloadButtonRow()
        addSection([labelRow, buttonRow, stackRow, reloadButtonRow])
    }
    
    // MARK: - Reload
    private func reload() {}
}

// MARK: - Component Configurations
extension TestViewController {
    private func configureLabelRow() {
        labelRow.configureView { [weak self] label in
            guard let self else { return }
            label.text = self.viewModel.labelValue
            label.textColor = .white
            label.backgroundColor = .black
            label.font = AppTheme.defaultLabelFont
        }
        
        labelRow.configureCell { cell in
            cell.backgroundColor = .red
        }
    }
    
    private func configureButtonRow() {
        buttonRow.configureView { button in
            var cfg = UIButton.Configuration.glass()
            cfg.title = "Change Label Text"
            cfg.font(.default)
            button.configuration = cfg
            button.backgroundColor = .systemBlue
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                self.viewModel.changeLabelValue()
                reloadTable()
            }, for: .touchUpInside)
        }
    }
    
    private func configureStackRow() {
        let label: UILabel = {
            let label = UILabel()
            label.textColor = .white
            label.backgroundColor = .black
            return label
        }()
        let button: UIButton = {
            let button = UIButton(type: .system)
            var cfg = UIButton.Configuration.glass()
            cfg.title = "Change Label Text"
            button.configuration = cfg
            button.backgroundColor = .systemBlue
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                Task {
                    self.viewModel.changeLabelValueAsync()
                    self.reloadTable()
                }
                
            }, for: .touchUpInside)
            return button
        }()
        stackRow.configureView { [weak self] stack in
            guard let self else { return }
            label.text = self.viewModel.labelValue
            stack.axis = .vertical
            stack.spacing = 8
            stack.addArrangedSubview(label)
            stack.addArrangedSubview(button)
        }
        stackRow.configureCell { cell in
            cell.backgroundColor = .green
        }
    }
    
    private func configureReloadButtonRow(){
        reloadButtonRow.configureView { button in
            var cfg = UIButton.Configuration.glass()
            cfg.title = "Reload Table"
            button.configuration = cfg
            button.addAction(UIAction{ [weak self] _ in
                guard let self else { return }
                self.reloadTable()
            }, for: .touchUpInside)
        }
    }
}

// MARK: - Helper Methods
extension TestViewController {}

// MARK: - Preview
#Preview {
    TestViewController()
}
