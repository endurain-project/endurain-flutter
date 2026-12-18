import XCTest

@testable import Runner

/// Unit tests for `AnnouncementStateData` serialization: the durability
/// contract between scheduler callbacks (and across the process
/// being suspended/relaunched), so a regression here would silently reset the
/// "already announced" bookkeeping and cause duplicate announcements. Mirrors
/// the Android `AnnouncementModelsTest`.
final class AnnouncementModelsTests: XCTestCase {

  private func sampleState() -> AnnouncementStateData {
    return AnnouncementStateData(
      enabled: true,
      duckOtherAudio: false,
      intervalUnit: AnnouncementStateData.unitTime,
      distanceIntervalMeters: 2500,
      timeIntervalSeconds: 600,
      useImperialUnits: true,
      metric: AnnouncementStateData.metricSpeed,
      languageTag: "fr-FR",
      distanceUnitTemplate: "{value} mi",
      metricUnitTemplate: "{value} mph",
      metricLabel: "Vitesse",
      messageTemplate:
        "Distance {distance}. Temps {duration}. Tour {lapMetric}. Total {overallMetric}.",
      autoPausedMessage: "Enregistrement en pause",
      autoResumedMessage: "Enregistrement repris",
      noPaceMessage: "Pas d'allure",
      lapMessageTemplate: "Tour {lap}. {distance} en {duration}. {lapMetric}.",
      cumulativeDistanceMeters: 4321.5,
      lastAnnouncedDistanceIndex: 4,
      lastAnnouncedTimeIndex: 2,
      lastLatitude: 38.7169,
      lastLongitude: -9.1399,
      lastElapsedSeconds: 1234,
      lastAnnouncementDistanceMeters: 2500,
      lastAnnouncementElapsedSeconds: 600,
      lapStartDistanceMeters: 3200.25,
      lapStartElapsedSeconds: 900
    )
  }

  func testRoundTripsThroughMapPreservingEveryField() {
    let state = sampleState()

    let decoded = AnnouncementStateData.fromJson(state.toMap())

    XCTAssertEqual(decoded, state)
  }

  func testIsTimeBasedReflectsTheIntervalUnit() {
    XCTAssertTrue(sampleState().isTimeBased)
    var distanceState = sampleState()
    distanceState = AnnouncementStateData(
      enabled: distanceState.enabled,
      duckOtherAudio: distanceState.duckOtherAudio,
      intervalUnit: AnnouncementStateData.unitDistance,
      distanceIntervalMeters: distanceState.distanceIntervalMeters,
      timeIntervalSeconds: distanceState.timeIntervalSeconds,
      useImperialUnits: distanceState.useImperialUnits,
      metric: distanceState.metric,
      languageTag: distanceState.languageTag,
      distanceUnitTemplate: distanceState.distanceUnitTemplate,
      metricUnitTemplate: distanceState.metricUnitTemplate,
      metricLabel: distanceState.metricLabel,
      messageTemplate: distanceState.messageTemplate
    )
    XCTAssertFalse(distanceState.isTimeBased)
  }

  func testFromJsonReturnsNilWithoutALanguageTag() {
    var map = sampleState().toMap()
    map.removeValue(forKey: "languageTag")

    XCTAssertNil(AnnouncementStateData.fromJson(map))
  }

  func testFromJsonToleratesAMissingOptionalLastPoint() {
    var map = sampleState().toMap()
    map.removeValue(forKey: "lastLatitude")
    map.removeValue(forKey: "lastLongitude")

    let decoded = AnnouncementStateData.fromJson(map)

    XCTAssertNil(decoded?.lastLatitude)
    XCTAssertNil(decoded?.lastLongitude)
  }

  func testFromStartArgumentsParsesTheDartChannelPayload() {
    let args: [String: Any] = [
      "enabled": true,
      "duckOtherAudio": false,
      "intervalUnit": "distance",
      "distanceIntervalMeters": 1000.0,
      "timeIntervalSeconds": 300,
      "useImperialUnits": false,
      "metric": "pace",
      "languageTag": "en-US",
      "distanceUnitTemplate": "{value} km",
      "metricUnitTemplate": "{value} min/km",
      "metricLabel": "Pace",
      "messageTemplate":
        "Distance {distance}. Time {duration}. Lap {lapMetric}. Overall {overallMetric}.",
      "autoPausedMessage": "Recording paused",
      "autoResumedMessage": "Recording resumed",
      "noPaceMessage": "No pace",
      "lapMessageTemplate": "Lap {lap}. {distance} in {duration}. {lapMetric}.",
    ]

    let state = AnnouncementStateData.fromStartArguments(args)

    XCTAssertEqual(state?.enabled, true)
    XCTAssertEqual(state?.duckOtherAudio, false)
    XCTAssertEqual(state?.languageTag, "en-US")
    XCTAssertEqual(state?.metric, AnnouncementStateData.metricPace)
    XCTAssertEqual(state?.transitionMessage(autoPaused: true), "Recording paused")
    XCTAssertEqual(state?.transitionMessage(autoPaused: false), "Recording resumed")
    XCTAssertEqual(state?.noPaceMessage, "No pace")
    XCTAssertEqual(state?.lapMessageTemplate, "Lap {lap}. {distance} in {duration}. {lapMetric}.")
    XCTAssertEqual(state?.lapStartDistanceMeters, 0)
    XCTAssertEqual(state?.lapStartElapsedSeconds, 0)
    XCTAssertEqual(state?.cumulativeDistanceMeters, 0)
    XCTAssertEqual(state?.lastAnnouncedDistanceIndex, 0)
  }

  func testFromStartArgumentsReturnsNilWithoutArguments() {
    XCTAssertNil(AnnouncementStateData.fromStartArguments(nil))
  }

  func testFromStartArgumentsReturnsNilWithoutALanguageTag() {
    XCTAssertNil(AnnouncementStateData.fromStartArguments(["enabled": true]))
  }

  func testTransitionMessagesRequireEnabledAnnouncementsAndNonBlankText() {
    var map = sampleState().toMap()
    map["enabled"] = false
    XCTAssertNil(AnnouncementStateData.fromJson(map)?.transitionMessage(autoPaused: true))

    map["enabled"] = true
    map["autoPausedMessage"] = ""
    map["autoResumedMessage"] = " "
    let state = AnnouncementStateData.fromJson(map)
    XCTAssertNil(state?.transitionMessage(autoPaused: true))
    XCTAssertNil(state?.transitionMessage(autoPaused: false))
  }

  func testLegacyStateWithoutTransitionMessagesRemainsSilent() {
    var map = sampleState().toMap()
    map.removeValue(forKey: "autoPausedMessage")
    map.removeValue(forKey: "autoResumedMessage")

    let state = AnnouncementStateData.fromJson(map)

    XCTAssertNil(state?.transitionMessage(autoPaused: true))
    XCTAssertNil(state?.transitionMessage(autoPaused: false))
  }

  func testStateSavedBeforeTheNoPacePhraseLoadsWithoutOne() {
    var map = sampleState().toMap()
    map.removeValue(forKey: "noPaceMessage")

    XCTAssertEqual(AnnouncementStateData.fromJson(map)?.noPaceMessage, "")
  }

  func testStateSavedBeforeLapsLoadsSilentWithTheLapAtTheStart() {
    var map = sampleState().toMap()
    map.removeValue(forKey: "lapMessageTemplate")
    map.removeValue(forKey: "lapStartDistanceMeters")
    map.removeValue(forKey: "lapStartElapsedSeconds")

    let state = AnnouncementStateData.fromJson(map)

    XCTAssertEqual(state?.lapMessageTemplate, "")
    XCTAssertEqual(state?.lapStartDistanceMeters, 0)
    XCTAssertEqual(state?.lapStartElapsedSeconds, 0)
  }

  func testToMapOmitsAbsentOptionalLastPoint() {
    var state = sampleState()
    state.lastLatitude = nil
    state.lastLongitude = nil

    let map = state.toMap()

    XCTAssertNil(map["lastLatitude"])
    XCTAssertNil(map["lastLongitude"])
  }
}
