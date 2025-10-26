//
//  LoadingView.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 25.10.2025.
//
import UIKit

final class LoadingView: UIActivityIndicatorView {
    init() {
        super.init(frame: .zero)
        self.style = .large
        self.hidesWhenStopped = true
        self.translatesAutoresizingMaskIntoConstraints = false
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupCenterLayout() {
        guard let superview else { return }
        self.centerXAnchor.constraint(equalTo: superview.centerXAnchor).isActive = true
        self.centerYAnchor.constraint(equalTo: superview.centerYAnchor).isActive = true
    }
}




