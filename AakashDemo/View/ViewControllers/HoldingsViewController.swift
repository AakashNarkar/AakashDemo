//
//  HoldingsViewController.swift
//  AakashDemo
//
//  Created by Aakash Narkar on 22/08/25.
//

import UIKit

final class HoldingsViewController: UIViewController {
    
    private var viewModel: HoldingsViewModelProtocol
    private let tableView = UITableView()
    private let summaryView = PortfolioSummaryView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    init(viewModel: HoldingsViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError(Constant.fatalErrorMessage)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupViews()
        setupBindings()
        viewModel.fetchHoldings()
    }
    
    private func setupNavigationBar() {
        title = Constant.navigationTitle
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = .black
    }
    
    private func setupViews() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.96, alpha: 1.0)
        
        setupTableView()
        setupSummaryView()
        setupLoadingIndicator()
    }
    
    private func setupTableView() {
        tableView.register(HoldingCell.self, forCellReuseIdentifier: Constant.cellIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 86
        tableView.separatorStyle = .singleLine
        tableView.backgroundColor = .clear
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 100, right: 0) // Space for summary view
        
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    private func setupSummaryView() {
        summaryView.onToggle = { [weak self] in
            self?.viewModel.toggleExpandedState()
        }
        
        view.addSubview(summaryView)
        summaryView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            summaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            summaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            summaryView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        view.bringSubviewToFront(summaryView)
    }
    
    private func setupLoadingIndicator() {
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.color = .systemBlue
        loadingIndicator.startAnimating()
        
        view.addSubview(loadingIndicator)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        view.bringSubviewToFront(loadingIndicator)
    }
    
    private func setupBindings() {
        viewModel.onUpdate = { [weak self] in
            DispatchQueue.main.async {
                self?.tableView.reloadData()
                self?.updateSummaryView()
                self?.loadingIndicator.stopAnimating()
                self?.tableView.refreshControl?.endRefreshing()
            }
        }
        
        viewModel.onError = { [weak self] error in
            DispatchQueue.main.async {
                self?.showError(error)
                self?.loadingIndicator.stopAnimating()
                self?.tableView.refreshControl?.endRefreshing()
            }
        }
    }
    
    @objc private func refreshData() {
        viewModel.fetchHoldings()
    }
    
    private func updateSummaryView() {
        let summary = viewModel.portfolioSummary
        summaryView.configure(with: summary, isExpanded: viewModel.isExpanded)
        
        let newHeight: CGFloat = viewModel.isExpanded ? 145 : 55
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: newHeight, right: 0)
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func showError(_ error: Error) {
        let alert = UIAlertController(title: Constant.errorTitle,
                                    message: error.localizedDescription,
                                    preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: Constant.retry, style: .default) { [weak self] _ in
            self?.loadingIndicator.startAnimating()
            self?.viewModel.fetchHoldings()
        })
        alert.addAction(UIAlertAction(title: Constant.cancel, style: .cancel))
        present(alert, animated: true)
    }
}

extension HoldingsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.holdings.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: Constant.cellIdentifier, for: indexPath) as? HoldingCell else {
            return UITableViewCell()
        }
        
        let holding = viewModel.holdings[indexPath.row]
        cell.configure(with: holding)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        view.bringSubviewToFront(summaryView)
    }
}
