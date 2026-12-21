import Foundation

/// A short message above the tab bar, optionally with Undo (design.md §5).
struct Toast: Equatable, Identifiable {
    let id = UUID()
    let message: String
    /// The draft Undo brings back.
    var undo: ConvertDraft?
    /// The draft Undo applies to. Once the draft differs, the toast goes away, so Undo can
    /// never discard a later edit.
    var draft: ConvertDraft?
    /// Undo then confirms that the earlier draft is back.
    var isDraftReplacement = false
}
