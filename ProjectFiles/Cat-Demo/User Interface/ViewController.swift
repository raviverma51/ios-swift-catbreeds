// Copyright © 2021 Intuit, Inc. All rights reserved.
import UIKit

class ViewController: UIViewController {
    
    @IBOutlet var tableView: UITableView!
    let searchController = UISearchController(searchResultsController: nil)
    let activItyIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .black
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    let viewModel = ViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Cat Breeds"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        navigationItem.hidesSearchBarWhenScrolling = false
        view.addSubview(activItyIndicator)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        viewModel.catDataDelegate = self
        setupSearch()
        fetcCatBreeds()
    }
    
    private func fetcCatBreeds() {
        activItyIndicator.startAnimating()
        viewModel.getBreeds()
    }
    
    func setupSearch() {
        navigationItem.searchController = searchController
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Breeds"
    }
}

// MARK: -
// MARK: TableView Delegate Methods
extension ViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.filteredBreeds?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "catBreed") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "catBreed")
        
        if let breed = viewModel.filteredBreeds?[indexPath.row] {
            cell.textLabel?.text = breed.name
            cell.textLabel?.font = .boldSystemFont(ofSize: 20)
            cell.detailTextLabel?.text = breed.description
            cell.detailTextLabel?.numberOfLines = 0
            cell.detailTextLabel?.font = .systemFont(ofSize: 12)
            cell.accessoryType = .disclosureIndicator
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)  {
        guard let cat = viewModel.filteredBreeds?[indexPath.row],
              let catId = cat.id else {
            return
        }
        
        viewModel.getCatImage(breedId: catId)
    }
}

// MARK: -
// MARK: Cat Data Model Delegate Methods
extension ViewController: CatDataDelegate {
    func breedsChangedNotification() {
        DispatchQueue.main.async { [weak self] in
            self?.activItyIndicator.stopAnimating()
            self?.tableView.reloadData()
        }
    }
    
    func imageChangedNotification() {
        DispatchQueue.main.async { [weak self] in
            guard let row = self?.tableView.indexPathForSelectedRow?.row else {
                return
            }
            
            guard let cat = self?.viewModel.filteredBreeds?[row] else {
                return
            }
            let detailVC = CatDetailViewController()
            detailVC.catImageView.image = self?.viewModel.catImage
            detailVC.catBreed = cat
            self?.navigationController?.pushViewController(detailVC, animated: true)
        }
    }
    
    func showError(errorString: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            let alert = UIAlertController(title: "Error", message: errorString, preferredStyle: .alert)
            let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
            alert.addAction(okAction)
            
            self.present(alert, animated: true, completion: nil)
        }
    }
}

extension ViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let searchText = searchController.searchBar.text ?? ""
        viewModel.updateFilter(searchText: searchText)
        tableView.reloadData()
    }
}
