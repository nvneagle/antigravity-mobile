import SwiftUI
import Perception

/// Compatibility wrapper for iOS 26+ `GlassEffectContainer` that passes content through unchanged on iOS 18.
struct GlassEffectContainerCompat<Content: View>: View {
    let spacing: CGFloat?
    @ViewBuilder let content: () -> Content

    init(spacing: CGFloat? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }

    var body: some View {
        WithPerceptionTracking {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if let spacing {
                GlassEffectContainer(spacing: spacing) {
                    content()
                }
            } else {
                GlassEffectContainer {
                    content()
                }
            }
        } else {
            content()
        }
        #else
        content()
        #endif
            }
    }
}

extension View {
    /// Applies native Liquid Glass capsule styling on iOS 26+ and a frosted material capsule fallback on iOS 18.
    @ViewBuilder
    func mgyGlassCapsule(tint: Color? = nil, interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if let tint {
                self.glassEffect(
                    interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                    in: .capsule
                )
            } else {
                self.glassEffect(
                    interactive ? .regular.interactive() : .regular,
                    in: .capsule
                )
            }
        } else {
            mgyGlassCapsuleFallback(tint: tint)
        }
        #else
        mgyGlassCapsuleFallback(tint: tint)
        #endif
    }

    private func mgyGlassCapsuleFallback(tint: Color?) -> some View {
        self
            .background {
                ZStack {
                    Capsule().fill(.regularMaterial)
                    if let tint {
                        Capsule().fill(tint)
                    }
                }
            }
            .overlay {
                Capsule()
                    .strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5)
            }
            .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
    }

    /// Applies native Liquid Glass circle styling on iOS 26+ and a frosted material circle fallback on iOS 18.
    @ViewBuilder
    func mgyGlassCircle(tint: Color? = nil, interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if let tint {
                self.glassEffect(
                    interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                    in: .circle
                )
            } else {
                self.glassEffect(
                    interactive ? .regular.interactive() : .regular,
                    in: .circle
                )
            }
        } else {
            mgyGlassCircleFallback(tint: tint)
        }
        #else
        mgyGlassCircleFallback(tint: tint)
        #endif
    }

    private func mgyGlassCircleFallback(tint: Color?) -> some View {
        self
            .background {
                ZStack {
                    Circle().fill(.regularMaterial)
                    if let tint {
                        Circle().fill(tint)
                    }
                }
            }
            .overlay {
                Circle()
                    .strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5)
            }
            .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
    }

    /// Applies `.glass` / `.glassProminent` button style on iOS 26+ and capsule `.bordered` / `.borderedProminent` on iOS 18.
    @ViewBuilder
    func mgyGlassButtonStyle(prominent: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
            } else {
                self.buttonStyle(.glass)
            }
        } else {
            mgyGlassButtonStyleFallback(prominent: prominent)
        }
        #else
        mgyGlassButtonStyleFallback(prominent: prominent)
        #endif
    }

    @ViewBuilder
    private func mgyGlassButtonStyleFallback(prominent: Bool) -> some View {
        if prominent {
            self.buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
        } else {
            self.buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
        }
    }
}
