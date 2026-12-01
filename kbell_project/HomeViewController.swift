//
//  HomeViewController.swift
//  kbell_project
//
//  Created by Shanti Valerio on 11/30/26.
//

import UIKit

// MARK: - Product

struct Product {
    let name: String
    let price: Double
}


// MARK: - Cart (shared by the Shop and Checkout screens)

class Cart {

    static let shared = Cart()

    var items: [Product] = []

    var total: Double {
        var sum = 0.0
        for item in items {
            sum += item.price
        }
        return sum
    }

    func clear() {
        items.removeAll()
    }
}


// MARK: - Shop Screen

class HomeViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet weak var cartLabel: UILabel!


    // MARK: - Products
    // The order here must match the ADD button tags (0-5) in the storyboard

    let products = [
        Product(name: "Block Logo Hoodie", price: 65),     // tag 0
        Product(name: "No Days Off Tee", price: 30),       // tag 1
        Product(name: "Utility Cargo Pants", price: 55),   // tag 2
        Product(name: "SA High-Top Sneakers", price: 90),  // tag 3
        Product(name: "SA Snapback Cap", price: 25),       // tag 4
        Product(name: "Varsity Jacket", price: 85)         // tag 5
    ]


    // MARK: - View Will Appear
    // Runs every time this screen shows, including after coming back from checkout

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateCartLabel()
    }


    // MARK: - ADD Buttons
    // Connect ALL six ADD buttons to this one action

    @IBAction func addButtonTapped(_ sender: UIButton) {

        guard sender.tag >= 0, sender.tag < products.count else {
            return
        }

        let product = products[sender.tag]
        Cart.shared.items.append(product)
        updateCartLabel()
    }


    // MARK: - Log Out Button

    @IBAction func logoutButtonTapped(_ sender: UIButton) {

        // Clear the shopping cart
        Cart.shared.clear()

        // Return to the Login screen
        if let navigationController = self.navigationController {
            navigationController.popToRootViewController(animated: true)
        } else {
            dismiss(animated: true, completion: nil)
        }
    }
    
    
    
    // MARK: - Checkout Button

    @IBAction func checkoutButtonTapped(_ sender: UIButton) {

        if Cart.shared.items.isEmpty {

            showAlert(
                title: "Cart is Empty",
                message: "Add at least one item before checking out."
            )
            return
        }

        performSegue(withIdentifier: "goToCheckout", sender: self)
    }


    // MARK: - Helpers

    func updateCartLabel() {

        let count = Cart.shared.items.count
        let total = String(format: "$%.2f", Cart.shared.total)

        cartLabel.text = "Cart: \(count) item(s) - \(total)"
    }

    func showAlert(title: String, message: String) {

        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true, completion: nil)
    }
}

