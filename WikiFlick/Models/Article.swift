import Foundation

struct Article: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let url: String
    let dateAdded: Date
    let snippet: String
    let length: Int // In bytes
    let pageviews: Int // Total views in the last period (usually month)
    let categories: [String]
    let imageURLString: String? // Optional image URL
    
    // Conformance for Identifiable
    var stableId: String { id }

    // Convenience computed property for image URL
    var imageURL: URL? {
        guard let urlString = imageURLString else { return nil }
        return URL(string: urlString)
    }

    // Formatter for pageviews
    private static let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    var formattedPageviews: String {
        Self.numberFormatter.string(from: NSNumber(value: pageviews)) ?? "0"
    }

    // Simple length estimation (very rough)
    var estimatedReadTimeMinutes: Int {
        let wordsPerMinute = 200
        let bytesPerWordApproximation = 6 // Very rough estimate
        let wordCount = length / bytesPerWordApproximation
        return max(1, Int(ceil(Double(wordCount) / Double(wordsPerMinute)))) // Ensure at least 1 minute
    }
    
    init(id: String = UUID().uuidString, title: String, snippet: String, url: String, dateAdded: Date = Date(), length: Int, pageviews: Int, categories: [String], imageURLString: String?) {
        self.id = id
        self.title = title
        self.snippet = snippet.trimmingCharacters(in: .whitespacesAndNewlines)
        self.url = url
        self.dateAdded = dateAdded
        self.length = length
        self.pageviews = pageviews
        self.categories = categories
        self.imageURLString = imageURLString
    }
    
    // Need to define coding keys if property names don't match JSON exactly
    // Or if we add non-Codable properties like computed ones
    enum CodingKeys: String, CodingKey {
        case id, title, url, dateAdded, snippet, length, pageviews, categories, imageURLString
    }

    // MARK: - Equatable Conformance
    static func == (lhs: Article, rhs: Article) -> Bool {
        return lhs.id == rhs.id // Equatable based on unique ID
    }
} 