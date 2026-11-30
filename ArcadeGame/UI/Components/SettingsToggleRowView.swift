//
//  SettingsToggleRowView.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import UIKit

final class SettingsToggleRowView: UIView {
    init(
        title: String,
        symbol: String,
        tint: UIColor,
        isOn: Bool,
        onChange: @escaping (Bool) -> Void
    ) {
        super.init(frame: .zero)
        heightAnchor.constraint(equalToConstant: 56).isActive = true

        let iconBox = UIView()
        iconBox.backgroundColor = tint.withAlphaComponent(0.16)
        iconBox.layer.cornerRadius = 9
        iconBox.layer.cornerCurve = .continuous
        iconBox.translatesAutoresizingMaskIntoConstraints = false

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        let iconView = UIImageView(image: UIImage(systemName: symbol, withConfiguration: iconConfig))
        iconView.tintColor = tint
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBox.addSubview(iconView)

        let label = UILabel()
        label.text = title
        label.font = UIFont(name: MenuTheme.fontDemi, size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = MenuTheme.textPrimary

        let toggle = UISwitch()
        toggle.isOn = isOn
        toggle.onTintColor = MenuTheme.accentCyan
        toggle.addAction(UIAction { action in
            guard let sw = action.sender as? UISwitch else { return }
            onChange(sw.isOn)
        }, for: .valueChanged)

        let leftStack = UIStackView(arrangedSubviews: [iconBox, label])
        leftStack.axis = .horizontal
        leftStack.alignment = .center
        leftStack.spacing = 12

        let rowStack = UIStackView(arrangedSubviews: [leftStack, toggle])
        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.distribution = .equalSpacing
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rowStack)

        NSLayoutConstraint.activate([
            iconBox.widthAnchor.constraint(equalToConstant: 32),
            iconBox.heightAnchor.constraint(equalToConstant: 32),
            iconView.centerXAnchor.constraint(equalTo: iconBox.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBox.centerYAnchor),

            rowStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            rowStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            rowStack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { return nil }

    static func makeSeparator() -> UIView {
        let wrapper = UIView()
        wrapper.heightAnchor.constraint(equalToConstant: 1).isActive = true

        let line = UIView()
        line.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        line.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(line)

        NSLayoutConstraint.activate([
            line.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 58),
            line.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            line.centerYAnchor.constraint(equalTo: wrapper.centerYAnchor),
            line.heightAnchor.constraint(equalToConstant: 0.5)
        ])
        return wrapper
    }
}
