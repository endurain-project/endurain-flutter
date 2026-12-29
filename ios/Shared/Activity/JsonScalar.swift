import Foundation

/// Lenient scalar parsing for values decoded by `JSONSerialization`, which can
/// yield `NSNumber`, `Int`, or `Double` depending on the source.
enum JsonScalar {
    static func int(_ value: Any?) -> Int? {
        if let intValue = value as? Int { return intValue }
        if let number = value as? NSNumber { return number.intValue }
        if let doubleValue = value as? Double { return Int(doubleValue) }
        return nil
    }

    static func double(_ value: Any?) -> Double? {
        if let doubleValue = value as? Double {
            return doubleValue.isFinite ? doubleValue : nil
        }
        if let number = value as? NSNumber {
            let doubleValue = number.doubleValue
            return doubleValue.isFinite ? doubleValue : nil
        }
        if let intValue = value as? Int { return Double(intValue) }
        return nil
    }
}
