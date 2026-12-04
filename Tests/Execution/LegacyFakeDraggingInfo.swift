import AppKit

/// A minimal `NSDraggingInfo` conformance for testing drag-and-drop delegate methods directly,
/// without needing a real OS-level drag session (which only a genuine user gesture can produce).
/// Only `draggingPasteboard` carries real data; everything else is a plausible stub.
public final class LegacyFakeDraggingInfo: NSObject, NSDraggingInfo {
    public let draggingPasteboard: NSPasteboard

    public init(pasteboard: NSPasteboard) {
        self.draggingPasteboard = pasteboard
    }

    public var draggingDestinationWindow: NSWindow? { nil }
    public var draggingSourceOperationMask: NSDragOperation { .move }
    public var draggingLocation: NSPoint { .zero }
    public var draggedImageLocation: NSPoint { .zero }
    public var draggedImage: NSImage? { nil }
    public var draggingSource: Any? { nil }
    public var draggingSequenceNumber: Int { 0 }
    public var animatesToDestination: Bool {
        get { false }
        set {}
    }
    public var numberOfValidItemsForDrop: Int {
        get { 1 }
        set {}
    }
    public var draggingFormation: NSDraggingFormation {
        get { .none }
        set {}
    }

    public var springLoadingHighlight: NSSpringLoadingHighlight { .none }

    public func resetSpringLoading() {}

    public func slideDraggedImage(to screenPoint: NSPoint) {}

    override public func namesOfPromisedFilesDropped(atDestination dropDestination: URL) -> [String]? { nil }

    public func enumerateDraggingItems(
        options enumOpts: NSDraggingItemEnumerationOptions = [],
        for view: NSView?,
        classes classArray: [AnyClass],
        searchOptions: [NSPasteboard.ReadingOptionKey: Any] = [:],
        using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void
    ) {}
}
