import SwiftUI

struct DiscoveryView: View {
    @ObservedObject var viewModel: ArticleViewModel
    @State private var showSavedAlert = false
    
    var body: some View {
        ZStack {
            // Library theme background
            Color(red: 0.95, green: 0.93, blue: 0.88)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Card view area
                ZStack {
                    // Loading indicator
                    if viewModel.isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                            
                            Text("Loading articles...")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .frame(width: 320, height: 200)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.white)
                                .shadow(radius: 5)
                        )
                        .transition(.opacity)
                    }
                    
                    // Article card - only showing if we have one
                    if let article = viewModel.currentArticle {
                        ArticleCardView(
                            article: article,
                            onSwipeRight: {
                                // Save article
                                viewModel.saveArticle(article)
                                withAnimation {
                                    showSavedAlert = true
                                }
                                print("📱 WikiFlick: Article saved: \(article.title)")
                            },
                            onSwipeLeft: {
                                // Skip article
                                print("📱 WikiFlick: Article skipped: \(article.title)")
                                viewModel.skipArticle()
                            }
                        )
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.95)),
                            removal: .opacity.combined(with: .scale(scale: 0.9))
                        ))
                        .id(article.id) // Force view refresh when article changes
                    } else if !viewModel.isLoading && viewModel.error == nil {
                        // No article, no loading, no error state
                        VStack(spacing: 16) {
                            Image(systemName: "text.book.closed")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                            
                            Text("No articles available")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Button("Refresh Articles") {
                                Task {
                                    print("📱 WikiFlick: Manual refresh from empty state")
                                    viewModel.refreshCurrentArticle()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(width: 320, height: 200)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.white)
                                .shadow(radius: 5)
                        )
                    }
                    
                    // Error view
                    if let error = viewModel.error {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.orange)
                            
                            Text("Failed to load articles")
                                .font(.headline)
                            
                            Text(error.localizedDescription)
                                .font(.footnote)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            
                            Button("Try Again") {
                                Task {
                                    print("📱 WikiFlick: Retrying after error")
                                    await viewModel.resetAndRefreshArticles()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .padding(.top, 8)
                        }
                        .padding()
                        .frame(width: 320)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .shadow(radius: 8)
                        )
                        .padding()
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 20)
                
                // Manual refresh button - always visible
                Button(action: {
                    print("📱 WikiFlick: Manual refresh button tapped")
                    viewModel.refreshCurrentArticle()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Fetch New Articles")
                    }
                    .foregroundColor(.blue)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(
                        Capsule()
                            .strokeBorder(Color.blue, lineWidth: 1.5)
                    )
                }
                .padding(.bottom, 20)
            }
            
            // Saved alert
            if showSavedAlert {
                CustomAlert(
                    isShowing: $showSavedAlert,
                    icon: "bookmark.fill",
                    iconColor: .green,
                    message: "Saved to Reading List!"
                )
                .transition(.scale.combined(with: .opacity))
                .zIndex(100) // Ensure it's on top
            }
        }
        .onAppear {
            print("📱 WikiFlick: DiscoveryView appeared")
            if viewModel.currentArticle == nil && !viewModel.isLoading {
                print("📱 WikiFlick: No current article on appear, fetching new articles")
                Task { 
                    await viewModel.resetAndRefreshArticles() 
                }
            } else {
                print("📱 WikiFlick: Current article exists or already loading")
            }
        }
        .onDisappear {
            print("📱 WikiFlick: DiscoveryView disappeared")
        }
    }
}

// MARK: - Custom Alert View
struct CustomAlert: View {
    @Binding var isShowing: Bool
    let icon: String
    let iconColor: Color
    let message: String
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(iconColor)
            
            Text(message)
                .font(.headline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
                .padding(.top, 8)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 24)
        .background(
            // Frosted glass effect
            VisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: Color.black.opacity(0.15), radius: 10, y: 5)
        )
        .transition(.scale(scale: 0.8).combined(with: .opacity))
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring()) {
                    isShowing = false
                }
            }
        }
    }
}

// Helper for frosted glass effect
struct VisualEffectView: UIViewRepresentable {
    var effect: UIVisualEffect?
    func makeUIView(context: UIViewRepresentableContext<Self>) -> UIVisualEffectView { UIVisualEffectView() }
    func updateUIView(_ uiView: UIVisualEffectView, context: UIViewRepresentableContext<Self>) { uiView.effect = effect }
} 