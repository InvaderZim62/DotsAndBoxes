//
//  Page.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//
//  Page is the game model.
//

import Foundation

struct Page: CustomStringConvertible {
    var boxRows: Int
    var boxCols: Int
    var boxes: [[Box]]  // 2D array of all boxes on page, each indicating which lines are drawn
    
    init(boxRows: Int = 0, boxCols: Int = 0) {
        self.boxRows = boxRows
        self.boxCols = boxCols
        boxes = Array(repeating: Array(repeating: Box(), count: boxCols), count: boxRows)
//        boxCloseTest()
//        doubleBoxCloseTest()
    }
    
    mutating func boxCloseTest() {
        guard !boxes.isEmpty else { return }
        boxes[0][0].isLineOn[.top] = true
        boxes[0][0].isLineOn[.bottom] = true
    }
    
    mutating func doubleBoxCloseTest() {
        guard !boxes.isEmpty else { return }
        boxes[0][0].isLineOn[.right] = true
        boxes[0][1].isLineOn[.left] = true
        boxes[0][1].isLineOn[.bottom] = true
        boxes[1][1].isLineOn[.top] = true
        boxes[0][2].isLineOn[.bottom] = true
        boxes[1][2].isLineOn[.top] = true
        boxes[0][2].isLineOn[.right] = true
        boxes[0][3].isLineOn[.left] = true
    }
    
    var winner: Winner? {
        let humanBoxes = numberOfBoxes(for: .human)
        let computerBoxes = numberOfBoxes(for: .computer)
        if humanBoxes + computerBoxes < boxRows * boxCols {
            return nil  // game not over
        } else if humanBoxes > computerBoxes {
            return .human
        } else if computerBoxes > humanBoxes {
            return .computer
        } else {
            return .tie
        }
    }
    
    // set lines on boxes adjacent to the line formed by two dots, and sets owners if boxes close
    // return true, if any box went from open to closed
    mutating func setAdjacentLinesBetween(dotA: RowCol, andDotB dotB: RowCol, for player: Player, isToggle: Bool) -> (Move,Bool) {
        let moves = adjacentMovesForLineBetween(dotA: dotA, andDotB: dotB)
        let didBoxClose = setLinesForMoves(moves, for: player, isToggle: isToggle)
        print(self)
        print("Human move: \(moves[0]))")
        return (moves[0], didBoxClose)
    }

    // return adjacent moves for placing line between two dots
    // ex. box(0, 0) .right & box(0, 1) .left are the two moves associated with a vertical line between first two boxes
    func adjacentMovesForLineBetween(dotA: RowCol, andDotB dotB: RowCol) -> [Move] {
        var moves = [Move]()  // equivalent move for line between dots
        if dotA.row == dotB.row {
            // horizontal line - set upper and lower boxes
            let minCol = min(dotA.col, dotB.col)
            let upperBoxRowCol = RowCol(row: dotA.row - 1, col: minCol)
            let lowerBoxRowCol = RowCol(row: dotA.row, col: minCol)
            if upperBoxRowCol.row >= 0 {
                moves.append(Move(boxRowCol: upperBoxRowCol, side: .bottom))
            }
            if lowerBoxRowCol.row < boxRows {
                moves.append(Move(boxRowCol: lowerBoxRowCol, side: .top))
            }
        } else {
            // vertical line - set left and right boxes
            let minRow = min(dotA.row, dotB.row)
            let leftBoxRowCol = RowCol(row: minRow, col: dotA.col - 1)
            let rightBoxRowCol = RowCol(row: minRow, col: dotA.col)
            if leftBoxRowCol.col >= 0 {
                moves.append(Move(boxRowCol: leftBoxRowCol, side: .right))
            }
            if rightBoxRowCol.col < boxCols {
                moves.append(Move(boxRowCol: rightBoxRowCol, side: .left))
            }
        }
        return moves
    }
    
    // sets lines on array of one-sided moves, and sets owners if boxes close
    mutating func setLinesForMoves(_ moves: [Move], for player: Player, isToggle: Bool) -> Bool {
        var didBoxClose = false
        for move in moves {
            didBoxClose = setLineOn(move.side, of: move.boxRowCol, for: player, isToggle: isToggle) || didBoxClose
        }
        return didBoxClose
    }

    // set one line only (not adjacent boxes' line);
    // return true if box went from open to closed
    private mutating func setLineOn(_ side: Side, of boxRowCol: RowCol, for player: Player, isToggle: Bool) -> Bool {
        let isOpenPast = !boxes[boxRowCol.row][boxRowCol.col].isClosed
        if isToggle {
            boxes[boxRowCol.row][boxRowCol.col].isLineOn[side] = !boxes[boxRowCol.row][boxRowCol.col].isLineOn[side]!
        } else {
            boxes[boxRowCol.row][boxRowCol.col].isLineOn[side] = true
        }
        let isClosedNow = boxes[boxRowCol.row][boxRowCol.col].isClosed
        boxes[boxRowCol.row][boxRowCol.col].owner = isClosedNow ? player : nil  // mark owner if box is closed
        return isOpenPast && isClosedNow
    }

    // MARK: - Computer
    
    func availableSequences() -> [[Move]] {  // pws: this intermediate func may not be necessary
        var sequences = [[Move]]()
        //----------------------------------------
        sequences += availableSequences(in: boxes)
        //----------------------------------------
        return sequences
    }
    
    // sequences of one-sided moves
    private func availableSequences(in boxes: [[Box]]) -> [[Move]] {
        var allSequences = [[Move]]()
        for move in availableOneSidedMoves(in: boxes) {
            // make move and its adjacent move on a copy of boxes;
            var boxesCopy = boxes
            boxesCopy[move.boxRowCol.row][move.boxRowCol.col].isLineOn[move.side] = true
            var didBoxClose = boxesCopy[move.boxRowCol.row][move.boxRowCol.col].isClosed
            if let adjacentMove = move.adjacentMove(on: self) {  // self needed for max rows and cols
                boxesCopy[adjacentMove.boxRowCol.row][adjacentMove.boxRowCol.col].isLineOn[adjacentMove.side] = true
                didBoxClose = didBoxClose || boxesCopy[adjacentMove.boxRowCol.row][adjacentMove.boxRowCol.col].isClosed
            }
            if didBoxClose {
                // move closed a box - make another move (don't need to set boxes' owner)
                //-----------------------------------------------
                var sequences = availableSequences(in: boxesCopy)
                //-----------------------------------------------
                if !sequences.isEmpty {
                    // add move to front of each returned sequence, before adding to allSequences
                    sequences.indices.forEach { sequences[$0].insert(contentsOf: [move], at: 0) }
                }
                allSequences.append(contentsOf: sequences)
            } else {
                allSequences.append([move])  // move by itself is one sequence, if it doesn't close a box
            }
        }
        return allSequences
    }

    // one-sided moves, to prevent repeating (adjacent moves can be obtained with Move.adjacentMove);
    // left sides of left column boxes, top sides of top row boxes, and right and bottom sides of all boxes
    func availableOneSidedMoves(in boxes: [[Box]]) -> [Move] {
        var moves = [Move]()
        // left column, left side
        for boxRow in 0..<boxRows {
            let boxRowCol = RowCol(row: boxRow, col: 0)
            let box = boxes[boxRow][0]
            if box.isLineOn[.left] == false {
                moves.append(Move(boxRowCol: boxRowCol, side: .left))
            }
        }
        // top row, top side
        for boxCol in 0..<boxCols {
            let boxRowCol = RowCol(row: 0, col: boxCol)
            let box = boxes[0][boxCol]
            if box.isLineOn[.top] == false {
                moves.append(Move(boxRowCol: boxRowCol, side: .top))
            }
        }
        // all boxes, right and bottom sides
        for boxRow in 0..<boxRows {
            for boxCol in 0..<boxCols {
                let boxRowCol = RowCol(row: boxRow, col: boxCol)
                let box = boxes[boxRow][boxCol]
                if box.isLineOn[.right] == false {
                    moves.append(Move(boxRowCol: boxRowCol, side: .right))
                }
                if box.isLineOn[.bottom] == false {
                    moves.append(Move(boxRowCol: boxRowCol, side: .bottom))
                }
            }
        }
        return moves
    }
    
    func netScore(for player: Player) -> Int {
        numberOfBoxes(for: player) - numberOfBoxes(for: player.other)
    }
    
    private func numberOfBoxes(for player: Player) -> Int {
        boxes.flatMap { $0 }.filter { $0.owner == player }.count
    }

    // MARK: - CustomStringConvertible
    
    //     0   1   2   3
    //   .---.   .   .---.
    // 0 | C |   |
    //   .---.   .---.   .
    // 1 |               |
    //   .   .---.---.   .
    // 2         | H |
    //   .   .   .---.   .
    
    // draw top sides of top row boxes, left sides of left column boxes, and right and bottom sides of all boxes
    var description: String {
        var string = "\n     "
        string += Array(0..<boxCols).map { "\($0)" }.joined(separator: "   ")
        for row in 0..<boxRows {
            var topString = "\n   ."
            var midString = String(format: "\n%2d ", row)
            var bottomString = "\n   "
            for col in 0..<boxCols {
                let box = boxes[row][col]
                if row == 0 {
                    topString += box.isLineOn[.top]! ? "---." : "   ."
                } else {
                    topString = ""
                }
                if col == 0 {
                    midString += box.isLineOn[.left]! ? "|" : " "
                    bottomString += "."
                }
                midString += box.owner == nil ? "   " : " \(box.owner! == .computer ? "C" : "H") "
                midString += box.isLineOn[.right]! ? "|" : " "
                bottomString += box.isLineOn[.bottom]! ? "---." : "   ."
            }
            string += topString + midString + bottomString
        }
        return string
    }
    
    // use next version of description for more thorough debugging
    
    //     0    1    2    3
    //   .---..   ..   ..---.
    // 0 | C ||   ||
    //   .---..   ..---..   .
    //   .---..   ..---..   .
    // 1 |                  |
    //   .   ..---..---..   .
    //   .   ..---..---..   .
    // 2          || H ||
    //   .   ..   ..---..   .
    
//    // draw all sides of all boxes
//    var description: String {
//        var string = "\n     "
//        string += Array(0..<boxCols).map { "\($0)" }.joined(separator: "    ")
//        for row in 0..<boxRows {
//            var topString = "\n   "
//            var midString = String(format: "\n%2d ", row)
//            var bottomString = "\n   "
//            for col in 0..<boxCols {
//                let box = boxes[row][col]
//                topString += box.isLineOn[.top]! ? ".---." : ".   ."
//                bottomString += box.isLineOn[.bottom]! ? ".---." : ".   ."
//                midString += box.isLineOn[.left]! ? "|" : " "
//                midString += box.owner == nil ? "   " : " \(box.owner! == .computer ? "C" : "H") "
//                midString += box.isLineOn[.right]! ? "|" : " "
//            }
//            string += topString + midString + bottomString
//        }
//        return string
//    }
}
