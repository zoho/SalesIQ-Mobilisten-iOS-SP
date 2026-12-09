//
//  NotificationViewController.swift
//  NotificationContent
//
//  The expanded view shown when a SalesIQ chat notification is long-pressed. The SDK's view
//  controller downloads and shows the photo or video; this subclass only changes its settings.
//  Link only MobilistenNotificationContent here, never the SDK itself.
//
//  An extension that also serves other SDKs keeps its own view controller and calls
//  MobilistenNotificationContentRenderer instead of subclassing.
//

import UIKit
import MobilistenNotificationContent

final class NotificationViewController: MobilistenNotificationContentViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // The download ring uses the sample's primary colour instead of the SDK's default blue.
        loaderTintColor = DT.Colors.primary
    }
}
