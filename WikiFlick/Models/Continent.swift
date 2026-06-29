import SwiftUI

enum Continent: String, Codable, CaseIterable {
    case northAmerica = "North America"
    case southAmerica = "South America"
    case europe = "Europe"
    case africa = "Africa"
    case asia = "Asia"
    case oceania = "Oceania"
    case antarctica = "Antarctica"

    var colors: [Color] {
        switch self {
        case .northAmerica: return [Color(red: 0.15, green: 0.35, blue: 0.75), Color(red: 0.35, green: 0.55, blue: 0.95)]
        case .southAmerica: return [Color(red: 0.08, green: 0.55, blue: 0.45), Color(red: 0.25, green: 0.75, blue: 0.55)]
        case .europe: return [Color(red: 0.35, green: 0.18, blue: 0.65), Color(red: 0.55, green: 0.38, blue: 0.85)]
        case .africa: return [Color(red: 0.78, green: 0.45, blue: 0.08), Color(red: 0.95, green: 0.65, blue: 0.25)]
        case .asia: return [Color(red: 0.75, green: 0.15, blue: 0.25), Color(red: 0.95, green: 0.35, blue: 0.45)]
        case .oceania: return [Color(red: 0.08, green: 0.55, blue: 0.65), Color(red: 0.25, green: 0.75, blue: 0.85)]
        case .antarctica: return [Color(red: 0.65, green: 0.75, blue: 0.85), Color(red: 0.85, green: 0.9, blue: 0.95)]
        }
    }

    var icon: String {
        switch self {
        case .northAmerica: return "🌎"
        case .southAmerica: return "🌎"
        case .europe: return "🌍"
        case .africa: return "🌍"
        case .asia: return "🌏"
        case .oceania: return "🌏"
        case .antarctica: return "🧊"
        }
    }

    static func from(countryCode: String) -> Continent {
        countryToContinent[countryCode.uppercased()] ?? .asia
    }

    // swiftlint:disable line_length
    private static let countryToContinent: [String: Continent] = [
        // North America & Caribbean
        "US": .northAmerica, "CA": .northAmerica, "MX": .northAmerica,
        "GT": .northAmerica, "BZ": .northAmerica, "HN": .northAmerica,
        "SV": .northAmerica, "NI": .northAmerica, "CR": .northAmerica,
        "PA": .northAmerica, "CU": .northAmerica, "JM": .northAmerica,
        "HT": .northAmerica, "DO": .northAmerica, "TT": .northAmerica,
        "BS": .northAmerica, "BB": .northAmerica, "AG": .northAmerica,
        "DM": .northAmerica, "GD": .northAmerica, "KN": .northAmerica,
        "LC": .northAmerica, "VC": .northAmerica, "PR": .northAmerica,

        // South America
        "BR": .southAmerica, "AR": .southAmerica, "CL": .southAmerica,
        "CO": .southAmerica, "PE": .southAmerica, "VE": .southAmerica,
        "EC": .southAmerica, "BO": .southAmerica, "PY": .southAmerica,
        "UY": .southAmerica, "GY": .southAmerica, "SR": .southAmerica,
        "GF": .southAmerica,

        // Europe
        "GB": .europe, "FR": .europe, "DE": .europe, "IT": .europe,
        "ES": .europe, "PT": .europe, "NL": .europe, "BE": .europe,
        "CH": .europe, "AT": .europe, "SE": .europe, "NO": .europe,
        "DK": .europe, "FI": .europe, "IE": .europe, "PL": .europe,
        "CZ": .europe, "SK": .europe, "HU": .europe, "RO": .europe,
        "BG": .europe, "HR": .europe, "SI": .europe, "RS": .europe,
        "BA": .europe, "ME": .europe, "MK": .europe, "AL": .europe,
        "GR": .europe, "LT": .europe, "LV": .europe, "EE": .europe,
        "IS": .europe, "LU": .europe, "MT": .europe, "CY": .europe,
        "MD": .europe, "UA": .europe, "BY": .europe, "XK": .europe,
        "MC": .europe, "AD": .europe, "SM": .europe, "VA": .europe,
        "LI": .europe,

        // Africa
        "ZA": .africa, "NG": .africa, "KE": .africa, "EG": .africa,
        "MA": .africa, "TN": .africa, "DZ": .africa, "GH": .africa,
        "ET": .africa, "TZ": .africa, "UG": .africa, "CM": .africa,
        "CI": .africa, "SN": .africa, "ML": .africa, "BF": .africa,
        "NE": .africa, "TD": .africa, "MG": .africa, "MZ": .africa,
        "AO": .africa, "ZW": .africa, "ZM": .africa, "MW": .africa,
        "RW": .africa, "BI": .africa, "BJ": .africa, "TG": .africa,
        "SL": .africa, "LR": .africa, "CF": .africa, "CG": .africa,
        "CD": .africa, "GA": .africa, "GQ": .africa, "ER": .africa,
        "DJ": .africa, "SO": .africa, "NA": .africa, "BW": .africa,
        "SZ": .africa, "LS": .africa, "MU": .africa, "SC": .africa,
        "CV": .africa, "ST": .africa, "KM": .africa, "GM": .africa,
        "GN": .africa, "GW": .africa, "LY": .africa, "SD": .africa,
        "SS": .africa,

        // Asia
        "CN": .asia, "JP": .asia, "KR": .asia, "IN": .asia,
        "PK": .asia, "BD": .asia, "ID": .asia, "TH": .asia,
        "VN": .asia, "PH": .asia, "MY": .asia, "SG": .asia,
        "MM": .asia, "KH": .asia, "LA": .asia, "MN": .asia,
        "NP": .asia, "LK": .asia, "AF": .asia, "IR": .asia,
        "IQ": .asia, "SA": .asia, "AE": .asia, "QA": .asia,
        "KW": .asia, "OM": .asia, "YE": .asia, "JO": .asia,
        "LB": .asia, "SY": .asia, "IL": .asia, "PS": .asia,
        "TR": .asia, "GE": .asia, "AM": .asia, "AZ": .asia,
        "KZ": .asia, "UZ": .asia, "TM": .asia, "KG": .asia,
        "TJ": .asia, "BN": .asia, "TL": .asia, "MV": .asia,
        "BT": .asia, "KP": .asia, "TW": .asia, "HK": .asia,
        "MO": .asia, "RU": .asia,

        // Oceania
        "AU": .oceania, "NZ": .oceania, "FJ": .oceania, "PG": .oceania,
        "WS": .oceania, "TO": .oceania, "VU": .oceania, "SB": .oceania,
        "KI": .oceania, "FM": .oceania, "MH": .oceania, "PW": .oceania,
        "NR": .oceania, "TV": .oceania, "CK": .oceania, "NU": .oceania,
        "NC": .oceania, "PF": .oceania, "GU": .oceania,

        // Antarctica
        "AQ": .antarctica,
    ]
    // swiftlint:enable line_length
}
