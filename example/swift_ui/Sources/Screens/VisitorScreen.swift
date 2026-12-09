//
//  VisitorScreen.swift  — Screen 04
//  Full profile via Visitor.updateProfile(SalesIQVisitorProfile). Registration uses
//  plain registerVisitor + unregisterVisitor (iOS has no guest/id+info variants).
//

import SwiftUI
import Mobilisten

struct VisitorScreen: View {
    // iOS salutations are strings validated against the SDK's FormPrefix set.
    private let salutations = ["Mr", "Ms", "Mrs", "Dr", "Prof", "None"]

    @State private var salutation = "Mr"
    @State private var firstName = "Jordan"
    @State private var lastName = "Rivera"
    @State private var email = "jordan@acme.com"
    @State private var phone = ""
    @State private var userId = ""
    @State private var customInfo: [(key: String, value: String)] = [("plan", "Enterprise")]
    @State private var customAction = "promo_banner"
    @State private var openChatOnAction = false
    @State private var city = "San Francisco"
    @State private var countryCode = "US"
    @State private var latitude = "37.7749"
    @State private var longitude = "-122.4194"
    @State private var result: String?

    var body: some View {
        ScreenScaffold(title: "Visitor", subtitle: "Profile, custom info, and registration") {
            DTSection(title: "Profile") {
                Card {
                    HStack(spacing: 0) {
                        DTField(label: "First name", text: $firstName)
                        DTField(label: "Last name", text: $lastName)
                    }
                    Hairline()
                    ListRow(title: "Salutation", value: salutation, chevron: true, onTap: cycleSalutation)
                    Hairline()
                    DTField(label: "Email", text: $email, keyboard: .emailAddress, autocapitalization: .never)
                    Hairline()
                    DTField(label: "Phone", text: $phone, placeholder: "+1 (555) 000-0000", keyboard: .phonePad)
                    Hairline()
                    DTField(label: "User ID", text: $userId, placeholder: "Unique visitor identifier", autocapitalization: .never)
                }
            }

            DTSection(title: "Custom info") {
                Card {
                    ForEach(Array(customInfo.enumerated()), id: \.offset) { index, _ in
                        HStack(spacing: 0) {
                            DTField(label: index == 0 ? "Key" : "Key \(index + 1)",
                                    text: bindingForKey(index), placeholder: "e.g. plan", autocapitalization: .never)
                            DTField(label: index == 0 ? "Value" : "Value \(index + 1)",
                                    text: bindingForValue(index), placeholder: "e.g. Enterprise")
                            Button(action: { if customInfo.indices.contains(index) { customInfo.remove(at: index) } }) {
                                Image(systemName: AppIcon.close)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.dt.danger)
                                    .frame(width: 34, height: 44)
                            }
                            .accessibilityLabel("Remove field")
                        }
                        Hairline()
                    }
                    ListRow(title: "Add key / value", icon: AppIcon.plus, tint: .primary, titleTone: .brand, onTap: addRow)
                }
            }

            DTButton(title: "Update profile", action: updateProfile)
            HStack(spacing: 10) {
                DTButton(title: "Register visitor", variant: .secondary, action: registerVisitor)
                DTButton(title: "Unregister", variant: .secondary, action: unregisterVisitor)
            }

            DTSection(title: "Custom action", footer: "Trigger a tracking action configured in the SalesIQ portal.") {
                Card {
                    DTField(label: "Action name", text: $customAction, placeholder: "e.g. promo_banner", autocapitalization: .never)
                    Hairline()
                    SwitchRow(title: "Open chat window", isOn: $openChatOnAction)
                }
                DTButton(title: "Perform custom action", variant: .secondary, action: performCustomAction)
            }

            DTSection(title: "Location", footer: "Attach the visitor's location via Visitor.setLocation(SIQVisitorLocation).") {
                Card {
                    DTField(label: "City", text: $city, placeholder: "San Francisco")
                    Hairline()
                    DTField(label: "Country code", text: $countryCode, placeholder: "US", autocapitalization: .characters)
                    Hairline()
                    DTField(label: "Latitude", text: $latitude, placeholder: "37.7749", keyboard: .numbersAndPunctuation)
                    Hairline()
                    DTField(label: "Longitude", text: $longitude, placeholder: "-122.4194", keyboard: .numbersAndPunctuation)
                }
                DTButton(title: "Apply location", variant: .secondary, action: applyLocation)
                // A native app normally leaves the default platform; passing nil resets it.
                DTButton(title: "Reset reported platform", variant: .ghost, action: resetPlatform)
            }

            if let result { ResultBlock(label: "Last result", text: result) }
        }
        // Report the current screen name to the SDK for visitor tracking.
        .onAppear { ZohoSalesIQ.Tracking.setPageTitle("Visitor") }
    }

    // MARK: - Bindings for dynamic custom-info rows

    private func bindingForKey(_ index: Int) -> Binding<String> {
        Binding(get: { customInfo[index].key }, set: { customInfo[index].key = $0 })
    }
    private func bindingForValue(_ index: Int) -> Binding<String> {
        Binding(get: { customInfo[index].value }, set: { customInfo[index].value = $0 })
    }

    // MARK: - Actions

    private func cycleSalutation() {
        let currentIndex = salutations.firstIndex(of: salutation) ?? 0
        salutation = salutations[(currentIndex + 1) % salutations.count]
    }

    private func addRow() { customInfo.append(("", "")) }

    private func updateProfile() {
        let profile = SalesIQVisitorProfile()
        if salutation != "None" { profile.salutation = salutation }
        if !firstName.isEmpty { profile.firstName = firstName }
        if !lastName.isEmpty { profile.lastName = lastName }
        if !email.isEmpty { profile.emailID = email }
        if !userId.isEmpty { profile.userID = userId }
        if !phone.isEmpty {
            let contact = SIQVisitorContact()
            contact.number = phone
            profile.phone = contact
        }
        var info: [String: String] = [:]
        for row in customInfo where !row.key.trimmingCharacters(in: .whitespaces).isEmpty {
            info[row.key.trimmingCharacters(in: .whitespaces)] = row.value
        }
        if !info.isEmpty { profile.customInfo = info }

        // Push the full visitor profile (name, email, custom info) to the SDK.
        ZohoSalesIQ.Visitor.updateProfile(profile)
        // Prefill the question the visitor is greeted with in the next chat.
        ZohoSalesIQ.Visitor.setQuestion(firstName.isEmpty ? nil : "Hi, I'm \(firstName)")
        result = EventsStore.stringify([
            "salutation": salutation, "firstName": firstName, "lastName": lastName,
            "emailID": email, "userID": userId, "customInfo": info
        ])
        ToastCenter.shared.show("Profile updated", tone: .success)
    }

    /// Build a SIQVisitorLocation from the entered fields and attach it via Visitor.setLocation.
    private func applyLocation() {
        // Build a visitor location object; only set the fields the user provided.
        let location = SIQVisitorLocation()
        let cityValue = city.trimmingCharacters(in: .whitespaces)
        let countryValue = countryCode.trimmingCharacters(in: .whitespaces)
        if !cityValue.isEmpty { location.city = cityValue }
        if !countryValue.isEmpty { location.countryCode = countryValue }
        if let lat = Double(latitude.trimmingCharacters(in: .whitespaces)) { location.latitude = NSNumber(value: lat) }
        if let lon = Double(longitude.trimmingCharacters(in: .whitespaces)) { location.longitude = NSNumber(value: lon) }
        // Attach the location to the visitor so agents see where they are.
        ZohoSalesIQ.Visitor.setLocation(location)
        result = EventsStore.stringify(["city": cityValue, "countryCode": countryValue,
                                        "latitude": latitude, "longitude": longitude])
        ToastCenter.shared.show("Location applied", tone: .success)
    }

    /// setPlatform reports the running platform (used by cross-platform wrappers); nil resets to native.
    private func resetPlatform() {
        ZohoSalesIQ.setPlatform(platform: nil)
        ToastCenter.shared.show("Platform reset to native default", tone: .success)
    }

    private func registerVisitor() {
        let trimmed = userId.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            ToastCenter.shared.show("Add a user ID first", tone: .danger); return
        }
        // Register a known visitor by unique ID so their chats persist across sessions.
        ZohoSalesIQ.registerVisitor(trimmed) { success in
            result = "{\"registered\": \(success)}"
            ToastCenter.shared.show(success ? "Visitor registered" : "Registration failed",
                                    tone: success ? .success : .danger)
        }
    }

    private func unregisterVisitor() {
        // Clear the registered visitor, returning to an anonymous guest.
        ZohoSalesIQ.unregisterVisitor { success in
            result = "{\"unregistered\": \(success)}"
            ToastCenter.shared.show(success ? "Visitor unregistered" : "Unregister failed",
                                    tone: success ? .success : .danger)
        }
    }

    private func performCustomAction() {
        let name = customAction.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else {
            ToastCenter.shared.show("Enter an action name first", tone: .danger); return
        }
        // Fire a custom tracking action configured in the portal, optionally opening chat.
        ZohoSalesIQ.Visitor.performCustomAction(name, shouldOpenChatWindow: openChatOnAction)
        result = EventsStore.stringify(["performCustomAction": name, "openChatWindow": openChatOnAction])
        ToastCenter.shared.show("Action performed", tone: .success)
    }
}
