import SwiftUI

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? date
    }
}

struct CalendarView: View {
    @EnvironmentObject var viewModel: DiaryViewModel
    @State private var currentMonth = Date()
    @State private var animateCalendar = false
    
    private let calendar = Calendar.current
    private let daysInWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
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
                
                VStack(spacing: 24) {
                    monthHeader
                    daysHeader
                    calendarGrid
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.loadEntriesForMonth(Date())
                withAnimation(.easeInOut(duration: 1.0)) {
                    animateCalendar = true
                }
            }
            .sheet(isPresented: $viewModel.showingEntryEditor) {
                if let entry = viewModel.currentEntry {
                    EditEntryView(entry: entry)
                        .environmentObject(viewModel)
                } else {
                    WriteEntryView()
                        .environmentObject(viewModel)
                }
            }
        }
    }
    
    private var monthHeader: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.clear)
                            .background(.ultraThinMaterial)
                            .shadow(color: Color("Color 1").opacity(0.15), radius: 8, x: 0, y: 4)
                    )
            }
            
            Spacer()
            
            Text(monthYearString)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.primary, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .scaleEffect(animateCalendar ? 1.0 : 0.8)
                .opacity(animateCalendar ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: animateCalendar)
            
            Spacer()
            
            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.clear)
                            .background(.ultraThinMaterial)
                            .shadow(color: Color("Color 1").opacity(0.15), radius: 8, x: 0, y: 4)
                    )
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var daysHeader: some View {
        HStack(spacing: 4) {
            ForEach(daysInWeek, id: \.self) { day in
                Text(day)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.clear)
                            .background(.ultraThinMaterial)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                LinearGradient(
                                    colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var calendarGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 8) {
            ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                if let date = date {
                    dayView(for: date)
                        .scaleEffect(animateCalendar ? 1.0 : 0.5)
                        .opacity(animateCalendar ? 1.0 : 0.0)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.8)
                            .delay(Double(index) * 0.02),
                            value: animateCalendar
                        )
                } else {
                    Color.clear
                        .frame(height: 50)
                }
            }
        }
        .padding(.horizontal, 20)
    }
    
    private func dayView(for date: Date) -> some View {
        let today = Date()
        let isCurrentDay = calendar.isDate(date, inSameDayAs: today)
        let hasEntry = viewModel.entries.contains { entry in
            calendar.isDate(entry.date ?? Date(), inSameDayAs: date)
        }
        
        return Button(action: {
            viewModel.selectDate(date)
        }) {
            VStack(spacing: 4) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(isCurrentDay ? .white : .primary)
                
                if hasEntry {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 6, height: 6)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 45)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isCurrentDay ? 
                        AnyShapeStyle(LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )) :
                        AnyShapeStyle(Color.clear)
                    )
                    .background(
                        isCurrentDay ? 
                        Color.clear :
                        Color.gray.opacity(0.1)
                    )

            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: hasEntry ? 2 : 1
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }
    
    private var daysInMonth: [Date?] {
        let startOfMonth = calendar.dateInterval(of: .month, for: currentMonth)?.start ?? currentMonth
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)?.count ?? 0
        
        var days: [Date?] = []
        
        // Add empty days for first week (Sunday = 1, Monday = 2, etc.)
        let emptyDays = firstWeekday - 1
        for _ in 0..<emptyDays {
            days.append(nil)
        }
        
        // Add days of the month
        for day in 1...daysInMonth {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }
        
        // Ensure we have complete weeks (multiple of 7)
        let totalDays = days.count
        let remainingDays = (7 - (totalDays % 7)) % 7
        for _ in 0..<remainingDays {
            days.append(nil)
        }
        
        return days
    }
    
    private func previousMonth() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
            viewModel.loadEntriesForMonth(currentMonth)
        }
    }
    
    private func nextMonth() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
            viewModel.loadEntriesForMonth(currentMonth)
        }
    }
}

#Preview {
    CalendarView()
        .environmentObject(DiaryViewModel())
}
