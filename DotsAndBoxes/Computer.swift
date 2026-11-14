//
//  Computer.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/3/26.
//

import UIKit

class Computer {

    func bestMoveSequenceOn(page: Page) -> [Move] {
        var bestSequence = [Move(boxRowCol: .zero, side: .top)]
        //---------------------------------------------------------------------------------------
        _ = tryMoves(player: .computer, page: page, level: 1, bestSequence: &bestSequence)
        //---------------------------------------------------------------------------------------
        return bestSequence
    }
    
    private func tryMoves(player: Player, page: Page, level: Int, bestSequence: inout [Move]) -> Int {
        var bestScore = player == .computer ? -1000 : 1000  // computer seeks max deep score, player seeks min deep score
        let availableSequences = page.availableSequences()
        var thisLevelScores = [Int]()
        var deeperLevelScores = [Int]()
        for moveSequence in availableSequences {
            var pageCopy = page  // use a fresh copy before making each move
            var movePair = [Move]()
            for move in moveSequence {
                movePair.append(move)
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
