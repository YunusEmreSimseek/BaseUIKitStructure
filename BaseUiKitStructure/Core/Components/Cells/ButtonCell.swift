//
//  ButtonCell.swift
//  BaseUiKitStructure
//
//  Created by Emre Simsek on 26.10.2025.
//
import UIKit

typealias ButtonRow = BaseSectionRow<ButtonCell>

final class ButtonCell: BaseTableCell<UIButton> {
    override func prepareForReuse() {
        super.prepareForReuse()
        view.configuration = nil
        view.removeTarget(nil, action: nil, for: .allEvents)
    }
    
}
