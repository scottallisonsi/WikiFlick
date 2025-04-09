import SwiftUI
import WebKit
import SafariServices

struct ArticleReaderView: View {
    let article: Article
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = true
    @State private var articleContent: String = ""
    @State private var showFullArticle = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background library theme
                Color(red: 0.95, green: 0.93, blue: 0.88)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            // Article header
                            VStack(alignment: .leading, spacing: 8) {
                                Text(article.title)
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text("From Wikipedia, the free encyclopedia")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(.horizontal)
                            .padding(.top)
                            
                            // Article content
                            Text(articleContent)
                                .font(.body)
                                .padding(.horizontal)
                                .padding(.bottom, 40)
                        }
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 0)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                )
                .padding(.horizontal)
                .padding(.top)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showFullArticle = true
                    }) {
                        Image(systemName: "safari")
                    }
                }
            }
            .fullScreenCover(isPresented: $showFullArticle) {
                SafariViewController(url: URL(string: article.url)!)
                    .ignoresSafeArea()
            }
        }
        .task {
            await loadArticleContent()
        }
    }
    
    private func loadArticleContent() async {
        guard let url = URL(string: "https://en.wikipedia.org/w/api.php?action=query&format=json&prop=extracts&explaintext=1&titles=\(article.title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") else {
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(WikipediaContentResponse.self, from: data)
            if let page = response.query.pages.values.first {
                articleContent = page.extract
            }
            isLoading = false
        } catch {
            print("Error loading article content: \(error)")
            isLoading = false
        }
    }
}

struct WikipediaContentResponse: Codable {
    let query: Query
    
    struct Query: Codable {
        let pages: [String: Page]
    }
    
    struct Page: Codable {
        let extract: String
    }
} 