module main

open util/integer
open domain
open actions
open assertions



// --- Example runs for individual scenarios ---

run RecordTripScenario for 6 but 8 Int

run PathReportingScenario for 6 but 8 Int

run SomeReportIsTripBasedScenario for 6 but 8 Int

run CheckAndCorrectPathReportScenario for 6 but 8 Int

// no instance found
run PublishPathInformationScenario for 6 but 8 Int

// no instance found
run PublishedReportWithObstacleScenario for 6 but 8 Int

run ConfirmedWithDetectedPathNotPublishedScenario for 6 but 8 Int

run TripAssociatedToBikePathAPosterioriScenario for 6 but 8 Int

run VisualizeAndRankPathsScenario for 6 but 8 Int

// no instance found
run MergeMultiUserInformationScenario for 6 but 8 Int



// --- Full system scenario ---

// Generate a richer instance where all the main scenarios are required to hold at the same time
run FullSystemScenario for 8 but 8 Int
