import SwiftUI
import SafariServices

struct LibraryView: View {
    @ObservedObject var viewModel: ArticleViewModel
    @State private var selectedArticle: Article?
    
    var body: some View {
        NavigationView {
            ZStack {
                // Library theme background
                Color(red: 0.95, green: 0.93, blue: 0.88)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Library header
                    HStack {
                        Image(systemName: "books.vertical.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.brown)
                        Text("My Reading List")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.brown)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 0)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                    )
                    
                    if viewModel.savedArticles.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "books.vertical")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("Your reading list is empty")
                                .font(.headline)
                                .foregroundColor(.gray)
                            Text("Swipe right on articles to save them")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.white)
                    } else {
                        // Article list
                        List {
                            ForEach(viewModel.savedArticles) { article in
                                ArticleRow(article: article)
                                    .onTapGesture {
                                        selectedArticle = article
                                    }
                                    .listRowBackground(Color.white)
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            viewModel.removeArticle(article)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .listStyle(PlainListStyle())
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedArticle) { article in
                NavigationView {
                    SafariViewController(url: URL(string: article.url)!)
                        .navigationTitle(article.title)
                        .navigationBarTitleDisplayMode(.inline)
                        .ignoresSafeArea()
                }
            }
        }
    }
}

struct ArticleRow: View {
    let article: Article
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(article.title)
                .font(.headline)
                .foregroundColor(.brown)
            
            Text(article.snippet)
                .font(.subheadline)
                .foregroundColor(.gray)
                .lineLimit(2)
            
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.gray)
                Text(article.dateAdded, style: .date)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 8)
    }
} 