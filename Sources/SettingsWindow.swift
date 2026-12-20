import AppKit

/// Ayarlar: gösterge seçimi ve parlaklık tuşlarının izni.
final class SettingsWindow: NSWindow, NSWindowDelegate {
    private let onStyleChange: () -> Void
    private let onPermission: () -> Void
    private let statusLabel = NSTextField(wrappingLabelWithString: "")
    private let permissionButton = NSButton(title: "İzin ver…", target: nil, action: nil)
    private var styleButtons: [NSButton] = []
    private var permissionTimer: Timer?

    init(onStyleChange: @escaping () -> Void, onPermission: @escaping () -> Void) {
        self.onStyleChange = onStyleChange
        self.onPermission = onPermission
        super.init(contentRect: NSRect(x: 0, y: 0, width: 380, height: 300), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        title = "Kün Ayarları"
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

        let stack = NSStackView(views: [heading("Parlaklık göstergesi")] + styleButtons + [heading("Parlaklık tuşları"), statusLabel, permissionButton])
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
            ? "Açık. Tuşlar, farenin bulunduğu harici monitörü ayarlar."
            : "Kapalı. Kün'ün tuşları görebilmesi için macOS Giriş İzleme izni ister. Kün yalnız parlaklık tuşlarına bakar, hiçbir şey kaydetmez."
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
