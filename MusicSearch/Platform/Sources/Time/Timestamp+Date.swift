import Foundation
import SharedCommonDomain

extension Timestamp {
    init(date: Date) {
        self.init(secondsSince1970: date.timeIntervalSince1970)
    }

    var date: Date { Date(timeIntervalSince1970: secondsSince1970) }
}
