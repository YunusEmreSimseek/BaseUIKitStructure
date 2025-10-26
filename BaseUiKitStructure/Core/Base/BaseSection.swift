//
//  BaseSection.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 25.10.2025.
//
import UIKit

protocol BaseSectionProtocol {
    var rows: [BaseSectionRowProtocol] { get }
    var title: String? { get }
    var footer: UIView? { get }
    var header: UIView? { get }
}

struct BaseSection: BaseSectionProtocol {
    var rows: [BaseSectionRowProtocol]
    var title: String?
    var footer: UIView?
    var header: UIView?

    init(
        title: String? = nil,
        header: UIView? = nil,
        footer: UIView? = nil,
        _ rows: [BaseSectionRowProtocol],
    ) {
        self.rows = rows
        self.title = title
        self.header = header
        self.footer = footer
    }
}
