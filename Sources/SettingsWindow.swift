import AppKit

/// Ayarlar: gösterge seçimi ve parlaklık tuşlarının izni.
final class SettingsWindow: NSWindow, NSWindowDelegate {
    private let onStyleChange: () -> Void
    private let onPermission: () -> Void
    private let statusLabel = NSTextField(wrappingLabelWithString: "")
    private let permissionButton = NSButton(title: text("İzin ver…", "Allow…"), target: nil, action: nil)
    private var styleButtons: [NSButton] = []
    private var permissionTimer: Timer?

    init(onStyleChange: @escaping () -> Void, onPermission: @escaping () -> Void) {
        self.onStyleChange = onStyleChange
        self.onPermission = onPermission
        super.init(contentRect: NSRect(x: 0, y: 0, width: 380, height: 300), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        title = text("Kün Ayarları", "Kün Settings")
        isReleasedWhenClosed = false
        delegate = self

        styleButtons = IndicatorStyle.allCases.map { style in
            let button = NSButton(radioButtonWithTitle: style.title, target: self, action: #selector(styleChosen))
            button.state = style == .selected ? .on : .off
            return button
        }
        permissionButton.target = self
        permissionButton.action = #selector(permissionClicked)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.preferredMaxLayoutWidth = 332

        let stack = NSStackView(views: [heading(text("Parlaklık göstergesi", "Brightness indicator"))] + styleButtons + [heading(text("Parlaklık tuşları", "Brightness keys")), statusLabel, permissionButton])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        stack.setCustomSpacing(20, after: styleButtons.last!)
        stack.edgeInsets = NSEdgeInsets(top: 20, left: 24, bottom: 22, right: 24)
        stack.widthAnchor.constraint(equalToConstant: 380).isActive = true
        contentView = stack
        showPermission()
    }

    func open() {
        showPermission()
        if !isVisible { center() }
        NSApp.activate(ignoringOtherApps: true)
        makeKeyAndOrderFront(nil)
        guard permissionTimer == nil, !BrightnessKeys.isAllowed else { return }
        // İzin Sistem Ayarları'nda verilir; pencere açıkken sonucu izle.
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.showPermission() }
    }

    func windowWillClose(_ notification: Notification) { stopWatching() }

    override func cancelOperation(_ sender: Any?) { close() }  // Esc

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command, event.charactersIgnoringModifiers == "w" {
            close()
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    private func heading(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .boldSystemFont(ofSize: NSFont.systemFontSize)
        return label
    }

    private func stopWatching() {
        permissionTimer?.invalidate()
        permissionTimer = nil
    }

    private func showPermission() {
        let allowed = BrightnessKeys.isAllowed
        statusLabel.stringValue = allowed
            ? text("Açık. Tuşlar, farenin bulunduğu harici monitörü ayarlar.",
                   "On. The keys set the external monitor your pointer is on.")
            : text("Kapalı. Kün'ün tuşları görebilmesi için macOS Giriş İzleme izni ister. Kün yalnız parlaklık tuşlarına bakar, hiçbir şey kaydetmez.",
                   "Off. macOS asks for the Input Monitoring permission before Kün can see the keys. Kün looks only at the brightness keys and stores nothing.")
        permissionButton.isHidden = allowed
        if let stack = contentView { setContentSize(stack.fittingSize) }
        if allowed {
            stopWatching()
            onPermission()
        }
    }

    @objc private func styleChosen(_ sender: NSButton) {
        guard let index = styleButtons.firstIndex(of: sender) else { return }
        IndicatorStyle.selected = IndicatorStyle.allCases[index]
        onStyleChange()
    }

    @objc private func permissionClicked() {
        // İlk istekte macOS kendi penceresini açar; daha önce reddedildiyse yalnız ayar sayfası yardımcı olur.
        if !CGRequestListenEventAccess(),
           let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }
}
