import Foundation
import CoreData
import SwiftUI
import Combine

@MainActor
class DiaryViewModel: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    @Published var selectedDate = Date()
    @Published var currentEntry: DiaryEntry?
    @Published var showingEntryEditor = false
    @Published var searchText = ""
    @Published var selectedEmotion: String = "😊"
    
    private let coreDataManager = CoreDataManager.shared
    
    let emotions = ["😊", "😢", "😡", "😴", "😍", "😰", "😎", "🤔", "😌", "😤"]
    
    init() {
        loadEntries()
    }
    
    func loadEntries() {
        entries = coreDataManager.fetchEntries()
    }
    
    func loadEntriesForDate(_ date: Date) {
        let dateEntries = coreDataManager.fetchEntriesForDate(date)
        if let entry = dateEntries.first {
            currentEntry = entry
        } else {
            currentEntry = nil
        }
    }
    
    func loadEntriesForMonth(_ date: Date) {
        entries = coreDataManager.fetchEntriesForMonth(date)
    }
    
    func createOrUpdateEntry(content: String, emotion: String, tags: String = "") {
        let context = coreDataManager.viewContext
        
        if let existingEntry = currentEntry {
            existingEntry.content = content
            existingEntry.emotion = emotion
            existingEntry.tags = tags
            existingEntry.timestamp = Date()
        } else {
            let newEntry = DiaryEntry(context: context)
            newEntry.id = UUID()
            newEntry.content = content
            newEntry.emotion = emotion
            newEntry.tags = tags
            newEntry.date = selectedDate
            newEntry.timestamp = Date()
            currentEntry = newEntry
        }
        
        coreDataManager.save()
        loadEntries()
    }
    
    func deleteEntry(_ entry: DiaryEntry) {
        coreDataManager.deleteEntry(entry)
        loadEntries()
    }
    
    func getEntriesForDate(_ date: Date) -> [DiaryEntry] {
        return coreDataManager.fetchEntriesForDate(date)
    }
    
    func hasEntryForDate(_ date: Date) -> Bool {
        return !getEntriesForDate(date).isEmpty
    }
    
    func getFilteredEntries() -> [DiaryEntry] {
        if searchText.isEmpty {
            return entries
        }
        
        return entries.filter { entry in
            entry.content?.localizedCaseInsensitiveContains(searchText) == true ||
            entry.emotion?.localizedCaseInsensitiveContains(searchText) == true ||
            entry.tags?.localizedCaseInsensitiveContains(searchText) == true
        }
    }
    
    func getEmotionStats() -> [String: Int] {
        var stats: [String: Int] = [:]
        
        for entry in entries {
            if let emotion = entry.emotion {
                stats[emotion, default: 0] += 1
            }
        }
        
        return stats
    }
    
    func getTotalEntriesThisMonth() -> Int {
        return coreDataManager.fetchEntriesForMonth(Date()).count
    }
    
    func getMostCommonEmotion() -> String {
        let stats = getEmotionStats()
        return stats.max(by: { $0.value < $1.value })?.key ?? "😊"
    }
    
    func getWritingStreak() -> Int {
        let calendar = Calendar.current
        let today = Date()
        var streak = 0
        var currentDate = today
        
        while true {
            if hasEntryForDate(currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else {
                break
            }
        }
        
        return streak
    }
    
    func selectDate(_ date: Date) {
        selectedDate = date
        loadEntriesForDate(date)
        showingEntryEditor = true
    }
}
