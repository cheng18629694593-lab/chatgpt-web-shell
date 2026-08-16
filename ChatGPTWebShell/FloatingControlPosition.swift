import SwiftUI

struct FloatingControlPosition: Equatable {
    static let controlDiameter: CGFloat = 52
    static let horizontalInset: CGFloat = 12
    static let verticalInset: CGFloat = 8

    var x: CGFloat = 0
    var y: CGFloat = 0

    func applying(translation: CGSize) -> FloatingControlPosition {
        FloatingControlPosition(x: x + translation.width, y: y + translation.height)
    }

    func clamped(in containerSize: CGSize) -> FloatingControlPosition {
        let minimumX = -max(containerSize.width - Self.controlDiameter - (Self.horizontalInset * 2), 0)
        let maximumY = max(containerSize.height - Self.controlDiameter - (Self.verticalInset * 2), 0)

        return FloatingControlPosition(
            x: min(max(x, minimumX), 0),
            y: min(max(y, 0), maximumY)
        )
    }
}
