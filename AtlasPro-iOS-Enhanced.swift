// ATLAS PRO — iOS Enhanced v2.0
// SwiftUI + CloudKit + HealthKit + CoreLocation + UserNotifications
// Features: GPS (corridas), Passos, Meal Notifications, Esquema de treino com progresso

import SwiftUI
import CloudKit
import HealthKit
import CoreLocation
import UserNotifications

// MARK: - Extended Models
struct Exercise: Identifiable, Codable {
    let id: String
    let name: String
    var sets: Int = 4
    var repsMin: Int = 6
    var repsMax: Int = 10
    var weight: Double = 0  // kg
    var notes: String = ""
    var history: [ExerciseLog] = []
}

struct ExerciseLog: Identifiable, Codable {
    let id: String
    let date: String  // YYYY-MM-DD
    var weight: Double
    var reps: Int
    var sets: Int
    var perceived_effort: Int  // 1-10 RPE
}

struct WorkoutSession: Identifiable, Codable {
    let id: String
    let date: String
    let dayType: Int  // 0-6
    var exercises: [Exercise]
    var startTime: Date?
    var endTime: Date?
    var completed: Bool = false
    var totalDuration: Int = 0  // segundos
}

struct MealNotification: Identifiable, Codable {
    let id: String
    let name: String
    let time: String  // HH:MM
    let calories: Int
    let protein: Int
    let carbs: Int
    let fat: Int
    var notificationEnabled: Bool = true
}

struct RunSession: Identifiable, Codable {
    let id: String
    let date: String
    let startTime: Date
    var endTime: Date?
    var distance: Double = 0  // km
    var duration: Int = 0  // segundos
    var pace: Double = 0  // min/km
    var calories: Int = 0
    var coordinates: [LocationPoint] = []
    var isActive: Bool = true
}

struct LocationPoint: Codable {
    let latitude: Double
    let longitude: Double
    let altitude: Double
    let timestamp: Date
}

// MARK: - HealthKit Manager
class HealthKitManager: NSObject, ObservableObject {
    @Published var stepsToday: Int = 0
    @Published var caloriesActive: Int = 0
    @Published var standingHours: Int = 0
    
    private let healthStore = HKHealthStore()
    
    override init() {
        super.init()
        requestHealthKitAuthorization()
    }
    
    func requestHealthKitAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit não disponível")
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.categoryType(forIdentifier: .appleStandHour)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
        ]
        
        let typesToWrite: Set<HKSampleType> = [
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        ]
        
        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { success, error in
            if success {
                DispatchQueue.main.async {
                    self.fetchTodaySteps()
                    self.fetchTodayCalories()
                    self.fetchStandingHours()
                }
            }
        }
    }
    
    func fetchTodaySteps() {
        let stepsType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        
        let query = HKStatisticsQuery(quantityType: stepsType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                self.stepsToday = Int(result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0)
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchTodayCalories() {
        let caloriesType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        
        let query = HKStatisticsQuery(quantityType: caloriesType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                self.caloriesActive = Int(result?.sumQuantity()?.doubleValue(for: HKUnit.kilocalorie()) ?? 0)
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchStandingHours() {
        let standType = HKCategoryType.categoryType(forIdentifier: .appleStandHour)!
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        
        let query = HKSampleQuery(sampleType: standType, predicate: predicate, limit: 24, sortDescriptors: nil) { _, samples, _ in
            DispatchQueue.main.async {
                self.standingHours = samples?.count ?? 0
            }
        }
        
        healthStore.execute(query)
    }
    
    func saveWorkoutToHealthKit(session: WorkoutSession) {
        guard let startTime = session.startTime, let endTime = session.endTime else { return }
        
        let workoutType = HKWorkoutType.workoutType()
        let calories = HKQuantity(unit: HKUnit.kilocalorie(), doubleValue: Double(300))
        let workout = HKWorkout(
            activityType: .mixedCardio,
            start: startTime,
            end: endTime,
            duration: session.totalDuration,
            totalEnergyBurned: calories,
            totalDistance: nil,
            device: nil,
            metadata: nil
        )
        
        healthStore.save(workout) { success, error in
            if success {
                print("✓ Treino salvo no HealthKit")
            }
        }
    }
}

// MARK: - Location Manager (GPS)
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var locations: [LocationPoint] = []
    @Published var currentLocation: CLLocationCoordinate2D?
    @Published var distance: Double = 0
    @Published var speed: Double = 0
    @Published var isTracking = false
    
    private let manager = CLLocationManager()
    private var startLocation: CLLocation?
    private var totalDistance: Double = 0
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
    }
    
    func startTracking() {
        startLocation = nil
        totalDistance = 0
        locations.removeAll()
        isTracking = true
        manager.startUpdatingLocation()
    }
    
    func stopTracking() -> Double {
        isTracking = false
        manager.stopUpdatingLocation()
        return totalDistance
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations updatedLocations: [CLLocation]) {
        guard let location = updatedLocations.last else { return }
        
        DispatchQueue.main.async {
            self.currentLocation = location.coordinate
            self.speed = location.speed * 3.6
            
            if let startLoc = self.startLocation {
                self.totalDistance = startLoc.distance(from: location) / 1000
                self.distance = self.totalDistance
            } else {
                self.startLocation = location
            }
            
            let point = LocationPoint(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                altitude: location.altitude,
                timestamp: location.timestamp
            )
            self.locations.append(point)
        }
    }
}

// MARK: - Notification Manager
class NotificationManager: NSObject, ObservableObject {
    @Published var mealNotifications: [MealNotification] = [
        MealNotification(id: "bfast", name: "☕ Café da Manhã", time: "06:30", calories: 520, protein: 42, carbs: 70, fat: 12),
        MealNotification(id: "lunch", name: "🍽️ Almoço", time: "12:00", calories: 680, protein: 50, carbs: 60, fat: 18),
        MealNotification(id: "snack", name: "🥗 Lanche Tarde", time: "15:30", calories: 390, protein: 30, carbs: 42, fat: 14),
        MealNotification(id: "dinner", name: "🍲 Jantar", time: "19:00", calories: 680, protein: 55, carbs: 68, fat: 14),
    ]
    
    override init() {
        super.init()
        requestNotificationPermission()
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }
    
    func scheduleMealNotifications() {
        for meal in mealNotifications where meal.notificationEnabled {
            let components = meal.time.split(separator: ":").compactMap { Int($0) }
            guard components.count == 2 else { continue }
            
            var dateComponents = DateComponents()
            dateComponents.hour = components[0]
            dateComponents.minute = components[1]
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let content = UNMutableNotificationContent()
            content.title = meal.name
            content.body = "\(meal.calories)kcal · P:\(meal.protein)g C:\(meal.carbs)g G:\(meal.fat)g"
            content.sound = .default
            content.badge = NSNumber(value: 1)
            
            let request = UNNotificationRequest(identifier: meal.id, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
}

// MARK: - iOS Main View
struct iOSContentViewEnhanced: View {
    @StateObject var healthKit = HealthKitManager()
    @StateObject var locationManager = LocationManager()
    @StateObject var notificationMgr = NotificationManager()
    @State var selectedTab = 0
    @State var currentRun: RunSession?
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard
            DashboardView(healthKit: healthKit)
                .tabItem { Label("Dashboard", systemImage: "house.fill") }
                .tag(0)
            
            // Treinos
            WorkoutSchemeView()
                .tabItem { Label("Treinos", systemImage: "dumbbell.fill") }
                .tag(1)
            
            // Corridas
            RunTrackerView(locationManager: locationManager, currentRun: $currentRun)
                .tabItem { Label("Corridas", systemImage: "figure.walk") }
                .tag(2)
            
            // Nutrição
            NutritionView(notificationMgr: notificationMgr)
                .tabItem { Label("Nutrição", systemImage: "apple.and.leaf.fill") }
                .tag(3)
            
            // Configurações
            SettingsView()
                .tabItem { Label("Config", systemImage: "gear") }
                .tag(4)
        }
        .onAppear {
            notificationMgr.scheduleMealNotifications()
        }
    }
}

// MARK: - Dashboard
struct DashboardView: View {
    @ObservedObject var healthKit: HealthKitManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Passos
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Passos Hoje")
                                .font(.headline)
                            Text("\(healthKit.stepsToday)")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("Meta: 10.000")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        ZStack {
                            Circle()
                                .stroke(Color(.systemGray5), lineWidth: 8)
                            Circle()
                                .trim(from: 0, to: CGFloat(min(Double(healthKit.stepsToday) / 10000, 1.0)))
                                .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("\(Int(min(Double(healthKit.stepsToday) / 10000, 1.0) * 100))%")
                                .font(.caption2)
                                .fontWeight(.bold)
                        }
                        .frame(width: 80, height: 80)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Atividade
                    HStack(spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("Calorias Ativas")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("\(healthKit.caloriesActive)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("kcal")
                                .font(.caption2)
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            Text("Movimentos")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("\(healthKit.standingHours)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("horas em pé")
                                .font(.caption2)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Dashboard")
        }
    }
}

// MARK: - Workout Scheme
struct WorkoutSchemeView: View {
    let workoutDays = [
        (day: "PUSH A", emoji: "🏋️", exercises: [
            Exercise(id: "1", name: "Supino Reto Barra", sets: 4, repsMin: 6, repsMax: 10, weight: 100),
            Exercise(id: "2", name: "Supino Inclinado Halteres", sets: 3, repsMin: 8, repsMax: 12, weight: 50),
            Exercise(id: "3", name: "Crossover Cabo", sets: 3, repsMin: 12, repsMax: 15, weight: 45),
            Exercise(id: "4", name: "OHP Barra", sets: 4, repsMin: 6, repsMax: 10, weight: 60),
        ]),
        (day: "PULL A", emoji: "💪", exercises: [
            Exercise(id: "1", name: "Terra Convencional", sets: 4, repsMin: 4, repsMax: 6, weight: 160),
            Exercise(id: "2", name: "Barra Fixa", sets: 4, repsMin: 6, repsMax: 10, weight: 0),
            Exercise(id: "3", name: "Remada Serrote", sets: 3, repsMin: 8, repsMax: 12, weight: 90),
        ]),
        (day: "LEGS A", emoji: "🦵", exercises: [
            Exercise(id: "1", name: "Agachamento Livre", sets: 4, repsMin: 6, repsMax: 10, weight: 140),
            Exercise(id: "2", name: "Leg Press 45°", sets: 3, repsMin: 10, repsMax: 15, weight: 300),
        ]),
    ]
    
    var body: some View {
        NavigationView {
            List(workoutDays, id: \.day) { day in
                NavigationLink(destination: WorkoutDetailView(day: day)) {
                    HStack(spacing: 12) {
                        Text(day.emoji)
                            .font(.title2)
                        VStack(alignment: .leading) {
                            Text(day.day)
                                .font(.headline)
                            Text("\(day.exercises.count) exercícios")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                }
            }
            .navigationTitle("Esquemas de Treino")
        }
    }
}

struct WorkoutDetailView: View {
    let day: (day: String, emoji: String, exercises: [Exercise])
    @State var exerciseLogs: [String: ExerciseLog] = [:]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text(day.day)
                        .font(.headline)
                    Text("Registre seu treino de hoje")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                Text(day.emoji)
                    .font(.title)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(day.exercises) { exercise in
                        ExerciseRowDetail(exercise: exercise, log: exerciseLogs[exercise.id])
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Treino")
    }
}

struct ExerciseRowDetail: View {
    let exercise: Exercise
    let log: ExerciseLog?
    @State var weight: String = ""
    @State var reps: Int = 0
    @State var sets: Int = 0
    @State var rpe: Int = 7
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.headline)
                    HStack(spacing: 12) {
                        Label("\(exercise.sets)x\(exercise.repsMin)–\(exercise.repsMax)", systemImage: "repeat")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Label("\(exercise.weight, specifier: "%.0f")kg", systemImage: "scalemass")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                Spacer()
                if log != nil {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            VStack(spacing: 8) {
                HStack {
                    Text("Peso:").frame(width: 50)
                    TextField("kg", text: $weight)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    Text("kg").foregroundColor(.gray)
                }
                
                HStack {
                    Text("Séries:").frame(width: 50)
                    Stepper("\(sets)", value: $sets, in: 0...10)
                        .labelsHidden()
                    Spacer()
                }
                
                HStack {
                    Text("Reps:").frame(width: 50)
                    Stepper("\(reps)", value: $reps, in: 0...50)
                        .labelsHidden()
                    Spacer()
                }
                
                HStack {
                    Text("RPE:").frame(width: 50)
                    Slider(value: Double($rpe), in: 1...10, step: 1)
                    Text("\(rpe)/10").frame(width: 30)
                }
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .onAppear {
            weight = String(format: "%.0f", exercise.weight)
            sets = exercise.sets
            reps = exercise.repsMax
        }
    }
}

// MARK: - Run Tracker
struct RunTrackerView: View {
    @ObservedObject var locationManager: LocationManager
    @Binding var currentRun: RunSession?
    @State var startTime: Date?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if locationManager.isTracking, let run = currentRun {
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Distância")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text(String(format: "%.2f km", locationManager.distance))
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Velocidade")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text(String(format: "%.1f km/h", locationManager.speed))
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        
                        if let location = locationManager.currentLocation {
                            HStack {
                                Image(systemName: "location.fill")
                                    .foregroundColor(.red)
                                Text("Rastreando")
                                    .font(.caption)
                                Spacer()
                                Text(String(format: "%.4f, %.4f", location.latitude, location.longitude))
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        Button(action: {
                            let finalDistance = locationManager.stopTracking()
                            currentRun?.distance = finalDistance
                            currentRun?.endTime = Date()
                        }) {
                            HStack {
                                Image(systemName: "stop.circle.fill")
                                Text("Parar")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.red)
                            .cornerRadius(10)
                        }
                    }
                    .padding()
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "figure.walk")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        
                        Text("Registrar Corrida/Caminhada")
                            .font(.headline)
                        
                        Text("Use GPS para rastrear seu treino cardio com precisão")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                        
                        Button(action: {
                            let newRun = RunSession(
                                id: UUID().uuidString,
                                date: Date().formatted(date: .numeric, time: .omitted),
                                startTime: Date()
                            )
                            currentRun = newRun
                            locationManager.startTracking()
                        }) {
                            HStack {
                                Image(systemName: "play.circle.fill")
                                Text("Começar Corrida")
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.green)
                            .cornerRadius(10)
                        }
                    }
                    .padding()
                }
                
                Spacer()
            }
            .navigationTitle("Corridas & Caminhadas")
        }
    }
}

// MARK: - Nutrition
struct NutritionView: View {
    @ObservedObject var notificationMgr: NotificationManager
    
    var body: some View {
        NavigationView {
            List {
                ForEach($notificationMgr.mealNotifications) { $meal in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(meal.name)
                                .font(.headline)
                            Text("\(meal.calories)kcal · P:\(meal.protein)g C:\(meal.carbs)g G:\(meal.fat)g")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(meal.time)
                                .font(.headline)
                            Toggle("", isOn: $meal.notificationEnabled)
                                .labelsHidden()
                        }
                    }
                }
            }
            .navigationTitle("Nutrição & Refeições")
        }
    }
}

// MARK: - Settings
struct SettingsView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Notificações Ativas")
                        .font(.headline)
                    
                    Toggle("📬 Refeições", isOn: .constant(true))
                    Toggle("💪 Treino", isOn: .constant(true))
                    Toggle("🚶 Movimento", isOn: .constant(true))
                    Toggle("📍 Localização (Corridas)", isOn: .constant(true))
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sobre")
                        .font(.headline)
                    
                    HStack {
                        Text("Versão")
                        Spacer()
                        Text("2.0").foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Sincronização")
                        Spacer()
                        Text("CloudKit").foregroundColor(.green)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Configurações")
        }
    }
}

// MARK: - Preview
#Preview {
    iOSContentViewEnhanced()
}
