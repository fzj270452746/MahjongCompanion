//
//  MHCHistoryDetailSheet.swift
//  MahjongCompanion
//

import UIKit

final class MHCHistoryDetailSheet: MHCBottomSheetController {

    private let item: MHCHistoryItem
    private let onOpen: () -> Void
    private let onDelete: () -> Void

    init(item: MHCHistoryItem, onOpen: @escaping () -> Void, onDelete: @escaping () -> Void) {
        self.item = item
        self.onOpen = onOpen
        self.onDelete = onDelete
        super.init()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func buildContent() {
        addTitle(item.title)
        addSubtitle("\(item.category.rawValue) · \(MHCHistoryManager.dateTimeFormatter.string(from: item.date))",
                    color: MHCDesign.Color.primary)
        addParagraph(title: "DETAILS", body: item.subtitle)

        let openButton = MHCPrimaryButton(title: "Open", style: .filled)
        openButton.onTap { [weak self] in self?.dismissSheet { self?.onOpen() } }
        contentStack.addArrangedSubview(openButton)

        let deleteButton = MHCPrimaryButton(title: "Delete", style: .destructive)
        deleteButton.onTap { [weak self] in
            self?.dismissSheet { self?.onDelete() }
        }
        contentStack.addArrangedSubview(deleteButton)
        addSpacer(4)
    }
}
