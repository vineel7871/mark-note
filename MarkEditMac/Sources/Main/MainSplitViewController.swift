
//
//  MainSplitViewController.swift
//  MarkEditMac
//
//  Created by cyan on 2/26/23.
//

import AppKit

final class MainSplitViewController: NSSplitViewController {
  // MARK: - Life Cycle

  override func viewDidLoad() {
    super.viewDidLoad()
    splitView.dividerStyle = .thin
  }
}
