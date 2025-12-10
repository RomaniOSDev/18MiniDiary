import SwiftUI
import CoreData

struct AllEntriesView: View {
    @EnvironmentObject var viewModel: DiaryViewModel
    @State private var showingEntryDetail = false
    @State private var selectedEntry: DiaryEntry?
    @State private var animateCards = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Beautiful gradient background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.blue.opacity(0.1),
                        Color("Color 1").opacity(0.08),
                        Color.purple.opacity(0.05),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    searchBar
                    
                    Group {
                        if viewModel.getFilteredEntries().isEmpty {
                            emptyState
                        } else {
                            entriesList
                        }
                    }
                }
            }
            .navigationTitle("All Entries")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.loadEntries()
                withAnimation(.easeInOut(duration: 0.8)) {
                    animateCards = true
                }
            }

            .sheet(isPresented: $showingEntryDetail) {
                if let entry = selectedEntry {
                    EditEntryView(entry: entry)
                        .environmentObject(viewModel)
                }
            }
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.blue)
                .font(.system(size: 18, weight: .medium))
            
            TextField("Search entries...", text: $viewModel.searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .font(.system(size: 16, weight: .medium))
            
            if !viewModel.searchText.isEmpty {
                Button("Clear") {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewModel.searchText = ""
                    }
                }
                .foregroundColor(.blue)
                .font(.system(size: 14, weight: .semibold))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
                        .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.clear)
                        .background(.ultraThinMaterial)
                        .shadow(color: Color("Color 1").opacity(0.15), radius: 10, x: 0, y: 5)
                )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            // Animated icon
            Image(systemName: "book.closed.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .scaleEffect(animateCards ? 1.0 : 0.5)
                .opacity(animateCards ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: animateCards)
            
            VStack(spacing: 12) {
                Text("No entries yet")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primary, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Start writing your first diary entry!")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .opacity(animateCards ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.8).delay(0.2), value: animateCards)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private var entriesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Array(viewModel.getFilteredEntries().enumerated()), id: \.element.id) { index, entry in
                    EntryRowView(entry: entry)
                        .onTapGesture {
                            // Add haptic feedback
                            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                            impactFeedback.impactOccurred()
                            
                            // Ensure entry data is fully loaded
                            viewModel.loadEntriesForDate(entry.date ?? Date())
                            
                            // Set selectedEntry first
                            selectedEntry = entry
                            
                            // Wait a bit then show sheet
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    showingEntryDetail = true
                                }
                            }
                        }
                        .scaleEffect(animateCards ? 1.0 : 0.8)
                        .opacity(animateCards ? 1.0 : 0.0)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.8)
                            .delay(Double(index) * 0.1),
                            value: animateCards
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
}

struct EntryRowView: View {
    let entry: DiaryEntry
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            emotionCircle
            
            VStack(alignment: .leading, spacing: 8) {
                dateHeader
                contentPreview
                tagsView
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.blue)
                .rotationEffect(.degrees(isPressed ? 90 : 0))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
                        .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.clear)
                        .background(.ultraThinMaterial)
                        .shadow(
                            color: isPressed ? Color("Color 1").opacity(0.3) : Color("Color 1").opacity(0.15),
                            radius: isPressed ? 15 : 10,
                            x: 0,
                            y: isPressed ? 8 : 5
                        )
                )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: isPressed ? 2 : 1
                )
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
    }
    
    private var emotionCircle: some View {
        Text(entry.emotion ?? "😊")
            .font(.system(size: 32))
            .frame(width: 60, height: 60)
            .background(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            )
            .shadow(color: Color("Color 1").opacity(0.3), radius: 8, x: 0, y: 4)
    }
    
    private var dateHeader: some View {
        HStack {
            Text(dateString)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primary, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Spacer()
            
            Text(timeString)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.clear)
                        .background(.ultraThinMaterial)
                )
        }
    }
    
    private var contentPreview: some View {
        Text(entry.content ?? "")
            .font(.system(size: 16, weight: .medium, design: .rounded))
            .foregroundColor(.primary)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
    }
    
    private var tagsView: some View {
        Group {
            if let tags = entry.tags, !tags.isEmpty {
                HStack(spacing: 8) {
                    ForEach(tags.components(separatedBy: ",").prefix(3), id: \.self) { tag in
                        Text(tag.trimmingCharacters(in: .whitespaces))
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .overlay(
                                Capsule()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.5), .purple.opacity(0.5)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                    }
                    
                    if tags.components(separatedBy: ",").count > 3 {
                        Text("+\(tags.components(separatedBy: ",").count - 3)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Circle()
                                    .fill(.blue.opacity(0.1))
                            )
                    }
                }
            } else {
                EmptyView()
            }
        }
    }
    
    private var dateString: String {
        guard let date = entry.date else { return "Unknown Date" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private var timeString: String {
        guard let timestamp = entry.timestamp else { return "" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}

struct EntryDetailView: View {
    let entry: DiaryEntry
    @EnvironmentObject var viewModel: DiaryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    emotionHeader
                    contentSection
                    tagsSection
                    metadataSection
                }
                .padding()
            }
            .navigationTitle("Entry Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditSheet = true
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingEditSheet) {
                EditEntryView(entry: entry)
                    .environmentObject(viewModel)
            }
        }
    }
    
    private var emotionHeader: some View {
        HStack {
            Text(entry.emotion ?? "😊")
                .font(.system(size: 60))
            
            VStack(alignment: .leading) {
                Text("How you were feeling")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(dateString)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's on your mind")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(entry.content ?? "")
                .font(.body)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }
    
    private var tagsSection: some View {
        Group {
            if let tags = entry.tags, !tags.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tags")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                        ForEach(tags.components(separatedBy: ","), id: \.self) { tag in
                            Text(tag.trimmingCharacters(in: .whitespaces))
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                }
            } else {
                EmptyView()
            }
        }
    }
    
    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Details")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Created")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(timestampString)
                        .font(.body)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Characters")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.content?.count ?? 0)")
                        .font(.body)
                        .foregroundColor(.primary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    private var dateString: String {
        guard let date = entry.date else { return "Unknown Date" }
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: date)
    }
    
    private var timestampString: String {
        guard let timestamp = entry.timestamp else { return "Unknown" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}

#Preview {
    AllEntriesView()
        .environmentObject(DiaryViewModel())
}
