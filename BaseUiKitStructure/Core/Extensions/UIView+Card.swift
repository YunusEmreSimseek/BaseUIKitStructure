//
//  UIView+Card.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 26.10.2025.
//
import UIKit

extension UIView {
    func card(radius: CGFloat = 12, bgColor: UIColor = .secondarySystemGroupedBackground) {
        self.layer.applyShadow(radius)
        self.backgroundColor = bgColor
    }
}
