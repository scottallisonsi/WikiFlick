import Foundation

enum VisitType: String, Codable, CaseIterable {
    case visited = "Visited"
    case lived = "Lived"
}

struct CityCard: Identifiable, Codable, Equatable {
    let id: UUID
    let cityName: String
    let country: String
    let countryCode: String
    let continent: Continent
    let latitude: Double
    let longitude: Double
    let collectDate: Date

    var visitType: VisitType
    var visitCount: Int
    var visitMonth: Int?
    var visitYear: Int?

    var flagEmoji: String {
        let base: UInt32 = 127397
        var emoji = ""
        for scalar in countryCode.uppercased().unicodeScalars {
            if let unicode = UnicodeScalar(base + scalar.value) {
                emoji.append(String(unicode))
            }
        }
        return emoji.isEmpty ? "🏳️" : emoji
    }

    var formattedVisitDate: String? {
        guard let year = visitYear else { return nil }
        guard let month = visitMonth else { return "\(year)" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        var components = DateComponents()
        components.month = month
        components.year = year
        guard let date = Calendar.current.date(from: components) else { return "\(year)" }
        return formatter.string(from: date)
    }

    static func == (lhs: CityCard, rhs: CityCard) -> Bool {
        lhs.id == rhs.id
    }
}
