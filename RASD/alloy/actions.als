// This module defines high-level actions and scenarios corresponding to the main functional behaviours of BBP
// Each predicate describes a possible configuration of the domain that results from executing a given operation


module actions

open domain



// 1. Recording a Trip
//
// Scenario corresponding to a Registered User recording and storing a trip.
// This abstracts away the detailed sampling of motion data and weather,
// and focuses on the structural effect: a Trip associated with its owner,
// optionally linked to a BikePath.
pred RecordTripScenario {
  some u: RegisteredUser, t: Trip |
    t.owner = u
    // The trip may or may not be associated with a known BikePath.
    // If it is, we simply require that this path exists in the model.
    and (no t.path or t.path in BikePath)
}



// 2. Manual insertion of path information
//
// Scenario corresponding to manual creation of a path report by a Registered User,
// e.g. after a trip or based on prior knowledge.
// The report refers to an existing BikePath and introduces segment-level assessments.
pred ManualPathReportingScenario {
  some u: RegisteredUser, p: BikePath, pr: PathReport |
    pr.author = u
    and pr.path = p
    and no pr.relatedTrip  // manual report not tied to a specific recorded trip
    and some pr.segmentReports
    // All segment reports refer to segments that belong to the path (enforced by facts).
}



// 3. Automatic acquisition of path information
//
// Scenario corresponding to automatic acquisition of path information
// from a device while a Registered User is biking.
// The resulting PathReport is associated with the Trip on which it is based.
pred AutomaticPathReportingScenario {
  some u: RegisteredUser, t: Trip, p: BikePath, pr: PathReport |
    t.owner = u
    and pr.author = u
    and pr.relatedTrip = t
    and pr.path = p
    and some pr.segmentReports
    // Segment reports reflect information inferred from sensors;
    // structurally, they are indistinguishable from manually entered ones.
}



// 4. Checking and correcting automatically acquired information
//
// Scenario in which a Registered User reviews and corrects information
// previously acquired automatically for a given path.
// We model this as the existence of a PathReport whose segmentReports
// have been brought to a consistent state with the underlying network.
pred CheckAndCorrectAutomaticInformationScenario {
  // Start from an automatically generated report as in the previous scenario.
  AutomaticPathReportingScenario

  // After checking, we require that:
  // 1) all segment reports still refer to valid segments of the path (already enforced);
  // 2) there is at least one segment report whose status or obstacles differ
  //    from how they were initially inferred (captured here in an abstract way by
  //    requiring at least 2 distinct segment reports).
  some pr: PathReport |
    some sr1, sr2: pr.segmentReports | sr1 != sr2
}



// 5. Public Path information
//
// Scenario in which a Registered User publishes a path report.
// Published reports are those that become visible to the whole community
// and can be used for aggregation and scoring.
pred PublishPathInformationScenario {
  some pr: PathReport |
    pr.status = Published
    // A published report must have at least one segment report
    and some pr.segmentReports
}



// 6. Visualizing and ranking bike paths between two points

// Scenario in which a User specifies an origin and destination,
// and the system provides one or more BikePaths connecting them,
// ranked by score.
// We abstract origin and destination as two street segments belonging
// to each returned path.
pred VisualizeAndRankPathsScenario {
  some origin, destination: StreetSegment |
    origin != destination
    and some paths: set BikePath |
      // Each returned path must include both origin and destination among its segments
      all p: paths | origin in p.segments and destination in p.segments
      // Paths are associated with PathScore instances (enforced by facts),
      // and we require that scores allow a strict ranking within this set.
      and all p: paths | some p.scores
      and all disj p1, p2: paths |
        some s1: p1.scores, s2: p2.scores | s1.value != s2.value
}



// 7. Merging multi-user information about the same path
//
// Scenario in which the system merges contributions from multiple
// Registered Users about the same BikePath.
// We capture the idea that at least two distinct PathReports exist
// for the same path with possibly differing segment-level assessments.
pred MergeMultiUserInformationScenario {
  some p: BikePath |
    // At least two different authors have published reports on the same path
    some disj pr1, pr2: PathReport |
      pr1.path = p
      and pr2.path = p
      and pr1.author != pr2.author
      and pr1.status = Published
      and pr2.status = Published
      and some pr1.segmentReports
      and some pr2.segmentReports
      // The system will conceptually aggregate this information into
      // a coherent view of the path; the precise aggregation logic
      // is captured in assertions rather than in this structural scenario.
}



// Convenience predicate to require the existence of all main scenarios at once.
// This can be used from main.als to ask Alloy to generate a single instance
// where all these aspects coexist.
pred FullSystemScenario {
  RecordTripScenario
  and ManualPathReportingScenario
  and AutomaticPathReportingScenario
  and CheckAndCorrectAutomaticInformationScenario
  and PublishPathInformationScenario
  and VisualizeAndRankPathsScenario
  and MergeMultiUserInformationScenario
}
