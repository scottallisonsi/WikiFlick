import Foundation
import SwiftUI

@MainActor
class ArticleViewModel: ObservableObject {
    @Published var currentArticle: Article?
    @Published var savedArticles: [Article] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    // Queue management for articles
    @Published private var articleQueue: [Article] = []
    private var fetchingNextBatch = false
    private let queueSize = 3
    
    private let userDefaults = UserDefaults.standard
    private let savedArticlesKey = "savedArticles"

    init() {
        loadSavedArticles()
    }

    func loadSavedArticles() {
        if let data = userDefaults.data(forKey: savedArticlesKey),
           let articles = try? JSONDecoder().decode([Article].self, from: data) {
            savedArticles = articles
        }
    }
    
    // MARK: - Article Management
    
    /// Fetches articles to fill the queue
    func ensureArticleQueue() async {
        // If we're already fetching or the queue is full enough, do nothing
        guard !fetchingNextBatch && articleQueue.count < queueSize else { return }
        
        fetchingNextBatch = true
        isLoading = articleQueue.isEmpty && currentArticle == nil
        
        print("📚 WikiFlick: Fetching articles for queue. Current queue size: \(articleQueue.count)")
        print("📚 WikiFlick: Current article is \(currentArticle == nil ? "nil" : "not nil")")
        
        // Clear previous errors
        error = nil
        
        do {
            // Fetch up to queueSize new articles
            let fetchCount = queueSize - articleQueue.count
            for i in 0..<fetchCount {
                print("📚 WikiFlick: Fetching article \(i+1) of \(fetchCount)")
                let article = try await WikipediaService.shared.fetchRandomArticle()
                print("📚 WikiFlick: Successfully fetched article: \(article.title)")
                
                if !articleQueue.contains(where: { $0.id == article.id }) {
                    articleQueue.append(article)
                    print("📚 WikiFlick: Added article to queue. New size: \(articleQueue.count)")
                }
            }
            
            // If we don't have a current article but have articles in queue, show one
            if currentArticle == nil, let next = articleQueue.first {
                print("📚 WikiFlick: Setting current article from queue to: \(next.title)")
                withAnimation {
                    currentArticle = next
                    articleQueue.removeFirst()
                }
            } else {
                print("📚 WikiFlick: Not setting current article. currentArticle = \(currentArticle?.title ?? "nil"), queue empty = \(articleQueue.isEmpty)")
            }
            
        } catch {
            print("❌ WikiFlick Error: \(error.localizedDescription)")
            self.error = error
        }
        
        isLoading = false
        fetchingNextBatch = false
        
        // Safety check - if we still have no current article and the queue is empty,
        // try one more time with a delay
        if currentArticle == nil && articleQueue.isEmpty && error == nil {
            print("⚠️ WikiFlick: No articles in queue after fetch. Trying again...")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                Task { await self.ensureArticleQueue() }
            }
        }
    }
    
    /// Called when saving an article
    func saveArticle(_ article: Article) {
        guard !savedArticles.contains(where: { $0.id == article.id }) else { return }
        
        // Add to saved list
        savedArticles.insert(article, at: 0)
        saveArticlesToUserDefaults()
        
        // Move to next card
        moveToNextArticle()
    }
    
    /// Called when skipping an article
    func skipArticle() {
        print("📚 WikiFlick: Skipping article: \(currentArticle?.title ?? "nil")")
        // Move to next card
        moveToNextArticle()
        
        // If queue is getting low, ensure we're fetching more
        if articleQueue.count < 2 {
            Task {
                print("📚 WikiFlick: Queue low after skip, fetching more articles")
                await ensureArticleQueue()
            }
        }
    }
    
    /// Moves to the next article in the queue
    func moveToNextArticle() {
        print("📚 WikiFlick: Moving to next article")
        print("📚 WikiFlick: Queue size before move: \(articleQueue.count)")
        
        if articleQueue.isEmpty {
            print("📚 WikiFlick: Queue is empty, loading new articles")
            withAnimation {
                isLoading = true
                currentArticle = nil
            }
            Task {
                await ensureArticleQueue()
                
                // After ensuring queue, check if we got any articles
                if !articleQueue.isEmpty {
                    // We have articles in queue, move to next
                    print("📚 WikiFlick: Articles fetched, moving to next")
                    if let nextArticle = articleQueue.first {
                        withAnimation {
                            currentArticle = nextArticle
                            isLoading = false
                        }
                        articleQueue.removeFirst()
                        print("📚 WikiFlick: Moved to article: \(nextArticle.title), \(articleQueue.count) remaining in queue")
                    }
                } else if currentArticle == nil {
                    // Queue is still empty after fetch attempt
                    print("📚 WikiFlick: Queue still empty after fetch, retrying with reset")
                    await resetAndRefreshArticles()
                }
            }
            return
        }
        
        // Ensure we keep fetching more articles when queue gets low
        if articleQueue.count <= 3 && !fetchingNextBatch {
            Task {
                await ensureArticleQueue()
            }
        }
        
        // Get the next article in the queue
        if let nextArticle = articleQueue.first {
            withAnimation {
                currentArticle = nextArticle
                isLoading = false
            }
            articleQueue.removeFirst()
            print("📚 WikiFlick: Moved to article: \(nextArticle.title), \(articleQueue.count) remaining in queue")
        } else {
            print("📚 WikiFlick: Failed to get next article from queue")
            withAnimation {
                isLoading = true
                currentArticle = nil
            }
        }
    }
    
    /// Forces a reset of the queue and fetches fresh articles
    func resetAndRefreshArticles() async {
        print("📚 WikiFlick: Reset and refresh articles requested")
        // Clear everything
        withAnimation {
            currentArticle = nil
            articleQueue = []
            isLoading = true
            error = nil
        }
        
        // Fetch fresh articles
        fetchingNextBatch = false
        await ensureArticleQueue()
        print("📚 WikiFlick: After refresh - currentArticle: \(currentArticle?.title ?? "nil"), queue size: \(articleQueue.count)")
    }
    
    /// Manually refreshes the current article
    func refreshCurrentArticle() {
        print("📚 WikiFlick: Manual refresh requested")
        print("📚 WikiFlick: Current state - currentArticle: \(currentArticle?.title ?? "nil"), queue size: \(articleQueue.count)")
        // If queue is empty, reset completely
        if articleQueue.isEmpty {
            Task { 
                await resetAndRefreshArticles() 
                print("📚 WikiFlick: After reset - currentArticle: \(currentArticle?.title ?? "nil"), queue size: \(articleQueue.count)")
            }
        } else {
            moveToNextArticle()
            print("📚 WikiFlick: After moveToNext - currentArticle: \(currentArticle?.title ?? "nil"), queue size: \(articleQueue.count)")
        }
    }
    
    // MARK: - Library Management
    
    func removeArticle(_ article: Article) {
        savedArticles.removeAll { $0.id == article.id }
        saveArticlesToUserDefaults()
    }
    
    private func saveArticlesToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(savedArticles) {
            userDefaults.set(encoded, forKey: savedArticlesKey)
        }
    }
} 