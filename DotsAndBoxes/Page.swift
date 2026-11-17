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
//        computerWinTest()
    }
    
    mutating func reset() {
        boxes = Array(repeating: Array(repeating: Box(), count: boxCols), count: boxRows)
    }
    
    mutating func boxCloseTest() {
        guard !boxes.isEmpty else { return }
        boxes[0][0].isLineOn[.top] = true
        boxes[0][0].isLineOn[.bottom] = true
        boxes[1][0].isLineOn[.top] = true
    }
    
    mutating func computerWinTest() {
        guard !boxes.isEmpty else { return }
        closeBox(RowCol(row: 0, col: 0), for: .computer)
        closeBox(RowCol(row: 0, col: 1), for: .human)
        boxes[1][0].isLineOn[.left] = true
        boxes[1][1].isLineOn[.right] = true
        boxes[1][1].isLineOn[.bottom] = true
    }
    
    mutating func closeBox(_ rowCol: RowCol, for player: Player) {
        for side in Side.allCases {
            boxes[rowCol.row][rowCol.col].isLineOn[side] = true
            if let adjacentMove = Move(boxRowCol: rowCol, side: side).adjacentMove(on: self) {
                _ = setLinesForMoves([adjacentMove], for: player, isToggle: false)
            }
        }
        boxes[rowCol.row][rowCol.col].owner = player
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
    
    func isAnyBoxOpenIn(_ boxes: [[Box]]) -> Bool {
        boxes.flatMap { $0 }.filter { !$0.isClosed }.count > 0
    }
    
    func isMoveTaken(_ move: Move) -> Bool {
        return boxes[move.boxRowCol.row][move.boxRowCol.col].isLineOn[move.side]!
    }

    // return adjacent moves for line between two dots
    // ex. box(0, 0) .right & box(0, 1) .left are the two moves associated with a vertical line between first two boxes
    func adjacentMovesForLineBetween(dotA: RowCol, andDotB dotB: RowCol) -> [Move] {
        var adjacentMoves = [Move]()
        if dotA.row == dotB.row {
            // horizontal line - set upper and lower boxes
            let boxCol = min(dotA.col, dotB.col)
            let upperBoxRowCol = RowCol(row: dotA.row - 1, col: boxCol)
            let lowerBoxRowCol = RowCol(row: dotA.row, col: boxCol)
            // first and last rows don't have an adjacent box
            if upperBoxRowCol.row >= 0 {
                adjacentMoves.append(Move(boxRowCol: upperBoxRowCol, side: .bottom))
            }
            if lowerBoxRowCol.row < boxRows {
                adjacentMoves.append(Move(boxRowCol: lowerBoxRowCol, side: .top))
            }
        } else {
            // vertical line - set left and right boxes
            let boxRow = min(dotA.row, dotB.row)
            let leftBoxRowCol = RowCol(row: boxRow, col: dotA.col - 1)
            let rightBoxRowCol = RowCol(row: boxRow, col: dotA.col)
            // first and last columns don't have an adjacent box
            if leftBoxRowCol.col >= 0 {
                adjacentMoves.append(Move(boxRowCol: leftBoxRowCol, side: .right))
            }
            if rightBoxRowCol.col < boxCols {
                adjacentMoves.append(Move(boxRowCol: rightBoxRowCol, side: .left))
            }
        }
        return adjacentMoves
    }
    
    // set lines on one-sided moves, and set owners if boxes close
    mutating func setLinesForMoves(_ moves: [Move], for player: Player, isToggle: Bool) -> Bool {
        var didBoxClose = false
        for move in moves {
            didBoxClose = setLineOn(move.side, of: move.boxRowCol, for: player, isToggle: isToggle) || didBoxClose
        }
        return didBoxClose
    }

    // set one line only (not adjacent boxes' line), and owner if box closed;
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
    
    // all possible open moves, plus all possible consecutive box closures, followed by an open move
    func availableSequences() -> [[Move]] {
        //----------------------------------------
        let (sequences, _) = availableSequences(in: boxes)
        //----------------------------------------
        return uniqueSequences(from: sequences)
    }
    
    // sequences of one-sided moves
    private func availableSequences(in boxes: [[Box]]) -> ([[Move]], Bool) {
        var allSequences = [[Move]]()
        var didBoxClose = false
        for move in availableOneSidedMoves(in: boxes) {
            // make move and its adjacent move on a copy of boxes;
            var boxesCopy = boxes
            boxesCopy[move.boxRowCol.row][move.boxRowCol.col].isLineOn[move.side] = true
            didBoxClose = boxesCopy[move.boxRowCol.row][move.boxRowCol.col].isClosed
            if let adjacentMove = move.adjacentMove(on: self) {  // self needed for max rows and cols
                boxesCopy[adjacentMove.boxRowCol.row][adjacentMove.boxRowCol.col].isLineOn[adjacentMove.side] = true
                didBoxClose = didBoxClose || boxesCopy[adjacentMove.boxRowCol.row][adjacentMove.boxRowCol.col].isClosed
            }
            if didBoxClose && isAnyBoxOpenIn(boxesCopy) {
                // move closed a box - make another move (don't need to set boxes' owner)
                //--------------------------------------------------------------------
                var (sequences, didDeeperBoxClose) = availableSequences(in: boxesCopy)
                //--------------------------------------------------------------------
                if !sequences.isEmpty {
                    // add move to front of each returned sequence, before adding to allSequences
                    sequences.indices.forEach { sequences[$0].insert(contentsOf: [move], at: 0) }
                }
                allSequences.append(contentsOf: sequences)
                if !didDeeperBoxClose {
                    // computer closed all possible boxes
                    // note: this short-cut may prevent best possible computer move;
                    //       commit c553c85 has optimal code (pure brute-force, but slow)
                    return (allSequences, false)
                }
            } else {
                allSequences.append([move])  // move by itself is one sequence, if it doesn't close a box (or if closes last box)
            }
        }
        return (allSequences, didBoxClose)
    }
    
    // eliminate sequences of the same moves in different order (giving same results)
    // notes:
    // - the unique sequences must be returned in their original order
    // - near end of game for 5x6 dots using searchDepth 2, there can be
    //   2 million sequences (~2500 unique), resulting in extremely slow play
    private func uniqueSequences(from sequences: [[Move]]) -> [[Move]] {
        let sortedSequences = sequences.map { $0.sorted() }
        let uniqueSortedSequences = Array(Set(sortedSequences))
        let indicesOfUniqueSortedSequences = uniqueSortedSequences.map { sortedSequences.firstIndex(of: $0) }
        let uniqueSequences = indicesOfUniqueSortedSequences.map { sequences[$0!] }
//        print("\(uniqueSequences.count)/\(sequences.count)")
        return uniqueSequences
    }

    // one-sided moves, to prevent repeating (adjacent moves can be obtained with Move.adjacentMove);
    // horizontal moves followed by vertical moves (top to bottom, left-to-right)
    func availableOneSidedMoves(in boxes: [[Box]]) -> [Move] {
        var moves = [Move]()
        // top row, top side
        for boxCol in 0..<boxCols {
            if boxes[0][boxCol].isLineOn[.top] == false {
                moves.append(Move(boxRowCol: RowCol(row: 0, col: boxCol), side: .top))
            }
        }
        // all boxes, bottom side
        for boxRow in 0..<boxRows {
            for boxCol in 0..<boxCols {
                if boxes[boxRow][boxCol].isLineOn[.bottom] == false {
                    moves.append(Move(boxRowCol: RowCol(row: boxRow, col: boxCol), side: .bottom))
                }
            }
        }
        // left column, left side
        for boxRow in 0..<boxRows {
            if boxes[boxRow][0].isLineOn[.left] == false {
                moves.append(Move(boxRowCol: RowCol(row: boxRow, col: 0), side: .left))
            }
        }
        // all boxes, right side
        for boxCol in 0..<boxCols {
            for boxRow in 0..<boxRows {
                if boxes[boxRow][boxCol].isLineOn[.right] == false {
                    moves.append(Move(boxRowCol: RowCol(row: boxRow, col: boxCol), side: .right))
                }
            }
        }
        return moves
    }
    
    // higher is better
    func netScore(for player: Player) -> Int {
        numberOfBoxes(for: player) - numberOfBoxes(for: player.other)
    }
    
    func numberOfBoxes(for player: Player) -> Int {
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
    
    // this version indents the printed page by the computer move search level
    func description(indent: String) -> String {
        var string = "\n     "
        string += (indent + Array(0..<boxCols).map { "\($0)" }.joined(separator: "   "))
        for row in 0..<boxRows {
            var topString = "\n\(indent)   ."
            var midString = String(format: "\n\(indent)%2d ", row)
            var bottomString = "\n\(indent)   "
            for col in 0..<boxCols {
                let box = boxes[row][col]
                if row == 0 {
                    topString += box.isLineOn[.top]! ? "---." : "   ."
                } else {
                    topString = indent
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
