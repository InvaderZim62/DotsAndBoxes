//
//  ViewController.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

struct Constant {
    static let lineWidth: CGFloat = 3.4
    static let dotRadius: CGFloat = 3.4
    static let dotSpacing: CGFloat = 50
    static let searchDepth: Int = 3
    static var moveDelay: TimeInterval = 0.5
}

class ViewController: UIViewController, ComputerDelegate {
    
    var page = Page()
    let computer = Computer()
    var isGameOver = false
    var mostRecentMove: Move!
    var whoseTurn: Player! {
        didSet {
            turnLabel.text = "\(whoseTurn.rawValue)'s turn"
            if whoseTurn == .computer && !isGameOver {
                computerMove()
            }
        }
    }
    var isComputerMoving = false {
        didSet {
            progressBar.progress = 0
            progressBar.isHidden = !isComputerMoving
        }
    }

    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var scoreLabel: UILabel!
    @IBOutlet weak var pageView: PageView!
    @IBOutlet weak var progressBar: UIProgressView!
    @IBOutlet weak var turnLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        computer.delegate = self
        messageLabel.text = ""
        isComputerMoving = false
        whoseTurn = .human

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        pageView.addGestureRecognizer(tap)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let boxRows = Int(pageView.bounds.height / (Constant.dotSpacing)) - 1
        let boxCols = Int(pageView.bounds.width / (Constant.dotSpacing)) - 1
        page = Page(boxRows: boxRows, boxCols: boxCols)
        updateViewFromModel()
    }
    
    private func updateViewFromModel() {
        pageView.mostRecentMove = mostRecentMove
        pageView.boxes = page.boxes
    }
    
    // add line between closest two points to tap location;
    // set computer's turn, if no boxes were closed
    @objc private func handleTap(recognizer: UITapGestureRecognizer) {
        guard whoseTurn == .human, isGameOver == false else { return }
        let location = recognizer.location(in: pageView)
        let (dotA, dotB) = pageView.closestTwoDots(to: location)
        let moves = page.adjacentMovesForLineBetween(dotA: dotA, andDotB: dotB)
        guard !page.isMoveTaken(moves[0]) else { return }
        let isBoxClosed = page.setLinesForMoves(moves, for: .human, isToggle: false)
        mostRecentMove = moves[0]
        print(page)
        print("--------------------------")
        print("Human move: \(moves[0]))")
        print("--------------------------")
        updateViewFromModel()
        checkProgress()
        if !isBoxClosed {
            whoseTurn.next()
        }
    }

    // update scores and check for winner
    private func checkProgress() {
        scoreLabel.text = "Player: \(page.numberOfBoxes(for: .human))            Computer: \(page.numberOfBoxes(for: .computer))"
        if let winner = page.winner {
            isGameOver = true
            turnLabel.text = ""
            mostRecentMove = nil
            updateViewFromModel()
            switch winner {
            case .human:
                messageLabel.text = "You won!"
            case .computer:
                messageLabel.text = "Computer won!"
            case .tie:
                messageLabel.text = "Tie game!"
            }
        } else {
            isGameOver = false
            messageLabel.text = ""
        }
    }
    
    @IBAction func restartSelected(_ sender: UIButton) {
        guard !isComputerMoving else { return }
        page.reset()
        mostRecentMove = nil
        checkProgress()
        updateViewFromModel()
        whoseTurn = .human
    }
    
    // MARK: - ComputerDelegate
    
    func reportProgress(_ progress: Float) {
        DispatchQueue.main.async {
            self.progressBar.setProgress(progress, animated: true)
        }
    }
    
    // MARK: - Computer
    
    private func computerMove() {
        isComputerMoving = true
        DispatchQueue.global(qos: .userInitiated).async {
            //-----------------------------------------------------------
            let moves = self.computer.bestMoveSequenceOn(page: self.page)
            //-----------------------------------------------------------
            for (index, move) in moves.enumerated() {
                let delay = Double(index) * Constant.moveDelay
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    var movePair = [move]
                    if let adjacentMove = move.adjacentMove(on: self.page) {
                        movePair.append(adjacentMove)
                    }
                    _ = self.page.setLinesForMoves(movePair, for: .computer, isToggle: false)
                    self.mostRecentMove = movePair[0]
                    self.checkProgress()  // leave here, to update score label
                    self.updateViewFromModel()
                    print(self.page)
                    print("----------------------------")
                    print("Computer Move: \(move)")
                    print("----------------------------")
                    if index == moves.count - 1 {
                        self.isComputerMoving = false
                        if self.page.winner == nil {
                            self.whoseTurn.next()
                        }
                    }
                }
            }
        }
    }
}
