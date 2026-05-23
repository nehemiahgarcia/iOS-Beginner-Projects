import Foundation

extension Date {
    var steadyStartOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }

    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }

    func formattedShortDate() -> String {
        formatted(.dateTime.month(.abbreviated).day().year())
    }

    func formattedTime() -> String {
        formatted(.dateTime.hour().minute())
    }
}

extension String {
    var steadyDecodedList: [String] {
        split(separator: "|")
            .map { String($0) }
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

extension Array where Element == String {
    var steadyEncodedList: String {
        map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "|")
    }
}
