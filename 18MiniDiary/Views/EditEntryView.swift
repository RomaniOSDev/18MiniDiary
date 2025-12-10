import SwiftUI
import CoreData

struct EditEntryView: View {
    let entry: DiaryEntry
    @EnvironmentObject var viewModel: DiaryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var animateEdit = false
    @FocusState private var isTextFocused: Bool
    @FocusState private var isTagsFocused: Bool
    
    @State private var entryText: String
    @State private var selectedEmotion: String
    @State private var tags: String
    
    private let maxCharacters = 500
    
    init(entry: DiaryEntry) {
        self.entry = entry
        self._entryText = State(initialValue: entry.content ?? "")
        self._selectedEmotion = State(initialValue: entry.emotion ?? "😊")
        self._tags = State(initialValue: entry.tags ?? "")
    }
    
    var body: some View {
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
            
            // Check if entry data is loaded
            if entry.content == nil && entry.emotion == nil {
                // Show loading state
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    
                    Text("Loading entry...")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.clear)
            } else {
                // Show actual content
                VStack(spacing: 0) {
                    // Custom header
                    HStack {
                        Button("Cancel") {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                                dismiss()
                            }
                        }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.red)
                        
                        Spacer()
                        
                        Text("Edit Entry")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Button("Save") {
                            saveEntry()
                        }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(canSave ? .blue : .gray)
                        .disabled(!canSave)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(
                        Rectangle()
                            .fill(Color.clear)
                            .background(.ultraThinMaterial)
                    )
                    
                    ScrollView {
                        VStack(spacing: 28) {
                            emotionSelector
                            textInput
                            tagsInput
                            characterCount
                            Spacer(minLength: 40)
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
            }
        }
        .onAppear {
            // Force refresh of entry data
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                viewModel.loadEntriesForDate(entry.date ?? Date())
            }
            
            withAnimation(.easeInOut(duration: 1.0)) {
                animateEdit = true
            }
            
            // Auto-focus on text field after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                isTextFocused = true
            }
        }
    }
    
    private var emotionSelector: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How were you feeling?")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                ForEach(viewModel.emotions, id: \.self) { emotion in
                    emotionButton(for: emotion)
                }
            }
        }
        .scaleEffect(animateEdit ? 1.0 : 0.8)
        .opacity(animateEdit ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: animateEdit)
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
        .scaleEffect(animateEdit ? 1.0 : 0.8)
        .opacity(animateEdit ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: animateEdit)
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
        .scaleEffect(animateEdit ? 1.0 : 0.8)
        .opacity(animateEdit ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animateEdit)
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
        .scaleEffect(animateEdit ? 1.0 : 0.8)
        .opacity(animateEdit ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: animateEdit)
    }
    
    private var saveButton: some View {
        Button(action: saveEntry) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                
                Text("Save Changes")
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
        .scaleEffect(animateEdit ? 1.0 : 0.8)
        .opacity(animateEdit ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.4), value: animateEdit)
    }
    
    private var canSave: Bool {
        !entryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        entryText.count <= maxCharacters
    }
    
    private func saveEntry() {
        entry.content = entryText
        entry.emotion = selectedEmotion
        entry.tags = tags
        entry.timestamp = Date()
        
        CoreDataManager.shared.save()
        viewModel.loadEntries()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            dismiss()
        }
    }
}

#Preview {
    EditEntryView(entry: DiaryEntry())
        .environmentObject(DiaryViewModel())
}
