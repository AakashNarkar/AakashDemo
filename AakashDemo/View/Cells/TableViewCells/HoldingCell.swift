//
//  HoldingCell.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import UIKit

final class HoldingCell: UITableViewCell {
    
    private let symbolLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private let ltpLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .label
        label.textAlignment = .right
        return label
    }()
    
    private let quantityLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let pnlLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textAlignment = .right
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError(Constant.fatalErrorMessage)
    }
    
    func configure(with holding: UserHolding) {
        symbolLabel.text = holding.symbol
        ltpLabel.text = "LTP: ₹\(String(format: "%.2f", holding.ltp))"
        quantityLabel.text = "NET QTY: \(holding.quantity)"
        
        let totalPnlValue = holding.totalPnl
        let formatted = String(format: "%.2f", abs(totalPnlValue))

        if totalPnlValue < 0 {
            pnlLabel.text = "P&L: -₹\(formatted)"
        } else {
            pnlLabel.text = "P&L: ₹\(formatted)"
        }
        pnlLabel.textColor = holding.totalPnl >= 0 ? .systemGreen : .systemRed
    }
    
    private func setupViews() {
        self.selectionStyle = .none
        let stackView = UIStackView(arrangedSubviews: [
            createLeftStack(),
            createRightStack()
        ])
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.alignment = .center
        stackView.spacing = 8
        
        contentView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    private func createLeftStack() -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [symbolLabel, quantityLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .leading
        return stack
    }
    
    private func createRightStack() -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [ltpLabel, pnlLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .trailing
        return stack
    }
}
