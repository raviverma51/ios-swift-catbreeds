// Copyright © 2021 Intuit, Inc. All rights reserved.
import Foundation
import UIKit

/// Basic Delegate interface to send messages
protocol CatDataDelegate {
    func breedsChangedNotification()
    func imageChangedNotification()
    func showError(errorString: String)
}

/// View model
class ViewModel {
    var catDataDelegate: CatDataDelegate?
    
    var filteredBreeds: [CatBreed]?
    
    /// Array of cat breeds
    var catBreeds: [CatBreed]? {
        didSet {
            filteredBreeds = catBreeds
            catDataDelegate?.breedsChangedNotification()
        }
    }
    
    var error: Error? {
        didSet {
            catDataDelegate?.showError(errorString: error?.localizedDescription ?? "Service Unavailable")
        }
    }
    
    /// Image of the cat
    var catImage: UIImage? {
        didSet {
            self.catDataDelegate?.imageChangedNotification()
        }
    }
    
    /// Get the breeds
    func getBreeds() {
        Network.fetchCatBreeds { [weak self] (result) in
            switch result
            {
            case .success(let breeds):
                self?.catBreeds = breeds
                
            case .failure(let error):
                self?.error = error
            }
        }
    }
    
    func getCatImage(breedId: String) {
        Network.fetchCatImage(breedId: breedId) { [weak self] (result) in
            switch result
            {
            case .success(let image):
                self?.catImage = image
                
            case .failure(let error):
                self?.error = error
            }
        }
    }
    
    func updateFilter(searchText: String) {
        guard let catBreeds else { return }

        if searchText.isEmpty {
            filteredBreeds = catBreeds
        } else {
            filteredBreeds = catBreeds.filter {
                ($0.name ?? "").lowercased().contains(searchText.lowercased())
            }
        }
    }
}
