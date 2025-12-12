// Main entry point for exploring the BBP model with Alloy.
// This file brings together the domain, the high-level actions (scenarios),
// and the assertions, and provides example "run" commands to generate instances.


module main

open util/integer
open domain
open actions
open assertions



--- Example runs for individual scenarios ---

// Generate an instance where a trip has been recorded by a RegisteredUser,
// optionally associated with a BikePath.
run RecordTripScenario for 5 but 8 Int

// Generate an instance where a RegisteredUser manually creates a PathReport
// for an existing BikePath, with segment-level information.
run ManualPathReportingScenario for 5 but 8 Int

// Generate an instance where a PathReport is created automatically
// from a Trip performed by a RegisteredUser.
run AutomaticPathReportingScenario for 5 but 8 Int

// Generate an instance where automatically acquired information
// has been checked and possibly corrected by a RegisteredUser.
run CheckAndCorrectAutomaticInformationScenario for 5 but 8 Int

// Generate an instance showing a published PathReport.
run PublishPathInformationScenario for 5 but 8 Int

// Generate an instance where one or more BikePaths connect an origin
// and destination, and are associated with distinct scores so that
// they can be ranked.
run VisualizeAndRankPathsScenario for 5 but 8 Int

// Generate an instance where multiple RegisteredUsers have published
// reports about the same BikePath, enabling multi-user aggregation.
run MergeMultiUserInformationScenario for 5 but 8 Int



--- Full system scenario ---

// Generate a richer instance where all the main scenarios are required
// to hold at the same time. This gives an overview "snapshot" of a
// small but non-trivial BBP world.
run FullSystemScenario for 6 but 8 Int
