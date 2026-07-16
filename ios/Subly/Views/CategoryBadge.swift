//
//  CategoryBadge.swift
//  Subly
//

import SwiftUI

/// A rounded square icon badge tinted with a subscription's color.
struct CategoryBadge: View {
    let symbol: String
    let color: Color
    var size: CGFloat = 46

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(color.opacity(0.18))
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                    .stroke(color.opacity(0.35), lineWidth: 1)
            }
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(color)
            }
            .frame(width: size, height: size)
    }
}
