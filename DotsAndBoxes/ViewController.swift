//
//  ViewController.swift
//  DotsAndBoxes
//
//  Created by Phil Stern on 11/1/26.
//

import UIKit

struct Constant {
    static let dotRadius: CGFloat = 3
    static let dotSpacing: CGFloat = 40
}

class ViewController: UIViewController {
    
    var page: Page!

    @IBOutlet weak var pageView: PageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        pageView.addGestureRecognizer(tap)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        print("viewDidLayoutSubviews")
        let rows = Int(pageView.bounds.height / (Constant.dotSpacing)) - 1
        let cols = Int(pageView.bounds.width / (Constant.dotSpacing)) - 1
        page = Page(rows: rows, cols: cols)
        pageView.rows = rows
        pageView.cols = cols  // set cols after rows, to run its didSet
    }
    
    private func updateViewFromModel() {
        pageView.boxes = page.boxes
    }
    
    @objc private func handleTap(recognizer: UITapGestureRecognizer) {
        let location = recognizer.location(in: pageView)
        let (dotA, dotB) = pageView.closestTwoDots(to: location)
        page.toggleLineBetween(dotA: dotA, andDotB: dotB)
        updateViewFromModel()
    }
}
