module main

open util/integer
open domain
open actions
open assertions



// Example runs for individual scenarios

run RecordTripScenario for 5 but 8 Int

run PathReportingScenario for 5 but 8 Int

run SomeReportIsTripBasedScenario for 5 but 8 Int

run CheckAndCorrectPathReportScenario for 5 but 8 Int

run PublishPathInformationScenario for 5 but 8 Int

run PublishedReportWithObstacleScenario for 5 but 8 Int

run ConfirmedWithDetectedPathNotPublishedScenario for 5 but 8 Int

run TripAssociatedToBikePathAPosterioriScenario for 5 but 8 Int

run VisualizeAndRankPathsScenario for 5 but 8 Int

run MergeMultiUserInformationScenario for 5 but 8 Int



// Full system scenario: all the scenarios are required to hold at the same time

run FullSystemScenario for 6 but 8 Int
