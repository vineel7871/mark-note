
//
//  SidebarViewController.swift
//  MarkEditMac
//
//  Created by cyan on 2/26/23.
//

import AppKit

final class SidebarViewController: NSViewController, NSOutlineViewDataSource, NSOutlineViewDelegate {
  private var folderURL: URL?
  private var fileURLs = [URL]()

  private lazy var outlineView: NSOutlineView = {
    let view = NSOutlineView()
    view.dataSource = self
    view.delegate = self
    view.headerView = nil
    view.addTableColumn(NSTableColumn())
    return view
  }()

  private lazy var scrollView: NSScrollView = {
    let view = NSScrollView()
    view.documentView = outlineView
    view.hasVerticalScroller = true
    return view
  }()

  // MARK: - Life Cycle

  override func loadView() {
    view = scrollView
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(didOpenFolder(_:)),
      name: .didOpenFolder,
      object: nil
    )
  }

  // MARK: - NSOutlineViewDataSource

  func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
    if item == nil {
      return fileURLs.count
    }
    return 0
  }

  func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
    return fileURLs[index]
  }

  func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
    return false
  }

  // MARK: - NSOutlineViewDelegate

  func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView? {
    let cell = (outlineView.makeView(withIdentifier: .init("Cell"), owner: self) as? NSTableCellView) ?? NSTableCellView()
    if let url = item as? URL {
      cell.textField?.stringValue = url.lastPathComponent
    }
    return cell
  }

  func outlineViewSelectionDidChange(_ notification: Notification) {
    let selectedRow = outlineView.selectedRow
    guard selectedRow >= 0 else { return }

    let url = fileURLs[selectedRow]
    NSDocumentController.shared.openDocument(withContentsOf: url, display: true) { _, _, _ in }
  }

  // MARK: - Private

  @objc private func didOpenFolder(_ notification: Notification) {
    guard let url = notification.object as? URL else {
      return
    }

    folderURL = url
    do {
      let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)
      fileURLs = contents.filter { $0.pathExtension.lowercased() == "md" || $0.pathExtension.lowercased() == "markdown" }
      outlineView.reloadData()
    } catch {
      // Handle error
    }
  }
}
