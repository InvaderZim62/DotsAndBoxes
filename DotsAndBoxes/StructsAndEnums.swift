//
//  StructsAndEnums.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import Foundation

enum Player: String, CaseIterable {
    case human
    case computer
    
    var other: Player {
        self == .human ? .computer : .human
    }
}

enum Winner {
    case human, computer, tie
}

struct RowCol: Hashable, CustomStringConvertible {
    var row: Int
    var col: Int
    
    static let zero = RowCol(row: 0, col: 0)
//    static let none = RowCol(row: -1, col: -1)

    var description: String {
        "(\(row), \(col))"
    }
}

enum Side: CaseIterable {
    case top, right, bottom, left
}

struct Move : CustomStringConvertible{
    var boxRowCol: RowCol
    var side: Side
    
    func adjacentMove(on page: Page) -> Move? {
        switch side {
        case .top:
            if boxRowCol.row > 0 {
                return Move(boxRowCol: RowCol(row: boxRowCol.row - 1, col: boxRowCol.col), side: .bottom)
            }
        case .right:
            if boxRowCol.col < page.boxCols - 1 {
                return Move(boxRowCol: RowCol(row: boxRowCol.row, col: boxRowCol.col + 1), side: .left)
            }
        case .bottom:
            if boxRowCol.row < page.boxRows - 1 {
                return Move(boxRowCol: RowCol(row: boxRowCol.row + 1, col: boxRowCol.col), side: .top)
            }
        case .left:
            if boxRowCol.col > 0 {
                return Move(boxRowCol: RowCol(row: boxRowCol.row, col: boxRowCol.col - 1), side: .right)
            }
        }
        return nil
    }
    
    var description: String {
        "\(boxRowCol) \(side)"
    }
}

struct Box: CustomStringConvertible {
    var isLineOn: [Side: Bool] = [.top: false, .right: false, .bottom: false, .left: false]  // usage: isSideLined[.right] = true
    var owner: Player?
    
    var isClosed: Bool {
        isLineOn.values.allSatisfy(\.self)
    }
    
    var description: String {
        "\(isLineOn[.top]!) \(isLineOn[.right]!) \(isLineOn[.bottom]!) \(isLineOn[.left]!)"
    }
}
