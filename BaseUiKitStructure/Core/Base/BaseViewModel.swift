//
//  BaseViewModel.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 25.10.2025.
//
import Combine

class BaseViewModel {
    @Published private(set) var state: ViewModelState
    
    init(state: ViewModelState = .idle) {
        self.state = state
    }
    
    func setState(_ newState: ViewModelState) {
        state = newState
    }
}

enum ViewModelState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

