//
//  Computer.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/3/26.
//
//  Best move is a recursive algorithm that determines the computer move giving best board
//  position (score), assuming the human will move to minimize computer's advantage.  It uses
//  a brute-force approach by looking at all possible moves and counter-moves and assigning
//  a score to the final board positions.  The scores are returned to the top, alternating
//  between maximizing and minimizing scores based on whose turn it is (see diagrams, below).
//
//  Moves:
//
//    level      ,----'-----,
//      1        C1         C2       all computer moves
//              / \        / \
//      2      H   H      H   H      all human counter-moves
//            / \ / \    / \ / \
//      3    C  C C  C  C  C C  C    all computer counter-counter-moves
//
//  Scores: (start from the bottom)
//                    C1             best move
//    level      ,----'-----,
//      1        4          3        return move with highest score to top
//              / \        / \
//      2      4   5      3   6      return lowest scores to level 1 (assumes human plays defensively)
//            / \ / \    / \ / \
//      3    3  4 2  5  1  3 6  4    compute scores - return highest scores to level 2
//
//  Note: use an odd searchDepth, so algorithm stops going deeper on computer's turn
//
//================================
//        searchDepth = 2
//================================
//  Moves:
//
//    level      ,----'-----,
//      1        C1         C2       all computer moves
//              / \        / \
//      2      H   H      H   H      all human counter-moves
//
//  Scores: (start from the bottom)
//                    C1             best move
//    level      ,----'-----,
//      1        5          6        return move with lowest score to top
//              / \        / \
//      2      4   5      3   6      return highest scores to level 1 (assumes human plays offensively)
//
//  Note: availableSequences are just as large as searchDepth = 3, but not computed as many times
//

import UIKit

class Computer {
    
    var count = 0

    func bestMoveSequenceOn(page: Page) -> [Move] {
        var bestSequence = [Move(boxRowCol: .zero, side: .top)]
        count = 0
        //---------------------------------------------------------------------------------------
        _ = tryMoves(player: .computer, page: page, level: 1, bestSequence: &bestSequence)
        //---------------------------------------------------------------------------------------
        return bestSequence
    }
    
    private func tryMoves(player: Player, page: Page, level: Int, bestSequence: inout [Move]) -> Int {
        count += 1
        print("\(count) - ", terminator: "")
        var bestScore = player == .computer ? -1000 : 1000  // computer seeks max deep score, player seeks min deep score
        let availableSequences = page.availableSequences()
        var thisLevelScores = [Int]()
        var deeperLevelScores = [Int]()
        for moveSequence in availableSequences {
            var pageCopy = page  // use a fresh copy before making each move
            for move in moveSequence {
                var movePair = [move]
                if let adjacentMove = move.adjacentMove(on: pageCopy) {
                    movePair.append(adjacentMove)
                }
                _ = pageCopy.setLinesForMoves(movePair, for: player, isToggle: false)  // also sets owner, if boxes close
            }
            // save scores at this level for tie-breaker, in case all deeper-levels return same score
            var score = pageCopy.netScore(for: player)
            thisLevelScores.append(score)

            if let winner = pageCopy.winner {
                // game over - set score to extreme
                switch winner {
                case .computer:
                    score = 1000
                    if level == 1 {
                        bestSequence = moveSequence
                        return score  // next move wins - stop searching
                    }
                case .human:
                    score = -1000
                case .tie:
                    score = 0  // pws: not sure about this
                }
                thisLevelScores[thisLevelScores.endIndex - 1] = score  // replace this level score
            } else if level < Constant.searchDepth {
                // not at search depth - go to next level (else keep this level score)
                //---------------------------------------------------------------------------------------------
                score = tryMoves(player: player.other, page: pageCopy, level: level + 1, bestSequence: &bestSequence)
                //---------------------------------------------------------------------------------------------
                deeperLevelScores.append(score)
            }
            if level == 1 {
                // save best move (as well as best score), if level 1
                if score == bestScore {
                    if Bool.random() {  // don't always make same moves
                        bestSequence = moveSequence
                    }
                } else if score > bestScore {
                    bestScore = score
                    bestSequence = moveSequence
                }
            } else if player == .computer && score > bestScore {
                bestScore = score
            } else if player == .human && score < bestScore {
                bestScore = score
            }
        }
        // at level 1 (computer's move), if all deeper-level scores are the same, use computer's best first move
        if level == 1 && deeperLevelScores.allSatisfy({ $0 == deeperLevelScores.first }) {
            let maxScoreIndices = thisLevelScores.allIndices(of: thisLevelScores.max()!)
            let maxScoreIndex = maxScoreIndices.randomElement()!
            bestSequence = availableSequences[maxScoreIndex]
        }
        return bestScore
    }
}
