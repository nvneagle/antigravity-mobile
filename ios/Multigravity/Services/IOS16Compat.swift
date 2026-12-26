import AVFoundation
import SwiftUI

// MARK: - iOS 16.6 Compatibility Shims

/// Unambiguous View-only wrapper around `SwiftUI.ForEach` to prevent Xcode 16.4 from
/// probing `Charts.ChartContentBuilder` overloads when targeting iOS 16.6.
public func ViewForEach<Data: RandomAccessCollection, ID: Hashable, Content: View>(
    _ data: Data,
    id: KeyPath<Data.Element, ID>,
    @ViewBuilder content: @escaping (Data.Element) -> Content
) -> SwiftUI.ForEach<Data, ID, Content> {
    SwiftUI.ForEach(data, id: id, content: content)
}

public func ViewForEach<Data: RandomAccessCollection, Content: View>(
    _ data: Data,
    @ViewBuilder content: @escaping (Data.Element) -> Content
) -> SwiftUI.ForEach<Data, Data.Element.ID, Content> where Data.Element: Identifiable {
    SwiftUI.ForEach(data, content: content)
}

public func ViewForEach<Content: View>(
    _ data: Range<Int>,
    @ViewBuilder content: @escaping (Int) -> Content
) -> SwiftUI.ForEach<Range<Int>, Int, Content> {
    SwiftUI.ForEach(data, content: content)
}

public extension View {
    /// Drop-in iOS 16 replacement for iOS 17's two-argument `.onChange(of:initial:_:)`.
    @ViewBuilder
    func onChangeCompat<V: Equatable>(
        of value: V,
        initial: Bool = false,
        _ action: @escaping (_ oldValue: V, _ newValue: V) -> Void
    ) -> some View {
        if #available(iOS 17.0, *) {
            self.onChange(of: value, initial: initial, action)
        } else {
            self.modifier(OnChangeTwoArgCompatModifier(value: value, initial: initial, action: action))
        }
    }

    /// Drop-in iOS 16 replacement for iOS 17's zero-argument `.onChange(of:initial:_:)`.
    @ViewBuilder
    func onChangeCompat<V: Equatable>(
        of value: V,
        initial: Bool = false,
        _ action: @escaping () -> Void
    ) -> some View {
        if #available(iOS 17.0, *) {
            self.onChange(of: value, initial: initial, action)
        } else {
            self.modifier(OnChangeZeroArgCompatModifier(value: value, initial: initial, action: action))
        }
    }

    /// iOS 16 fallback for `.defaultScrollAnchor(_:)` (no-op on iOS 16; ScrollViewReader handles initial positioning).
    @ViewBuilder
    func defaultScrollAnchorCompat(_ anchor: UnitPoint?) -> some View {
        if #available(iOS 17.0, *) {
            self.defaultScrollAnchor(anchor)
        } else {
            self
        }
    }

    @ViewBuilder
    func scrollTargetLayoutCompat(isEnabled: Bool = true) -> some View {
        if #available(iOS 17.0, *) {
            self.scrollTargetLayout(isEnabled: isEnabled)
        } else {
            self
        }
    }

    @ViewBuilder
    func listSectionSpacingCompat(_ spacing: CGFloat) -> some View {
        if #available(iOS 17.0, *) {
            self.listSectionSpacing(spacing)
        } else {
            self
        }
    }

    @ViewBuilder
    func navigationDestinationCompat<V: Hashable, D: View>(
        item: Binding<V?>,
        @ViewBuilder destination: @escaping (V) -> D
    ) -> some View {
        if #available(iOS 17.0, *) {
            self.navigationDestination(item: item, destination: destination)
        } else {
            self.navigationDestination(isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { isPresented in if !isPresented { item.wrappedValue = nil } }
            )) {
                if let value = item.wrappedValue {
                    destination(value)
                }
            }
        }
    }
}

private struct OnChangeTwoArgCompatModifier<V: Equatable>: ViewModifier {
    let value: V
    let initial: Bool
    let action: (V, V) -> Void
    @State private var previousValue: V

    init(value: V, initial: Bool, action: @escaping (V, V) -> Void) {
        self.value = value
        self.initial = initial
        self.action = action
        _previousValue = State(initialValue: value)
    }

    func body(content: Content) -> some View {
        content
            .onAppear {
                if initial {
                    action(previousValue, value)
                }
            }
            .onChange(of: value) { newValue in
                let oldValue = previousValue
                previousValue = newValue
                action(oldValue, newValue)
            }
    }
}

private struct OnChangeZeroArgCompatModifier<V: Equatable>: ViewModifier {
    let value: V
    let initial: Bool
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .onAppear {
                if initial {
                    action()
                }
            }
            .onChange(of: value) { _ in
                action()
            }
    }
}

// MARK: - Animation Compat (iOS 17+ spring presets)

public extension Animation {
    static var snappyCompat: Animation {
        if #available(iOS 17.0, *) {
            return .snappy
        }
        return .spring(response: 0.3, dampingFraction: 0.85)
    }

    static func snappyCompat(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation {
        if #available(iOS 17.0, *) {
            return .snappy(duration: duration, extraBounce: extraBounce)
        }
        let damping = max(0.2, min(1.0, 0.85 - extraBounce))
        return .spring(response: max(0.08, duration), dampingFraction: damping)
    }

    static var smoothCompat: Animation {
        if #available(iOS 17.0, *) {
            return .smooth
        }
        return .spring(response: 0.4, dampingFraction: 1.0)
    }

    static func smoothCompat(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation {
        if #available(iOS 17.0, *) {
            return .smooth(duration: duration, extraBounce: extraBounce)
        }
        let damping = max(0.2, min(1.0, 1.0 - extraBounce))
        return .spring(response: max(0.08, duration), dampingFraction: damping)
    }

    static var bouncyCompat: Animation {
        if #available(iOS 17.0, *) {
            return .bouncy
        }
        return .spring(response: 0.4, dampingFraction: 0.7)
    }

    static func bouncyCompat(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation {
        if #available(iOS 17.0, *) {
            return .bouncy(duration: duration, extraBounce: extraBounce)
        }
        let damping = max(0.2, min(1.0, 0.7 - extraBounce))
        return .spring(response: max(0.08, duration), dampingFraction: damping)
    }

    static func springCompat(duration: TimeInterval = 0.5, bounce: Double = 0.0) -> Animation {
        if #available(iOS 17.0, *) {
            return .spring(duration: duration, bounce: bounce)
        }
        let damping = max(0.2, min(1.0, 1.0 - bounce))
        return .spring(response: max(0.08, duration), dampingFraction: damping)
    }
}

// MARK: - ContentUnavailableView Compat

public struct CompatContentUnavailableView<LabelView: View, DescriptionView: View, ActionsView: View>: View {
    private let label: LabelView
    private let description: DescriptionView
    private let actions: ActionsView

    public init(
        @ViewBuilder label: () -> LabelView,
        @ViewBuilder description: () -> DescriptionView = { EmptyView() },
        @ViewBuilder actions: () -> ActionsView = { EmptyView() }
    ) {
        self.label = label()
        self.description = description()
        self.actions = actions()
    }

    public var body: some View {
        if #available(iOS 17.0, *) {
            ContentUnavailableView {
                label
            } description: {
                description
            } actions: {
                actions
            }
        } else {
            VStack(spacing: 12) {
                label
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                description
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                actions
                    .padding(.top, 4)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

public extension CompatContentUnavailableView where LabelView == Label<Text, Image>, DescriptionView == AnyView, ActionsView == EmptyView {
    init(_ title: String, systemImage: String, description: Text? = nil) {
        self.init(
            label: { Label(title, systemImage: systemImage) },
            description: {
                description.map { AnyView($0) } ?? AnyView(EmptyView())
            },
            actions: { EmptyView() }
        )
    }
}

// MARK: - AVAudioApplication Compat (iOS 17+)

public enum AudioRecordPermissionCompat: Sendable, Equatable {
    case undetermined
    case denied
    case granted
}

public enum AudioApplicationCompat {
    public static var recordPermission: AudioRecordPermissionCompat {
        if #available(iOS 17.0, *) {
            switch AVAudioApplication.shared.recordPermission {
            case .granted: return .granted
            case .denied: return .denied
            case .undetermined: return .undetermined
            @unknown default: return .undetermined
            }
        } else {
            switch AVAudioSession.sharedInstance().recordPermission {
            case .granted: return .granted
            case .denied: return .denied
            case .undetermined: return .undetermined
            @unknown default: return .undetermined
            }
        }
    }

    public static var recordPermissionRawValue: Int {
        if #available(iOS 17.0, *) {
            return AVAudioApplication.shared.recordPermission.rawValue
        } else {
            return Int(AVAudioSession.sharedInstance().recordPermission.rawValue)
        }
    }

    public static var isInputMuted: Bool {
        if #available(iOS 17.0, *) {
            return AVAudioApplication.shared.isInputMuted
        } else {
            return false
        }
    }

    public static func requestRecordPermission(completionHandler: @escaping @Sendable (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission(completionHandler: completionHandler)
        } else {
            AVAudioSession.sharedInstance().requestRecordPermission(completionHandler)
        }
    }
}
