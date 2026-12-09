//
//  VisitorViewController.swift  — Screen 04
//  Full profile via Visitor.updateProfile(SalesIQVisitorProfile). Registration uses
//  plain registerVisitor + unregisterVisitor.
//

import UIKit
import Mobilisten

final class VisitorViewController: ScaffoldViewController {

    private let salutations = ["Mr", "Ms", "Mrs", "Dr", "Prof", "None"]
    private var salutation = "Mr"

    private let firstName = FieldView(label: "First name", text: "Jordan")
    private let lastName = FieldView(label: "Last name", text: "Rivera")
    private let email = FieldView(label: "Email", text: "jordan@acme.com", keyboard: .emailAddress, autocapitalization: .none)
    private let phoneCode = FieldView(label: "Country code", placeholder: "+1", keyboard: .phonePad)
    private let phone = FieldView(label: "Phone", placeholder: "(555) 000-0000", keyboard: .phonePad)
    private let userId = FieldView(label: "User ID", placeholder: "Unique visitor identifier", autocapitalization: .none)
    private let salutationRow = ListRowView(title: "Salutation", value: "Mr", chevron: true)

    private let customInfoCard = CardView()
    private var customFields: [(FieldView, FieldView)] = []
    private var customInfo: [(key: String, value: String)] = []
    private let customActionField = FieldView(label: "Action name", text: "promo_banner", autocapitalization: .none)
    private var openChatOnAction = false

    private let cityField = FieldView(label: "City", placeholder: "San Francisco")
    private let countryCodeField = FieldView(label: "Country code", placeholder: "US", autocapitalization: .none)
    private let latitudeField = FieldView(label: "Latitude", placeholder: "37.7749", keyboard: .decimalPad)
    private let longitudeField = FieldView(label: "Longitude", placeholder: "-122.4194", keyboard: .decimalPad)

    private let resultBlock = ResultBlockView(label: "Last result")

    init() { super.init(title: "Visitor", subtitle: "Profile, custom info, and registration") }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()

        let profile = CardView()
        let nameRow = UIStackView(arrangedSubviews: [firstName, lastName])
        nameRow.axis = .horizontal
        nameRow.distribution = .fillEqually
        profile.addRow(nameRow)
        let salControl = UIControl()
        salControl.translatesAutoresizingMaskIntoConstraints = false
        salControl.addSubview(salutationRow)
        salutationRow.isUserInteractionEnabled = false
        NSLayoutConstraint.activate([
            salutationRow.topAnchor.constraint(equalTo: salControl.topAnchor),
            salutationRow.bottomAnchor.constraint(equalTo: salControl.bottomAnchor),
            salutationRow.leadingAnchor.constraint(equalTo: salControl.leadingAnchor),
            salutationRow.trailingAnchor.constraint(equalTo: salControl.trailingAnchor),
        ])
        salControl.addAction(UIAction { [weak self] _ in self?.cycleSalutation() }, for: .touchUpInside)
        profile.addRow(salControl)
        profile.addRow(email)
        profile.addRow(phoneCode)
        profile.addRow(phone)
        profile.addRow(userId)
        addSection("Profile", profile)

        customInfo = [(key: "plan", value: "Enterprise")]
        rebuildCustomInfo()
        addSection("Custom info", customInfoCard)

        add(DTButton(title: "Update profile") { [weak self] in self?.updateProfile() })
        let reg = DTButton(title: "Register visitor", variant: .secondary) { [weak self] in self?.registerVisitor() }
        let unreg = DTButton(title: "Unregister", variant: .secondary) { [weak self] in self?.unregisterVisitor() }
        let row = UIStackView(arrangedSubviews: [reg, unreg])
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        add(row)

        let action = CardView()
        action.addRow(customActionField)
        action.addRow(SwitchRowView(title: "Open chat window", isOn: false) { [weak self] in self?.openChatOnAction = $0 })
        addSection("Custom action", footer: "Trigger a tracking action configured in the SalesIQ portal.", action)
        add(DTButton(title: "Perform custom action", variant: .secondary) { [weak self] in self?.performCustomAction() })

        let location = CardView()
        location.addRow(cityField)
        location.addRow(countryCodeField)
        location.addRow(latitudeField)
        location.addRow(longitudeField)
        addSection("Location", footer: "Attach the visitor's location via Visitor.setLocation(SIQVisitorLocation).", location)
        add(DTButton(title: "Apply location", variant: .secondary) { [weak self] in self?.applyLocation() })

        // setPlatform reports the running platform to SalesIQ (used by cross-platform wrappers).
        // A native app normally leaves the default ("iOS"); passing nil resets to that default.
        add(DTButton(title: "Reset reported platform", variant: .ghost) {
            // Reset the reported platform to the native default (iOS / macOS).
            ZohoSalesIQ.setPlatform(platform: nil)
            Toast.show("Platform reset to native default", tone: .success)
        })

        resultBlock.isHidden = true
        add(resultBlock)
    }

    private func applyLocation() {
        // Build a visitor location object; only set the fields the user provided.
        let location = SIQVisitorLocation()
        let city = cityField.value.trimmingCharacters(in: .whitespaces)
        let country = countryCodeField.value.trimmingCharacters(in: .whitespaces)
        if !city.isEmpty { location.city = city }
        if !country.isEmpty { location.countryCode = country }
        if let lat = Double(latitudeField.value.trimmingCharacters(in: .whitespaces)) { location.latitude = NSNumber(value: lat) }
        if let lon = Double(longitudeField.value.trimmingCharacters(in: .whitespaces)) { location.longitude = NSNumber(value: lon) }
        // Attach the location to the visitor so agents see where they are.
        ZohoSalesIQ.Visitor.setLocation(location)
        showResult(EventsStore.stringify(["city": city, "countryCode": country,
                                          "latitude": latitudeField.value, "longitude": longitudeField.value]))
        Toast.show("Location applied", tone: .success)
    }

    private func performCustomAction() {
        let name = customActionField.value.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { Toast.show("Enter an action name first", tone: .danger); return }
        // Fire a portal-configured tracking action for this visitor, optionally opening chat.
        ZohoSalesIQ.Visitor.performCustomAction(name, shouldOpenChatWindow: openChatOnAction)
        resultBlock.setText("{\"performCustomAction\": \"\(name)\", \"openChatWindow\": \(openChatOnAction)}")
        resultBlock.isHidden = false
        Toast.show("Action performed", tone: .success)
    }

    /// Reads the live field views back into the model before an add/remove rebuild.
    private func captureCustomInfo() {
        for (i, pair) in customFields.enumerated() where i < customInfo.count {
            customInfo[i] = (key: pair.0.value, value: pair.1.value)
        }
    }

    private func addCustomRow() {
        captureCustomInfo()
        customInfo.append((key: "", value: ""))
        rebuildCustomInfo()
    }

    private func removeCustomRow(_ index: Int) {
        captureCustomInfo()
        guard customInfo.indices.contains(index) else { return }
        customInfo.remove(at: index)
        rebuildCustomInfo()
    }

    /// Rebuilds the custom-info card (key/value rows + per-row remove, then the add row).
    private func rebuildCustomInfo() {
        customInfoCard.clearRows()
        customFields.removeAll()
        for (index, entry) in customInfo.enumerated() {
            let keyField = FieldView(label: index == 0 ? "Key" : "Key \(index + 1)", text: entry.key, placeholder: "e.g. plan", autocapitalization: .none)
            let valueField = FieldView(label: index == 0 ? "Value" : "Value \(index + 1)", text: entry.value, placeholder: "e.g. Enterprise")
            customFields.append((keyField, valueField))

            let fields = UIStackView(arrangedSubviews: [keyField, valueField])
            fields.axis = .horizontal
            fields.distribution = .fillEqually

            let removeBtn = UIButton(type: .system)
            var config = UIButton.Configuration.plain()
            config.image = UIImage(systemName: AppIcon.close)
            config.baseForegroundColor = DT.Colors.danger
            config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
            removeBtn.configuration = config
            removeBtn.accessibilityLabel = "Remove field"
            removeBtn.setContentHuggingPriority(.required, for: .horizontal)
            removeBtn.addAction(UIAction { [weak self] _ in self?.removeCustomRow(index) }, for: .touchUpInside)

            let row = UIStackView(arrangedSubviews: [fields, removeBtn])
            row.axis = .horizontal
            row.alignment = .center
            customInfoCard.addRow(row)
        }
        customInfoCard.addRow(ListRowView(title: "Add key / value", icon: AppIcon.plus, tint: .primary, titleTone: .brand) { [weak self] in self?.addCustomRow() })
    }

    private func cycleSalutation() {
        let index = salutations.firstIndex(of: salutation) ?? 0
        salutation = salutations[(index + 1) % salutations.count]
        salutationRow.setValue(salutation)
        Toast.show("Salutation: \(salutation)")
    }

    private func updateProfile() {
        // Build the visitor profile object the SDK will send to your SalesIQ portal.
        let profile = SalesIQVisitorProfile()
        if salutation != "None" { profile.salutation = salutation }
        if !firstName.value.isEmpty { profile.firstName = firstName.value }
        if !lastName.value.isEmpty { profile.lastName = lastName.value }
        if !email.value.isEmpty { profile.emailID = email.value }
        if !userId.value.isEmpty { profile.userID = userId.value }
        if !phone.value.isEmpty || !phoneCode.value.isEmpty {
            // Phone numbers are wrapped in an SDK contact object: dialing code + number.
            let contact = SIQVisitorContact()
            if !phoneCode.value.isEmpty { contact.code = phoneCode.value }
            if !phone.value.isEmpty { contact.number = phone.value }
            profile.phone = contact
        }
        var info: [String: String] = [:]
        for (keyField, valueField) in customFields where !keyField.value.trimmingCharacters(in: .whitespaces).isEmpty {
            info[keyField.value.trimmingCharacters(in: .whitespaces)] = valueField.value
        }
        if !info.isEmpty { profile.customInfo = info }

        // Send the assembled profile to SalesIQ so agents see this visitor's details.
        ZohoSalesIQ.Visitor.updateProfile(profile)
        // Prefill the greeting question for the next chat.
        ZohoSalesIQ.Visitor.setQuestion(firstName.value.isEmpty ? nil : "Hi, I'm \(firstName.value)")
        showResult(EventsStore.stringify([
            "salutation": salutation, "firstName": firstName.value, "lastName": lastName.value,
            "emailID": email.value, "userID": userId.value, "customInfo": info,
        ]))
        Toast.show("Profile updated", tone: .success)
    }

    private func registerVisitor() {
        let trimmed = userId.value.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { Toast.show("Add a user ID first", tone: .danger); return }
        // Identify the visitor to SalesIQ with your own unique user ID.
        ZohoSalesIQ.registerVisitor(trimmed) { [weak self] success in
            self?.showResult("{\"registered\": \(success)}")
            Toast.show(success ? "Visitor registered" : "Registration failed", tone: success ? .success : .danger)
        }
    }

    private func unregisterVisitor() {
        // Clear the identified visitor, returning them to an anonymous state.
        ZohoSalesIQ.unregisterVisitor { [weak self] success in
            self?.showResult("{\"unregistered\": \(success)}")
            Toast.show(success ? "Visitor unregistered" : "Unregister failed", tone: success ? .success : .danger)
        }
    }

    private func showResult(_ text: String) {
        resultBlock.setText(text)
        resultBlock.isHidden = false
    }
}
