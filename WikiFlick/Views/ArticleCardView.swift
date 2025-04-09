import SwiftUI

struct ArticleCardView: View {
    let article: Article
    let onSwipeRight: () -> Void
    let onSwipeLeft: () -> Void
    
    @State private var offset = CGSize.zero
    @State private var imageURL: URL?
    @State private var feedbackColor: Color = .clear
    @State private var showFeedback = false
    @State private var swipeComplete = false
    
    var body: some View {
        ZStack {
            // Main card
            VStack(spacing: 0) {
                // Image or placeholder
                if let imageURL = article.imageURL {
                    AsyncImage(url: imageURL) {
                        phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(height: 180)
                                .frame(maxWidth: .infinity)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 180)
                                .clipped()
                        case .failure:
                            placeholderImage
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    placeholderImage
                }
                
                // Content Area
                VStack(alignment: .leading, spacing: 8) {
                    // Metadata Header
                    HStack {
                        Label("\(article.estimatedReadTimeMinutes) min read", systemImage: "timer")
                        Spacer()
                        Label("\(article.formattedPageviews)", systemImage: "eye.fill")
                    }
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding([.top, .horizontal])
                    
                    // Title
                    Text(article.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal)
                    
                    // Snippet
                    Text(article.snippet)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal)
                    
                    Spacer()
                    
                    // Categories (if available)
                    if !article.categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(article.categories.prefix(5), id: \.self) { categoryName in
                                    Text(categoryName)
                                        .font(.caption2)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal)
                        }
                        .frame(height: 30)
                    }
                    
                    Spacer()
                    
                    // Swipe indicators
                    HStack(spacing: 40) {
                        Image(systemName: "xmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.red)
                            .opacity(offset.width < 0 ? 1 : 0.5)
                            .scaleEffect(offset.width < -20 ? 1.2 : 1.0)
                        
                        Image(systemName: "bookmark.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.green)
                            .opacity(offset.width > 0 ? 1 : 0.5)
                            .scaleEffect(offset.width > 20 ? 1.2 : 1.0)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 15)
                }
                .background(Color(.systemBackground))
            }
            .frame(width: 320, height: 420)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .shadow(color: Color.black.opacity(0.1), radius: 8, y: 4)
            .offset(offset)
            .rotationEffect(.degrees(Double(offset.width / 30)))
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        guard !swipeComplete else { return }
                        offset = gesture.translation
                        updateFeedback(width: gesture.translation.width)
                    }
                    .onEnded { gesture in
                        guard !swipeComplete else { return }
                        handleSwipe(width: gesture.translation.width)
                    }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .fill(feedbackColor)
                    .opacity(showFeedback ? 0.6 : 0)
                    .animation(.easeIn(duration: 0.1), value: showFeedback)
            )
        }
    }
    
    private var placeholderImage: some View {
        Image(systemName: "photo.fill")
            .font(.system(size: 50))
            .foregroundColor(Color(.systemGray3))
            .frame(height: 180)
            .frame(maxWidth: .infinity)
            .background(Color(.systemGray5))
    }
    
    private func updateFeedback(width: CGFloat) {
        if width > 20 {
            feedbackColor = .green
            showFeedback = true
        } else if width < -20 {
            feedbackColor = .red
            showFeedback = true
        } else {
            showFeedback = false
        }
    }
    
    private func handleSwipe(width: CGFloat) {
        showFeedback = false
        if width > 100 {
            swipeComplete = true
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                offset = CGSize(width: 500, height: 50)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                onSwipeRight()
            }
        } else if width < -100 {
            swipeComplete = true
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                offset = CGSize(width: -500, height: 50)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                onSwipeLeft()
            }
        } else {
            withAnimation(.spring()) {
                offset = .zero
            }
        }
    }
} 