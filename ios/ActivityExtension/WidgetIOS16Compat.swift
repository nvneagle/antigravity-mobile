import SwiftUI
import WidgetKit

extension WidgetConfiguration {
    func contentMarginsDisabledCompat() -> some WidgetConfiguration {
        if #available(iOS 17.0, *) {
            return self.contentMarginsDisabled()
        } else {
            return self
        }
    }
}

extension View {
    @ViewBuilder
    func widgetContainerBackgroundCompat<V: View>(@ViewBuilder _ content: @escaping () -> V) -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget, content: content)
        } else {
            self.background(content())
        }
    }
}
