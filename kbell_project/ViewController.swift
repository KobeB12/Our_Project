//
//  ViewController.swift
//  kbell_project
//
//  Created by Kobe Bell on 11/24/26.
//

import UIKit
import Security

class ViewController: UIViewController, UITextFieldDelegate {

    // MARK: - Outlets

    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!


    // MARK: - View Did Load

    override func viewDidLoad() {
        super.viewDidLoad()

        // Hide password characters
        passwordTextField.isSecureTextEntry = true

        // Set keyboard types
        usernameTextField.autocapitalizationType = .none
        usernameTextField.autocorrectionType = .no

        // Let this screen respond to the keyboard's Return key
        usernameTextField.delegate = self
        passwordTextField.delegate = self
        usernameTextField.returnKeyType = .next
        passwordTextField.returnKeyType = .done
    }


    // MARK: - Show Keyboard Automatically
    // When the screen appears, put the cursor in Username so the keyboard pops up

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        usernameTextField.becomeFirstResponder()
    }


    // MARK: - Return Key
    // Username -> jumps to Password. Password -> closes the keyboard.

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            passwordTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }


    // MARK: - Sign Up Button

    @IBAction func signupButtonTapped(_ sender: UIButton) {

        guard let username = usernameTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              let password = passwordTextField.text,
              !username.isEmpty,
              !password.isEmpty else {

            showAlert(
                title: "Missing Information",
                message: "Please enter a username and password."
            )
            return
        }

        // Check if an account already exists
        let savedUsername = UserDefaults.standard.string(
            forKey: "savedUsername"
        )

        if savedUsername != nil {

            showAlert(
                title: "Account Exists",
                message: "An account has already been created."
            )
            return
        }

        // Save password securely
        if savePassword(password) {

            // Save username locally
            UserDefaults.standard.set(
                username,
                forKey: "savedUsername"
            )

            showAlert(
                title: "Account Created!",
                message: "Your account was created successfully."
            )

        } else {

            showAlert(
                title: "Error",
                message: "Unable to save your account. Please try again."
            )
        }
    }


    // MARK: - Login Button

    @IBAction func loginButtonTapped(_ sender: UIButton) {

        guard let username = usernameTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              let password = passwordTextField.text,
              !username.isEmpty,
              !password.isEmpty else {

            showAlert(
                title: "Missing Information",
                message: "Please enter your username and password."
            )
            return
        }

        // Retrieve saved account information
        let savedUsername = UserDefaults.standard.string(
            forKey: "savedUsername"
        )

        let savedPassword = getSavedPassword()

        // Check login information
        if username == savedUsername &&
            password == savedPassword {

            // Correct login: go to the Shop screen
            performSegue(withIdentifier: "goToShop", sender: self)

        } else {

            showAlert(
                title: "Login Failed",
                message: "Incorrect username or password."
            )
        }
    }


    // MARK: - Save Password Using Keychain

    func savePassword(_ password: String) -> Bool {

        let service = Bundle.main.bundleIdentifier ?? "LocalLogin"

        let account = "practiceAccount"

        guard let passwordData = password.data(using: .utf8) else {
            return false
        }

        let query: [String: Any] = [

            kSecClass as String: kSecClassGenericPassword,

            kSecAttrService as String: service,

            kSecAttrAccount as String: account,

            kSecValueData as String: passwordData
        ]

        // Remove previous password if one exists
        SecItemDelete(query as CFDictionary)

        // Save new password
        let status = SecItemAdd(
            query as CFDictionary,
            nil
        )

        return status == errSecSuccess
    }


    // MARK: - Retrieve Password From Keychain

    func getSavedPassword() -> String? {

        let service = Bundle.main.bundleIdentifier ?? "LocalLogin"

        let query: [String: Any] = [

            kSecClass as String: kSecClassGenericPassword,

            kSecAttrService as String: service,

            kSecAttrAccount as String: "practiceAccount",

            kSecReturnData as String: true,

            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?

        let status = SecItemCopyMatching(
            query as CFDictionary,
            &result
        )

        guard status == errSecSuccess,
              let passwordData = result as? Data else {
            return nil
        }

        return String(
            data: passwordData,
            encoding: .utf8
        )
    }


    // MARK: - Alert Messages

    func showAlert(title: String, message: String) {

        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )

        present(
            alert,
            animated: true,
            completion: nil
        )
    }


    // MARK: - Hide Keyboard
    // Tap anywhere on the screen to close the keyboard

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }

}
