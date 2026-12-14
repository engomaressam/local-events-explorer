import Foundation
import FoundationModels

/// The structured tips the on-device model generates for a saved event.
@Generable
struct EventTip {

    @Guide(description: "Keep responses short: one sentence on what to wear to this event")
    let outfitSuggestion: String

    @Guide(description: "Suggest one useful item to bring, in a few words")
    let itemToBring: String

    @Guide(description: "Provide a short arrival recommendation: when to get there and why")
    let arrivalTip: String
}
