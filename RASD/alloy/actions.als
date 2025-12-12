module actions

open domain
open util/temporal



// 1. Recording a Trip
//
// Scenario corresponding to a Registered User recording and storing a trip
// As a result, the Trip is associated with its owner and optionally linked to a BikePath
// In case the Trip is associated with a BikePath, we require that this path exists in the model
pred RecordTripScenario {
  some u: RegisteredUser, t: Trip |
    t.owner = u
    and (no t.path or t.path in BikePath)
}



// 2. Path reporting (manual or automatic)
//
// Scenario corresponding to the creation of a path report by a Registered User
// The report may refer to an existing BikePath or to a BikePath that will be created later by the system
// The report may also be associated with a related Trip
pred PathReportingScenario {
  some u: RegisteredUser, pr: PathReport |
    pr.author = u
    and some pr.segmentReports
    and (no pr.relatedTrip or pr.relatedTrip.owner = u)
}


// 3. Coverage: at least one trip-based path report exists
pred SomeReportIsTripBasedScenario {
  some u: RegisteredUser, t: Trip, pr: PathReport |
    t.owner = u
    and pr.author = u
    and pr.relatedTrip = t
    and some pr.segmentReports
}




// 4. Checking and correcting acquired information
//
// Scenario in which a Registered User reviews and corrects information previously acquired for a given path
pred CheckAndCorrectInformationScenario {
  some pr: PathReport |
    some pr.relatedTrip
    and pr.author = pr.relatedTrip.owner
    and pr.status = Draft
    and eventually (pr.status = Confirmed)
    and some pr.segmentReports
}



// 5. Public Path information
//
// Scenario in which a Registered User publishes a path report
// Published reports are those that become visible to the whole community and can be used for aggregation and scoring
pred PublishPathInformationScenario {
  some pr: PathReport |
    pr.status = Confirmed
    and eventually (pr.status = Published)
}



// 6. Published report with a coherent obstacle
//
// Objective: ensure that at least one Obstacle is reported in a Published report.
// Coherence is enforced by domain facts: if the report is Published, then for every
// obstacle mentioned in a StreetSegmentReport we must have o.locatedOn = sr.segment.
pred PublishedReportWithObstacleScenario {
  some pr: PathReport, sr: StreetSegmentReport |
    pr.status = Published
    and sr in pr.segmentReports
    and some sr.obstacles
}



// 7. Confirmed report with detected path but not published
//
// Scenario in which a PathReport is Confirmed, already associated with an existing BikePath, but it never becomes Published
pred ConfirmedWithDetectedPathNotPublishedScenario {
  some pr: PathReport |
    pr.status = Draft
    and eventually (pr.status = Confirmed and some pr.path)
    and always (pr.status != Published)
}



// 8. Trip associated to a BikePath a posteriori
//
// Scenario in which a Trip starts with no associated BikePath and a PathReport tied to that Trip becomes Public
// From that publication point on, the Trip is associated to the BikePath reported in the PathReport
pred TripAssociatedToBikePathAPosterioriScenario {
  some t: Trip, pr: PathReport |
    pr.relatedTrip = t
    and no t.path

    // The report is eventually published and at that time it has an associated BikePath
    and eventually (pr.status = Published and some pr.path)

    // When the report becomes Published, the Trip gets associated to that same BikePath
    and always (
      (pr.status != Published and pr.status' = Published)
        implies (t.path' = pr.path')
    )
}




// 9. Visualizing and ranking bike paths between two points
//
// Scenario in which a User specifies an origin and destination, and the
// system provides multiple BikePaths connecting them, ranked by score
// We abstract origin and destination as two street segments belonging to each returned path
pred VisualizeAndRankPathsScenario {
  some origin, destination: StreetSegment |
    origin != destination
    and some paths: set BikePath |
      #paths >= 2
      and all p: paths | origin in p.segments and destination in p.segments

      // Each returned path must have exactly one score (simulates the system's choice between multiple ones)
      and all p: paths | one p.scores

      // All scores are pairwise different (in the real domain, score is of type Double)
      and all disj p1, p2: paths |
        (let s1 = (p1.scores), s2 = (p2.scores) |
          s1.value != s2.value)

      // Existence of a best path (strictly higher score than all others)
      and some best: paths |
        all other: paths - best |
          (best.scores).value > (other.scores).value
}



// 10. Merging multi-user information about the same path
//
// Scenario in which the system merges contributions from multiple Registered Users about the same BikePath
// We capture the idea that at least two distinct PathReports exist for the same path with possibly differing segment-level assessments
pred MergeMultiUserInformationScenario {
  some p: BikePath |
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



// Convenience predicate to require the existence of all main scenarios at once
// It can be used to generate a single instance where all these aspects coexist
pred FullSystemScenario {
  RecordTripScenario
  and PathReportingScenario
  and SomeReportIsTripBasedScenario
  and CheckAndCorrectInformationScenario
  and PublishPathInformationScenario
  and PublishedReportWithObstacleScenario
  and ConfirmedWithDetectedPathNotPublishedScenario
  and TripAssociatedToBikePathAPosterioriScenario
  and VisualizeAndRankPathsScenario
  and MergeMultiUserInformationScenario
}
