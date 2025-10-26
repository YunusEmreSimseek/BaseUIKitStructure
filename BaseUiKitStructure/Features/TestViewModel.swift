//
//  TestViewModel.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 25.10.2025.
//
import Foundation

final class TestViewModel: BaseViewModel {
    var value: Int = 0
    var labelValue: String = "Initial Value"

    func changeLabelValue() {
        value += 1
        labelValue = "Value: \(value)"
    }

    func changeLabelValueAsync() {
        setState(.loading)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }
            self.value += 1
            self.labelValue = "Value: \(self.value)"
            self.setState(.loaded)
        }
    }
}
