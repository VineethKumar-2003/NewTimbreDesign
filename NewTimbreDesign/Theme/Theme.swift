//
//  Theme.swift
//  Timbre
//
//  Created by Vineeth Kumar on 14/02/26.
//  Copyright © 2026 Unity Internet Private Limited. All rights reserved.
//

import SwiftUI

// MARK: - Theme Colors

public struct ThemeColors {
    public let backgroundPrimary: Color
    public let surfacePrimary: Color
    public let surfaceElevated: Color
    public let surfaceStroke: Color
    public let accentPrimary: Color

    /// Legacy
    public var background: Color { backgroundPrimary }
    public var card: Color { surfacePrimary }
    public var stroke: Color { surfaceStroke }

    public init(
        backgroundPrimary: Color,
        surfacePrimary: Color,
        surfaceElevated: Color,
        surfaceStroke: Color,
        accentPrimary: Color
    ) {
        self.backgroundPrimary = backgroundPrimary
        self.surfacePrimary = surfacePrimary
        self.surfaceElevated = surfaceElevated
        self.surfaceStroke = surfaceStroke
        self.accentPrimary = accentPrimary
    }
}

// MARK: - App Theme

public enum AppTheme {
    public enum Light {
        public static let backgroundPrimary = Color(red: 245 / 255, green: 245 / 255, blue: 247 / 255)
        public static let surfacePrimary = Color.white
        public static let surfaceElevated = Color.white
        public static let surfaceStroke = Color.black.opacity(0.05)
        public static let accentPrimary = Color(red: 179 / 255, green: 50 / 255, blue: 50 / 255) // #B33232
    }

    public enum Dark {
        public static let backgroundPrimary = Color(red: 17 / 255, green: 17 / 255, blue: 17 / 255)
        public static let surfacePrimary = Color(red: 30 / 255, green: 30 / 255, blue: 30 / 255)
        public static let surfaceElevated = Color(red: 42 / 255, green: 42 / 255, blue: 42 / 255)
        public static let surfaceStroke = Color.white.opacity(0.07)
        public static let accentPrimary = Color(red: 179 / 255, green: 50 / 255, blue: 50 / 255) // #B33232
    }
}

// MARK: - Theme Manager

public enum ThemeManager {
    public static func colors(for scheme: ColorScheme) -> ThemeColors {
        switch scheme {
        case .light:
            return ThemeColors(
                backgroundPrimary: AppTheme.Light.backgroundPrimary,
                surfacePrimary: AppTheme.Light.surfacePrimary,
                surfaceElevated: AppTheme.Light.surfaceElevated,
                surfaceStroke: AppTheme.Light.surfaceStroke,
                accentPrimary: AppTheme.Light.accentPrimary
            )
        case .dark:
            return ThemeColors(
                backgroundPrimary: AppTheme.Dark.backgroundPrimary,
                surfacePrimary: AppTheme.Dark.surfacePrimary,
                surfaceElevated: AppTheme.Dark.surfaceElevated,
                surfaceStroke: AppTheme.Dark.surfaceStroke,
                accentPrimary: AppTheme.Dark.accentPrimary
            )
        @unknown default:
            return ThemeColors(
                backgroundPrimary: AppTheme.Light.backgroundPrimary,
                surfacePrimary: AppTheme.Light.surfacePrimary,
                surfaceElevated: AppTheme.Light.surfaceElevated,
                surfaceStroke: AppTheme.Light.surfaceStroke,
                accentPrimary: AppTheme.Light.accentPrimary
            )
        }
    }
}

// MARK: - Global Theme Modifier

public struct GlobalThemeModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    public func body(content: Content) -> some View {
        let theme = ThemeManager.colors(for: colorScheme)
        content
            .background(theme.backgroundPrimary)
            .ignoresSafeArea()
    }
}

// MARK: - Theme Card Background

public struct ThemeCardBackground: View {
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    public init(cornerRadius: CGFloat = 12) {
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        let theme = ThemeManager.colors(for: colorScheme)
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(theme.surfacePrimary)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(theme.surfaceStroke, lineWidth: 1)
            )
    }
}

// MARK: - Theme Elevated Surface Background

public struct ThemeElevatedSurfaceBackground: View {
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    public init(cornerRadius: CGFloat = 12) {
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        let theme = ThemeManager.colors(for: colorScheme)
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(theme.surfaceElevated)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(theme.surfaceStroke, lineWidth: 1)
            )
    }
}

// MARK: - View Extension

public extension View {
    func globalTheme() -> some View {
        modifier(GlobalThemeModifier())
    }
}
