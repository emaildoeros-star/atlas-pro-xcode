// ATLAS PRO — watchOS Enhanced v2.0
// Integração com HealthKit, notificações de refeição, dashboard treino

import SwiftUI
import ClockKit
import WidgetKit
import HealthKit
import UserNotifications

// MARK: - watchOS Models
struct WatchTodayStatus {
    var stepsCount: Int = 0
    var stepGoal: Int = 10000
    var workoutDayType: Int = 0  // 0-6
    var workoutDayName: String = "DESCANSO"
    var workoutCompleted: Bool = false
    var nextMealName: String = "Almoço"
    var nextMealTime: String = "12:00"
    var caloriesBurned: Int = 0
    var standingHours: Int = 0
}

// MARK: - watchOS HealthKit Manager
class WatchHealthKitManager: NSObject, ObservableObject {
    @Published var status = WatchTodayStatus()
    
    private let healthStore = HKHealthStore()
    
    override init() {
        super.init()
        requestHealthKitAuthorization()
    }
    
    func requestHealthKitAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.categoryType(forIdentifier: .appleStandHour)!,
        ]
        
        healthStore.requestAuthorization(toShare: [], read: typesToRead) { success, error in
            if success {
                DispatchQueue.main.async {
                    self.fetchTodayData()
                }
            }
        }
    }
    
    func fetchTodayData() {
        fetchSteps()
        fetchCalories()
        fetchStandingHours()
    }
    
    private func fetchSteps() {
        let stepsType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        
        let query = HKStatisticsQuery(quantityType: stepsType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                self.status.stepsCount = Int(result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0)
            }
        }
        
        healthStore.execute(query)
    }
    
    private func fetchCalories() {
        let caloriesType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        
        let query = HKStatisticsQuery(quantityType: caloriesType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                self.status.caloriesBurned = Int(result?.sumQuantity()?.doubleValue(for: HKUnit.kilocalorie()) ?? 0)
            }
        }
        
        healthStore.execute(query)
    }
    
    private func fetchStandingHours() {
        let standType = HKCategoryType.categoryType(forIdentifier: .appleStandHour)!
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        
        let query = HKSampleQuery(sampleType: standType, predicate: predicate, limit: 24, sortDescriptors: nil) { _, samples, _ in
            DispatchQueue.main.async {
                self.status.standingHours = samples?.count ?? 0
            }
        }
        
        healthStore.execute(query)
    }
}

// MARK: - watchOS Main View
struct WatchContentViewEnhanced: View {
    @StateObject var healthKit = WatchHealthKitManager()
    @State var showWorkoutDetail = false
    @State var selectedTab = 0
    
    var stepsProgress: Double {
        Double(healthKit.status.stepsCount) / Double(healthKit.status.stepGoal)
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard Tab
            VStack(spacing: 12) {
                // Passos
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "figure.walk")
                            .font(.caption)
                        Text("Passos")
                            .font(.caption)
                        Spacer()
                    }
                    
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .stroke(Color(.systemGray5), lineWidth: 3)
                            Circle()
                                .trim(from: 0, to: min(stepsProgress, 1.0))
                                .stroke(Color.green, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            
                            VStack(spacing: 0) {
                                Text("\(healthKit.status.stepsCount)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                Text("passos")
                                    .font(.caption2)
                            }
                        }
                        .frame(width: 60, height: 60)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(String(format: "%.0f%%", min(stepsProgress, 1.0) * 100))
                                .font(.headline)
                            Text("de 10k")
                                .font(.caption2)
                                .foregroundColor(.gray)
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.caption2)
                                Text("\(healthKit.status.caloriesBurned)kcal")
                                    .font(.caption2)
                            }
                            .foregroundColor(.orange)
                        }
                        Spacer()
                    }
                }
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                // Treino de Hoje
                VStack(spacing: 6) {
                    HStack {
                        Image(systemImage: "dumbbell.fill")
                            .font(.caption)
                        Text(healthKit.status.workoutDayName)
                            .font(.caption)
                            .fontWeight(.bold)
                        Spacer()
                        if healthKit.status.workoutCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Button(action: { showWorkoutDetail.toggle() }) {
                        Text(healthKit.status.workoutCompleted ? "✓ Concluído" : "Ver Treino")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(healthKit.status.workoutCompleted ? Color.green : Color.blue)
                            .cornerRadius(6)
                    }
                }
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                // Próxima Refeição
                VStack(spacing: 4) {
                    HStack {
                        Image(systemName: "fork.knife")
                            .font(.caption)
                        Text("Próxima Refeição")
                            .font(.caption)
                        Spacer()
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(healthKit.status.nextMealName)
                                .font(.caption)
                                .fontWeight(.bold)
                            Text(healthKit.status.nextMealTime)
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                Spacer()
            }
            .padding()
            .tabItem {
                Label("Dashboard", systemImage: "house.fill")
            }
            .tag(0)
            
            // Treino Detalhe
            WorkoutDetailWatchView(status: $healthKit.status)
                .tabItem {
                    Label("Treino", systemImage: "dumbbell.fill")
                }
                .tag(1)
            
            // Atividade
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Atividade")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("\(healthKit.status.standingHours)/12")
                            .font(.headline)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 2)
                        Circle()
                            .trim(from: 0, to: CGFloat(healthKit.status.standingHours) / 12)
                            .stroke(Color.blue, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 50, height: 50)
                }
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                Text("Horas em pé")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer()
            }
            .padding()
            .tabItem {
                Label("Atividade", systemImage: "figure.walk")
            }
            .tag(2)
        }
        .onAppear {
            healthKit.fetchTodayData()
        }
    }
}

// MARK: - Workout Detail Watch View
struct WorkoutDetailWatchView: View {
    @Binding var status: WatchTodayStatus
    
    let exercises = [
        "Supino Reto — 4×6",
        "Supino Inclinado — 3×8",
        "Crossover — 3×12",
        "OHP — 4×6",
    ]
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(status.workoutDayName)
                        .font(.headline)
                    Text("Hoje")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                Spacer()
                Button(action: {
                    status.workoutCompleted.toggle()
                }) {
                    Image(systemName: status.workoutCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundColor(status.workoutCompleted ? .green : .gray)
                }
            }
            .padding(8)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(exercises, id: \.self) { ex in
                        HStack(spacing: 4) {
                            Image(systemName: "square.fill")
                                .font(.caption2)
                                .foregroundColor(.blue)
                            Text(ex)
                                .font(.caption2)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Watch Complications
struct AtlasProWatchWidgetBundle: WidgetBundle {
    @WidgetBundleBuilder
    var body: some Widget {
        AtlasProWatchComplication()
    }
}

struct AtlasProWatchComplication: Widget {
    let kind: String = "com.eros.atlas.watch.complication"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WatchTimelineProvider()) { entry in
            ComplicationWatchView(entry: entry)
        }
        .configurationDisplayName("Atlas Pro")
        .description("Treino, passos e próxima refeição")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

struct WatchComplicationEntry: TimelineEntry {
    let date: Date
    let stepsCount: Int = 5280
    let stepsGoal: Int = 10000
    let workoutDay: String = "PUSH A"
    let workoutCompleted: Bool = false
    let nextMealTime: String = "12:00"
    let caloriesBurned: Int = 145
}

struct WatchTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> WatchComplicationEntry {
        WatchComplicationEntry(date: Date())
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<WatchComplicationEntry>) -> Void) {
        let entry = WatchComplicationEntry(date: Date())
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(300)))
        completion(timeline)
    }
}

struct ComplicationWatchView: View {
    let entry: WatchComplicationEntry
    @Environment(\.widgetFamily) var family
    
    var stepsProgress: Double {
        Double(entry.stepsCount) / Double(entry.stepsGoal)
    }
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 2) {
                    Image(systemName: "figure.walk")
                        .font(.caption)
                    Text("\(Int(stepsProgress * 100))%")
                        .font(.caption2)
                        .fontWeight(.bold)
                }
            }
            
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "dumbbell.fill")
                        .font(.caption2)
                    Text(entry.workoutDay)
                        .font(.caption2)
                        .fontWeight(.bold)
                    if entry.workoutCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                }
                
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Passos")
                            .font(.caption2)
                        Text("\(entry.stepsCount)")
                            .font(.headline)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Refeição")
                            .font(.caption2)
                        Text(entry.nextMealTime)
                            .font(.headline)
                    }
                }
            }
            
        case .accessoryInline:
            Label("Atlas: \(entry.stepsCount) passos · \(entry.workoutDay)", systemImage: "dumbbell.fill")
                .font(.caption2)
            
        @unknown default:
            Text("Unsupported")
        }
    }
}

// MARK: - Preview
#Preview("Watch Dashboard") {
    WatchContentViewEnhanced()
        .previewDevice(PreviewDevice(rawValue: "Apple Watch Ultra (49mm)"))
}
