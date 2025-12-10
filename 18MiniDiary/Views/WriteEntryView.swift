import SwiftUI

struct WriteEntryView: View {
    @EnvironmentObject var viewModel: DiaryViewModel
    @State private var entryText = ""
    @State private var selectedEmotion = "😊"
    @State private var tags = ""
    @State private var showingDatePicker = false
    @State private var selectedDate = Date()
    @State private var animateElements = false
    @FocusState private var isTextFocused: Bool
    @FocusState private var isTagsFocused: Bool
    
    private let maxCharacters = 500
    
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
                
                ScrollView {
                    VStack(spacing: 28) {
                        dateSelector
                        emotionSelector
                        textInput
                        tagsInput
                        characterCount
                        Spacer(minLength: 40)
                        saveButton
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
                .onTapGesture {
                    // Hide keyboard when tapping outside text fields
                    isTextFocused = false
                    isTagsFocused = false
                }
            }
            .navigationTitle("Write Entry")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                setupForCurrentEntry()
                withAnimation(.easeInOut(duration: 1.0)) {
                    animateElements = true
                }
                // Auto-focus on text field after animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    isTextFocused = true
                }
            }
            .sheet(isPresented: $showingDatePicker) {
                CustomDatePickerView(selectedDate: $selectedDate, onDateSelected: { date in
                    viewModel.selectedDate = date
                    viewModel.loadEntriesForDate(date)
                    setupForCurrentEntry()
                })
            }
        }
    }
    
    private var dateSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Date")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            Button(action: { showingDatePicker = true }) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.blue)
                    
                    Text(dateString)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.1))
                        .shadow(color: Color("Color 1").opacity(0.15), radius: 8, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .scaleEffect(animateElements ? 1.0 : 0.8)
        .opacity(animateElements ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: animateElements)
    }
    
    private var emotionSelector: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How are you feeling?")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                ForEach(viewModel.emotions, id: \.self) { emotion in
                    emotionButton(for: emotion)
                }
            }
        }
        .scaleEffect(animateElements ? 1.0 : 0.8)
        .opacity(animateElements ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: animateElements)
    }
    
    private func emotionButton(for emotion: String) -> some View {
        Button(action: { selectedEmotion = emotion }) {
            Text(emotion)
                .font(.system(size: 32))
                .frame(width: 60, height: 60)
                .background(emotionBackground(for: emotion))
                .overlay(emotionStroke(for: emotion))
                .scaleEffect(selectedEmotion == emotion ? 1.1 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedEmotion)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func emotionBackground(for emotion: String) -> some View {
        Circle()
            .fill(
                selectedEmotion == emotion ?
                AnyShapeStyle(LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )) :
                AnyShapeStyle(Color.gray.opacity(0.1))
            )
            .shadow(
                color: selectedEmotion == emotion ? Color("Color 1").opacity(0.4) : Color("Color 1").opacity(0.1),
                radius: selectedEmotion == emotion ? 12 : 8,
                x: 0,
                y: selectedEmotion == emotion ? 8 : 4
            )
    }
    
    private func emotionStroke(for emotion: String) -> some View {
        Circle()
            .stroke(
                LinearGradient(
                    colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                lineWidth: selectedEmotion == emotion ? 3 : 1
            )
    }
    
    private var textInput: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's on your mind?")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            TextEditor(text: $entryText)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .frame(minHeight: 120)
                .padding(16)
                .focused($isTextFocused)
                .submitLabel(.done)
                .onSubmit {
                    isTextFocused = false
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isTextFocused ? Color.blue.opacity(0.05) : Color.gray.opacity(0.1))
                        .shadow(color: isTextFocused ? Color("Color 1").opacity(0.25) : Color("Color 1").opacity(0.15), radius: isTextFocused ? 12 : 8, x: 0, y: isTextFocused ? 6 : 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: isTextFocused ? 
                                    [.blue, .purple] : 
                                    [.blue.opacity(0.3), .purple.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: isTextFocused ? 2 : 1
                        )
                )
                .scaleEffect(isTextFocused ? 1.02 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTextFocused)
                .onChange(of: entryText) { newValue in
                    if newValue.count > maxCharacters {
                        entryText = String(newValue.prefix(maxCharacters))
                    }
                }
        }
        .scaleEffect(animateElements ? 1.0 : 0.8)
        .opacity(animateElements ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animateElements)
    }
    
    private var tagsInput: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tags (optional)")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            TextField("e.g., work, family, travel", text: $tags)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .focused($isTagsFocused)
                .submitLabel(.done)
                .onSubmit {
                    isTagsFocused = false
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isTagsFocused ? Color.blue.opacity(0.05) : Color.gray.opacity(0.1))
                        .shadow(color: isTagsFocused ? Color("Color 1").opacity(0.25) : Color("Color 1").opacity(0.15), radius: isTagsFocused ? 12 : 8, x: 0, y: isTagsFocused ? 6 : 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: isTagsFocused ? 
                                    [.blue, .purple] : 
                                    [.blue.opacity(0.3), .purple.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: isTagsFocused ? 2 : 1
                        )
                )
                .scaleEffect(isTagsFocused ? 1.02 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTagsFocused)
        }
        .scaleEffect(animateElements ? 1.0 : 0.8)
        .opacity(animateElements ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: animateElements)
    }
    
    private var characterCount: some View {
        HStack {
            Spacer()
            Text("\(entryText.count)/\(maxCharacters)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(entryText.count > maxCharacters * 9/10 ? .orange : .secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color.gray.opacity(0.1))
                )
        }
        .scaleEffect(animateElements ? 1.0 : 0.8)
        .opacity(animateElements ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.4), value: animateElements)
    }
    
    private var saveButton: some View {
        Button(action: saveEntry) {
            HStack {
                Image(systemName: viewModel.currentEntry != nil ? "pencil.circle.fill" : "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                
                Text(viewModel.currentEntry != nil ? "Update Entry" : "Save Entry")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        canSave ?
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        ) :
                        LinearGradient(
                            colors: [.gray, .gray.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(
                        color: canSave ? Color("Color 1").opacity(0.4) : .gray.opacity(0.3),
                        radius: canSave ? 12 : 8,
                        x: 0,
                        y: canSave ? 8 : 4
                    )
            )
        }
        .disabled(!canSave)
        .scaleEffect(animateElements ? 1.0 : 0.8)
        .opacity(animateElements ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.5), value: animateElements)
    }
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: viewModel.selectedDate)
    }
    
    private var canSave: Bool {
        !entryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        entryText.count <= maxCharacters
    }
    
    private func setupForCurrentEntry() {
        if let entry = viewModel.currentEntry {
            entryText = entry.content ?? ""
            selectedEmotion = entry.emotion ?? "😊"
            tags = entry.tags ?? ""
        } else {
            entryText = ""
            selectedEmotion = "😊"
            tags = ""
        }
    }
    
    private func saveEntry() {
        let trimmedText = entryText.trimmingCharacters(in: .whitespacesAndNewlines)
        viewModel.createOrUpdateEntry(content: trimmedText, emotion: selectedEmotion, tags: tags)
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            entryText = ""
            tags = ""
        }
    }
}

#Preview {
    WriteEntryView()
        .environmentObject(DiaryViewModel())
}
