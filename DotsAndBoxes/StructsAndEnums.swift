//
//  StructsAndEnums.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import Foundation

enum Player: String, CaseIterable {
    case human = "Player"
    case computer = "Computer"
    
    var other: Player {
        self == .human ? .computer : .human
    }
}

enum Winner {
    case human, computer, tie
}

struct RowCol: Comparable, Hashable, CustomStringConvertible {
    var row: Int
    var col: Int
    
    static let zero = RowCol(row: 0, col: 0)
    
    static func <(lhs: RowCol, rhs: RowCol) -> Bool {
        return lhs.row < rhs.row || (lhs.row == rhs.row && lhs.col < rhs.col)
    }
    
    var description: String {
        "(\(row), \(col))"
    }
}

enum Side: Comparable, CaseIterable {
    case top, right, bottom, left
}

struct Move: Comparable, Hashable, CustomStringConvertible {  // Comparable for [Move].sorted(), Hashable for Set([Move])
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
    
    static func <(lhs: Move, rhs: Move) -> Bool {
        return lhs.boxRowCol < rhs.boxRowCol || (lhs.boxRowCol == rhs.boxRowCol && lhs.side < rhs.side)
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
