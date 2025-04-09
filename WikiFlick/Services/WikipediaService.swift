import Foundation

class WikipediaService {
    static let shared = WikipediaService()
    private let baseURL = "https://en.wikipedia.org/w/api.php"
    private let maxRetries = 3

    func fetchRandomArticle() async throws -> Article {
        // Use retry mechanism for network reliability
        return try await fetchWithRetry(retries: maxRetries)
    }
    
    /// Fetches a random article with automatic retry on failure
    private func fetchWithRetry(retries: Int) async throws -> Article {
        do {
            return try await fetchRandomArticleInternal()
        } catch {
            if retries > 0 {
                print("🔄 WikiFlick API: Retry attempt \(maxRetries - retries + 1) of \(maxRetries)")
                // Wait before retrying (exponential backoff)
                try await Task.sleep(nanoseconds: UInt64(1_000_000_000 * (maxRetries - retries + 1)))
                return try await fetchWithRetry(retries: retries - 1)
            } else {
                print("❌ WikiFlick API: All retries failed")
                throw error
            }
        }
    }
    
    /// Internal implementation of random article fetching
    private func fetchRandomArticleInternal() async throws -> Article {
        var components = URLComponents(string: baseURL)!
        let queryItems: [URLQueryItem] = [
            URLQueryItem(name: "action", value: "query"),
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "prop", value: "extracts|pageimages|info|pageviews|categories"),
            URLQueryItem(name: "exintro", value: "1"),
            URLQueryItem(name: "explaintext", value: "1"),
            URLQueryItem(name: "piprop", value: "original"),
            URLQueryItem(name: "inprop", value: "url|length"),
            URLQueryItem(name: "pvipmetric", value: "pageviews"),
            URLQueryItem(name: "cllimit", value: "5"),
            URLQueryItem(name: "clshow", value: "!hidden"),
            URLQueryItem(name: "generator", value: "random"),
            URLQueryItem(name: "grnnamespace", value: "0"),
            URLQueryItem(name: "grnlimit", value: "1")
        ]

        components.queryItems = queryItems
        
        print("🌐 WikiFlick API: Fetching random article")

        guard let url = components.url else {
            print("❌ WikiFlick API: Invalid URL")
            throw URLError(.badURL)
        }
        
        print("🌐 WikiFlick API: URL: \(url.absoluteString)")
        
        // Add a timeout to the URLSession request
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = 15.0
        let session = URLSession(configuration: sessionConfig)

        do {
            print("🌐 WikiFlick API: Starting request")
            let (data, response) = try await session.data(from: url)
            print("🌐 WikiFlick API: Received response: \(response)")
            
            // Check response code
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode != 200 {
                    let errorMessage = "HTTP Error: \(httpResponse.statusCode)"
                    print("❌ WikiFlick API: \(errorMessage)")
                    throw NSError(domain: "WikipediaService", code: httpResponse.statusCode, 
                                 userInfo: [NSLocalizedDescriptionKey: errorMessage])
                }
            }
            
            var decodedResponse: WikiQueryResponse? = nil
            do {
                print("🌐 WikiFlick API: Decoding response")
                decodedResponse = try JSONDecoder().decode(WikiQueryResponse.self, from: data)
                print("🌐 WikiFlick API: Successfully decoded response")
            } catch {
                print("❌ WikiFlick API Decoding Error: \(error)")
                print("Response JSON: \(String(data: data, encoding: .utf8) ?? "Unable to print JSON")")
                throw error
            }
            
            guard let pages = decodedResponse?.query?.pages,
                  !pages.isEmpty else {
                print("❌ WikiFlick API: No pages found in response")
                throw NSError(domain: "WikipediaService", code: -2, 
                             userInfo: [NSLocalizedDescriptionKey: "No articles found in API response"])
            }
            
            guard let randomPage = pages.values.first else {
                print("❌ WikiFlick API: Could not extract page from decoded response")
                throw NSError(domain: "WikipediaService", code: -3, 
                             userInfo: [NSLocalizedDescriptionKey: "Could not parse article page from API response"])
            }
            
            print("🌐 WikiFlick API: Found article: \(randomPage.title)")
            
            let pageviews = randomPage.pageviews?.compactMapValues { $0 }.values.reduce(0, +) ?? 0
            let categories = randomPage.categories?.map { $0.title.replacingOccurrences(of: "Category:", with: "") } ?? []
            let articleLength = randomPage.length ?? 0
            let articleURL = randomPage.fullurl ?? "https://en.wikipedia.org/wiki/\(randomPage.title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "")"
            let imageSource = randomPage.original?.source
            
            print("🌐 WikiFlick API: Creating article object")
            
            return Article(
                title: randomPage.title,
                snippet: randomPage.extract ?? "No snippet available",
                url: articleURL,
                length: articleLength,
                pageviews: pageviews,
                categories: categories,
                imageURLString: imageSource
            )
        } catch {
            print("❌ WikiFlick API Network Error: \(error)")
            throw error
        }
    }
}

struct WikiQueryResponse: Codable {
    let query: QueryPages?
}

struct QueryPages: Codable {
    let pages: [String: Page]?
}

struct Page: Codable {
    let title: String
    let extract: String?
    let fullurl: String?
    let length: Int?
    let pageviews: [String: Int?]?
    let categories: [CategoryInfo]?
    let original: ImageInfo?
}

struct CategoryInfo: Codable {
    let title: String
}

struct ImageInfo: Codable {
    let source: String?
} 