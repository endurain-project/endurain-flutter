/// A kind of health data Endurain reads or writes, as the Health access screen
/// lists it. Each stands for one or more HealthKit types or Health Connect
/// permissions (`healthKitKindTypes`, `healthConnectReadPermissions`).
enum HealthDataKind { workouts, workoutRoutes, heartRate, distance, energy }
