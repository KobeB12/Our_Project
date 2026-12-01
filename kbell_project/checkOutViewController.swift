//
//  checkOutViewController.swift
//  kbell_project
//
//  Created by Shanti Valerio on 11/30/26.
//



import UIKit

class CheckOutViewController: UIViewController, UITextFieldDelegate {

    // MARK: - Outlets

    @IBOutlet weak var orderLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var addressTextField: UITextField!
    @IBOutlet weak var cardTextField: UITextField!

    let taxRate = 0.0825   // Texas sales tax

    // MARK: - View Did Load

    override func viewDidLoad() {
        super.viewDidLoad()

        // Card number: number keyboard only
        cardTextField.keyboardType = .numberPad

        // Set card text field delegate
        cardTextField.delegate = self

        // Allow multiple lines for order details and totals
        orderLabel.numberOfLines = 0
        totalLabel.numberOfLines = 0

        showOrder()
    }

    // MARK: - Card Number: Digits Only, Maximum 16

    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {

        guard textField == cardTextField else {
            return true
        }

        // Allow deleting characters
        if string.isEmpty {
            return true
        }

        // Allow only numbers 0-9
        let numbersOnly = CharacterSet(charactersIn: "0123456789")

        guard string.unicodeScalars.allSatisfy({
            numbersOnly.contains($0)
        }) else {
            return false
        }

        let currentText = textField.text ?? ""

        guard let textRange = Range(range, in: currentText) else {
            return false
        }

        let updatedText = currentText.replacingCharacters(
            in: textRange,
            with: string
        )

        // Maximum of 16 digits
        return updatedText.count <= 16
    }

    // MARK: - Show Order Summary

    func showOrder() {

        var lines = ""

        for item in Cart.shared.items {
            lines += item.name + "   " +
                String(format: "$%.2f", item.price) + "\n"
        }

        // Display product names and individual prices
        orderLabel.text = lines

        // Calculate subtotal, tax, and total
        let subtotal = Cart.shared.total
        let tax = subtotal * taxRate
        let total = subtotal + tax

        // Display all order totals with labels
        totalLabel.numberOfLines = 0
        totalLabel.text = String(
            format: "Subtotal: $%.2f\nTax (8.25%%): $%.2f\nTotal: $%.2f",
            subtotal,
            tax,
            total
        )
    }

    // MARK: - Place Order Button

    @IBAction func placeOrderButtonTapped(_ sender: UIButton) {

        let name = nameTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let address = addressTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let card = cardTextField.text ?? ""

        // Check if cart is empty
        if Cart.shared.items.isEmpty {
            showAlert(
                title: "Cart is Empty",
                message: "Go back and add an item first."
            )
            return
        }

        // Check name and address
        if name.isEmpty || address.isEmpty {
            showAlert(
                title: "Missing Information",
                message: "Please enter your name and shipping address."
            )
            return
        }

        // Check card number: exactly 16 digits
        let numbersOnly = CharacterSet(charactersIn: "0123456789")

        if card.count != 16 ||
            !card.unicodeScalars.allSatisfy({
                numbersOnly.contains($0)
            }) {

            showAlert(
                title: "Invalid Card",
                message: "Card number must be exactly 16 digits."
            )
            return
        }

        // Calculate final total
        let total = String(
            format: "$%.2f",
            Cart.shared.total * (1 + taxRate)
        )

        // Clear cart
        Cart.shared.clear()

        // Order confirmation
        let alert = UIAlertController(
            title: "Order Placed!",
            message: "Thanks, \(name)! Your total was \(total).",
            preferredStyle: .alert
        )

        // Back to Shop button
        alert.addAction(
            UIAlertAction(title: "Back to Shop", style: .default) { _ in
                self.goBackToShop()
            }
        )

        present(alert, animated: true, completion: nil)
    }

    // MARK: - Helpers

    func goBackToShop() {

        if let nav = navigationController {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true, completion: nil)
        }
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

    // MARK: - Hide Keyboard

    override func touchesBegan(
        _ touches: Set<UITouch>,
        with event: UIEvent?
    ) {
        view.endEditing(true)
    }
}

