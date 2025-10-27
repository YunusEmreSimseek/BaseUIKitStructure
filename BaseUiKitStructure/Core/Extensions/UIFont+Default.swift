//
//  UIFont+Default.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 27.10.2025.
//
import UIKit

extension UIFont {
    
    static var `default`: UIFont {
        return .preferredFont(forTextStyle: .body)
    }

}
