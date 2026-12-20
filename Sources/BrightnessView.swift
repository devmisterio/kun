import AppKit

/// Menüde bir ekranın satırı: üstte adı, altta güneş simgesi, kaydırıcı ve yüzde.
final class BrightnessView: NSView {
    enum State {
        case percent(Int)
        case message(String)
    }

    var onChange: ((Int) -> Void)?

    private let nameLabel = NSTextField(labelWithString: "")
    private let icon = NSImageView()
    private let slider = NSSlider(value: 0, minValue: 0, maxValue: 100, target: nil, action: nil)
    private let percentLabel = NSTextField(labelWithString: "")
    private let messageLabel = NSTextField(labelWithString: "")

    init(name: String) {
        super.init(frame: NSRect(x: 0, y: 0, width: 280, height: 52))

        nameLabel.stringValue = name
        nameLabel.font = .systemFont(ofSize: NSFont.smallSystemFontSize, weight: .medium)
        nameLabel.lineBreakMode = .byTruncatingTail
        nameLabel.frame = NSRect(x: 14, y: 33, width: 252, height: 15)

        icon.image = NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil)
        icon.contentTintColor = .secondaryLabelColor
        icon.frame = NSRect(x: 14, y: 8, width: 18, height: 18)

        slider.frame = NSRect(x: 40, y: 5, width: 180, height: 24)
        slider.isContinuous = true
        slider.target = self
        slider.action = #selector(sliderMoved)
        slider.setAccessibilityLabel(text("\(name) parlaklığı", "\(name) brightness"))

        percentLabel.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        percentLabel.alignment = .right
        percentLabel.frame = NSRect(x: 222, y: 9, width: 44, height: 17)

        messageLabel.textColor = .secondaryLabelColor
        messageLabel.frame = NSRect(x: 40, y: 9, width: 226, height: 17)

        [nameLabel, icon, slider, percentLabel, messageLabel].forEach(addSubview)
        show(.message(text("Okunuyor…", "Reading…")))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    func show(_ state: State) {
        var hasValue = false
        switch state {
        case .percent(let percent):
            hasValue = true
            slider.integerValue = percent
            percentLabel.stringValue = Language.percent(percent)
        case .message(let text):
            messageLabel.stringValue = text
        }
        slider.isHidden = !hasValue
        percentLabel.isHidden = !hasValue
        messageLabel.isHidden = hasValue
    }

    @objc private func sliderMoved() {
        let percent = Int(slider.doubleValue.rounded())
        percentLabel.stringValue = Language.percent(percent)
        onChange?(percent)
    }
}
