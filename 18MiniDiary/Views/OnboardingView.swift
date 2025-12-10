import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0
    @State private var animateContent = false
    @State private var animateBackground = false
    @State private var showParticles = false
    
    private let onboardingPages = [
        OnboardingPage(
            title: "Welcome to MiniDiary",
            subtitle: "Your personal space for daily reflection",
            description: "Capture your thoughts, track your emotions, and discover patterns in your daily life with this beautiful, private journaling app.",
            imageName: "book.fill",
            gradientColors: [.blue, .cyan, .purple],
            accentColor: .blue
        ),
        OnboardingPage(
            title: "Private & Secure",
            subtitle: "Your data stays on your device",
            description: "All your entries are stored locally with no cloud sync. Your thoughts remain completely private and secure.",
            imageName: "lock.shield.fill",
            gradientColors: [.green, .teal, .blue],
            accentColor: .green
        ),
        OnboardingPage(
            title: "Track Your Mood",
            subtitle: "Understand your emotional patterns",
            description: "Record your daily emotions and see beautiful charts that help you understand your mood trends over time.",
            imageName: "heart.fill",
            gradientColors: [.pink, .red, .orange],
            accentColor: .pink
        ),
        OnboardingPage(
            title: "Beautiful & Simple",
            subtitle: "Focus on what matters",
            description: "Clean, intuitive design that makes journaling a pleasure, not a chore. Start your daily reflection journey today.",
            imageName: "sparkles",
            gradientColors: [.purple, .indigo, .pink],
            accentColor: .purple
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated background
            GeometryReader { geometry in
                ZStack {
                    // Main background gradient
                    LinearGradient(
                        gradient: Gradient(colors: [
                            onboardingPages[currentPage].gradientColors[0].opacity(0.15),
                            onboardingPages[currentPage].gradientColors[1].opacity(0.1),
                            onboardingPages[currentPage].gradientColors[2].opacity(0.05),
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 1.0), value: currentPage)
                    
                    // Floating particles
                    if showParticles {
                        ForEach(0..<8, id: \.self) { index in
                            Circle()
                                .fill(onboardingPages[currentPage].accentColor.opacity(0.1))
                                .frame(width: CGFloat.random(in: 20...60))
                                .position(
                                    x: CGFloat.random(in: 0...geometry.size.width),
                                    y: CGFloat.random(in: 0...geometry.size.height)
                                )
                                .animation(
                                    .easeInOut(duration: Double.random(in: 3...6))
                                    .repeatForever(autoreverses: true),
                                    value: currentPage
                                )
                        }
                    }
                    
                    // Animated circles
                    Circle()
                        .fill(onboardingPages[currentPage].accentColor.opacity(0.05))
                        .frame(width: 200)
                        .blur(radius: 50)
                        .offset(x: animateBackground ? 100 : -100, y: animateBackground ? -50 : 50)
                        .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: animateBackground)
                    
                    Circle()
                        .fill(onboardingPages[currentPage].accentColor.opacity(0.03))
                        .frame(width: 300)
                        .blur(radius: 80)
                        .offset(x: animateBackground ? -150 : 150, y: animateBackground ? 100 : -100)
                        .animation(.easeInOut(duration: 12).repeatForever(autoreverses: true), value: animateBackground)
                }
            }
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        OnboardingPageView(page: onboardingPages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.8), value: currentPage)
                
                // Bottom controls
                VStack(spacing: 32) {
                    // Page indicators
                    HStack(spacing: 12) {
                        ForEach(0..<onboardingPages.count, id: \.self) { index in
                            Capsule()
                                .fill(currentPage == index ? 
                                    AnyShapeStyle(
                                        LinearGradient(
                                            colors: onboardingPages[currentPage].gradientColors,
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    ) : AnyShapeStyle(Color.gray.opacity(0.3))
                                )
                                .frame(
                                    width: currentPage == index ? 32 : 8,
                                    height: 8
                                )
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Action buttons
                    HStack(spacing: 20) {
                        if currentPage > 0 {
                            Button(action: {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                    currentPage -= 1
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 16, weight: .semibold))
                                    Text("Previous")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                }
                                .foregroundColor(onboardingPages[currentPage].accentColor)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.ultraThinMaterial)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(
                                                    onboardingPages[currentPage].accentColor.opacity(0.3),
                                                    lineWidth: 1
                                                )
                                        )
                                )
                            }
                        }
                        
                        Spacer()
                        
                        if currentPage < onboardingPages.count - 1 {
                            Button(action: {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                    currentPage += 1
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Text("Next")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(
                                            LinearGradient(
                                                colors: onboardingPages[currentPage].gradientColors,
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .shadow(
                                            color: onboardingPages[currentPage].accentColor.opacity(0.4),
                                            radius: 12,
                                            x: 0,
                                            y: 6
                                        )
                                )
                            }
                        } else {
                            Button(action: {
                                withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                                    hasSeenOnboarding = true
                                }
                            }) {
                                HStack(spacing: 12) {
                                    Text("Get Started")
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 20, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 36)
                                .padding(.vertical, 18)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(
                                                colors: onboardingPages[currentPage].gradientColors,
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .shadow(
                                            color: onboardingPages[currentPage].accentColor.opacity(0.5),
                                            radius: 16,
                                            x: 0,
                                            y: 8
                                        )
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                animateContent = true
                animateBackground = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 1.0)) {
                    showParticles = true
                }
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var animateContent = false
    @State private var animateIcon = false
    @State private var animateText = false
    
    var body: some View {
        VStack(spacing: 50) {
            Spacer()
            
            // Icon with enhanced animations
            ZStack {
                // Background glow
                Circle()
                    .fill(
                        LinearGradient(
                            colors: page.gradientColors.map { $0.opacity(0.2) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 140, height: 140)
                    .blur(radius: 20)
                    .scaleEffect(animateContent ? 1.0 : 0.5)
                    .opacity(animateContent ? 0.6 : 0.0)
                    .animation(.easeInOut(duration: 1.2), value: animateContent)
                
                // Main icon
                Image(systemName: page.imageName)
                    .font(.system(size: 70, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: page.gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(animateIcon ? 1.0 : 0.3)
                    .opacity(animateIcon ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: animateIcon)
                    .shadow(
                        color: page.accentColor.opacity(0.3),
                        radius: 20,
                        x: 0,
                        y: 10
                    )
            }
            
            // Text content with enhanced typography
            VStack(spacing: 24) {
                Text(page.title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: page.gradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .multilineTextAlignment(.center)
                    .scaleEffect(animateText ? 1.0 : 0.8)
                    .opacity(animateText ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3), value: animateText)
                
                Text(page.subtitle)
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .scaleEffect(animateText ? 1.0 : 0.8)
                    .opacity(animateText ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.5), value: animateText)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 40)
                    .scaleEffect(animateText ? 1.0 : 0.8)
                    .opacity(animateText ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.7), value: animateText)
            }
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                animateContent = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                    animateIcon = true
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                    animateText = true
                }
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
    let imageName: String
    let gradientColors: [Color]
    let accentColor: Color
}

#Preview {
    OnboardingView()
}

