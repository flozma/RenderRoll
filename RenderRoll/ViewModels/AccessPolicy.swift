import Foundation

final class AccessPolicy: ObservableObject {
    let freeRollLimit = 2

    var rollLimit: Int {
        freeRollLimit
    }
}
