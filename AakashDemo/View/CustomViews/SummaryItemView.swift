//
//  SummaryItemView.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import UIKit

final class SummaryItemView: UIView {
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .darkGray
        return label
    }()
    
    let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .black
        label.textAlignment = .right
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError(Constant.fatalErrorMessage)
    }
    
    func configure(title: String, value: Double, percentage: Double? = nil, showCurrency: Bool = false) {
        titleLabel.text = title
        
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.maximumFractionDigits = 2
        numberFormatter.minimumFractionDigits = 2
        
        var valueText: String
        
        if showCurrency {
            valueText = "₹\(numberFormatter.string(from: NSNumber(value: value)) ?? "0.00")"
        } else {
            valueText = numberFormatter.string(from: NSNumber(value: value)) ?? "0.00"
        }
        
        if let percentage = percentage {
            let percentageText = String(format: " (%.2f%%)", percentage)
            valueText += percentageText
        }
        
        valueLabel.text = valueText
        
        // Set colors based on value
        if title.lowercased().contains("profit") || title.lowercased().contains("pnl") {
            valueLabel.textColor = value >= 0 ?
                UIColor(red: 0.11, green: 0.53, blue: 0.27, alpha: 1.0) : // Green for profit
                .red // Red for loss
        } else {
            valueLabel.textColor = .black
        }
    }
    
    private func setupViews() {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.alignment = .center
        stackView.spacing = 8
        
        addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
