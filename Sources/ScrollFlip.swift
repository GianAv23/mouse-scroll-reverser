import CoreGraphics

// Trackpads (and the Magic Mouse) send continuous events; notched wheels do not.
func isWheelEvent(_ event: CGEvent) -> Bool {
    event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0
}

func reverseScroll(_ event: CGEvent) {
    let axes: [(line: CGEventField, fixed: CGEventField, point: CGEventField)] = [
        (.scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventPointDeltaAxis1),
        (.scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2, .scrollWheelEventPointDeltaAxis2),
    ]
    for axis in axes {
        // Setting the line delta makes macOS recalculate the other two,
        // so read all three first and write the line delta first.
        let line = event.getIntegerValueField(axis.line)
        let fixed = event.getDoubleValueField(axis.fixed)
        let point = event.getIntegerValueField(axis.point)
        event.setIntegerValueField(axis.line, value: -line)
        event.setDoubleValueField(axis.fixed, value: -fixed)
        event.setIntegerValueField(axis.point, value: -point)
    }
}
