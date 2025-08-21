//
//  PortfolioSummaryView.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import UIKit

import UIKit

final class PortfolioSummaryView: UIView {
    
    var onToggle: (() -> Void)?
    
    private let expandButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: Constant.arrowImage), for: .normal)
        button.tintColor = .black
        button.backgroundColor = .systemGray6
        button.layer.cornerRadius = 15
        return button
    }()
    
    private let totalPnlView = SummaryItemView()
    private let currentValueView = SummaryItemView()
    private let totalInvestmentView = SummaryItemView()
    private let todaysPnlView = SummaryItemView()
    
    private let containerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        return stack
    }()
    
    private var expandedViews: [UIView] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError(Constant.fatalErrorMessage)
    }
    
    func configure(with summary: PortfolioSummary, isExpanded: Bool) {
        currentValueView.configure(title: "Current Value*", value: summary.currentValue, showCurrency: true)
        totalInvestmentView.configure(title: "Total Investment*", value: summary.totalInvestment, showCurrency: true)
        todaysPnlView.configure(title: "Today's Profit & Loss*", value: summary.todaysPnl, showCurrency: true)
        totalPnlView.configure(title: "Profit & Loss*",
                              value: summary.totalPnl,
                              percentage: summary.totalPnlPercentage,
                              showCurrency: true)
        
        updateExpandedState(isExpanded)
    }
    
    private func setupViews() {
        backgroundColor = .white
        
        // Add shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: -2)
        layer.shadowRadius = 6
        layer.shadowOpacity = 0.1
        
        addSubview(containerStack)
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            containerStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        ])
        
        // collapsed row: P&L + button
        let collapsedRow = UIStackView(arrangedSubviews: [totalPnlView, expandButton])
        collapsedRow.axis = .horizontal
        collapsedRow.spacing = 12
        collapsedRow.alignment = .center
        containerStack.addArrangedSubview(collapsedRow)
        
        NSLayoutConstraint.activate([
            expandButton.widthAnchor.constraint(equalToConstant: 20),
            expandButton.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        // expanded views (hidden initially)
        expandedViews = [todaysPnlView, totalInvestmentView ,currentValueView]
        expandedViews.forEach { view in
            view.isHidden = true
            containerStack.insertArrangedSubview(view, at: 0)
        }
    }
    
    private func setupActions() {
        expandButton.addTarget(self, action: #selector(toggleExpand), for: .touchUpInside)
        
        // Tap gesture on whole view
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(toggleExpand))
        addGestureRecognizer(tapGesture)
    }
    
    @objc private func toggleExpand() {
        onToggle?()
    }
    
    private func updateExpandedState(_ isExpanded: Bool) {
        expandedViews.forEach { $0.isHidden = !isExpanded }
        
        // Update button rotation
        UIView.animate(withDuration: 0.3) {
            self.expandButton.transform = isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
        }
    }
}
