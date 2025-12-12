module assertions

open util/integer
open domain
open actions



// 1. Structural consistency of the domain

assert BikePathsAreWellFormed {
  all p: BikePath | some p.segments
  all ps: PathScore | one ps.path
  all p: BikePath | p.scores = { ps: PathScore | ps.path = p }
}

assert TripsHaveSingleOwnerAndOptionalPath {
  all t: Trip |
    one t.owner and t.owner in RegisteredUser
    and (no t.path or t.path in BikePath)
}

// Street adjacency represents an undirected, irreflexive relation.
assert StreetAdjacencyIsWellFormed {
  all s: StreetSegment | s not in s.connectedTo
  all s, t: StreetSegment | s in t.connectedTo iff t in s.connectedTo
}



// 2. Properties of reports and publication

assert PathReportsHaveSingleAuthor {
  all pr: PathReport |
    one pr.author and pr.author in RegisteredUser
}

// If a PathReport is Confirmed, it must have at least one StreetSegmentReport
// If it is Published, it must have a path and at least one StreetSegmentReport
assert PathReportStatusImpliesMinimalWellFormedness {
  all pr: PathReport |
    (pr.status = Confirmed implies some pr.segmentReports)
    and (pr.status = Published implies some pr.path and some pr.segmentReports)
}

// SegmentReports refer only to path segments when the report is Published or Confirmed with a detected path
assert SegmentReportsReferOnlyToPathSegmentsWhenRequired {
  all sr: StreetSegmentReport |
    (sr.report.status = Published implies sr.segment in sr.report.path.segments)
    and ((sr.report.status = Confirmed and some sr.report.path) implies
          sr.segment in sr.report.path.segments)
}

// Within a PathReport, you cannot have two segment reports on the same StreetSegment
assert NoDuplicateStreetSegmentReportsPerPathReportHolds {
  all pr: PathReport, s: StreetSegment |
    lone { sr: pr.segmentReports | sr.segment = s }
}

// Obstacles coherence is required only for Published reports (we're alowing errors and new obstacles in Draft/Confirmed)
assert ObstaclesConsistentWithSegmentsWhenPublished {
  all sr: StreetSegmentReport, o: sr.obstacles |
    (sr.report.status = Published implies o.locatedOn = sr.segment)
}

// If a report is based on a Trip and the report is Published, then the Trip path (if any) must match the report path
assert ReportsBasedOnTripsMatchPathsWhenPublished {
  all pr: PathReport |
    (pr.status = Published and some pr.relatedTrip and some pr.relatedTrip.path)
      implies pr.relatedTrip.path = pr.path
}



// 3. Properties of action scenarios

// Scenario 9: visualize and rank paths between two points
assert VisualizeAndRankPathsScenarioIsCorrect {
  VisualizeAndRankPathsScenario implies (
    some origin, destination: StreetSegment, paths: set BikePath |
      origin != destination
      and #paths >= 2
      and all p: paths | origin in p.segments and destination in p.segments
      and all p: paths | one p.scores
      and all disj p1, p2: paths |
        (let s1 = p1.scores, s2 = p2.scores | s1.value != s2.value)
      and some best: paths |
        all other: paths - best |
          (best.scores).value > (other.scores).value
  )
}

// Scenario 10: merge requires at least two published reports on the same path with different authors
assert MergeMultiUserInformationScenarioHasMultipleAuthors {
  MergeMultiUserInformationScenario implies (
    some p: BikePath |
      some disj pr1, pr2: PathReport |
        pr1.path = p and pr2.path = p
        and pr1.author != pr2.author
        and pr1.status = Published
        and pr2.status = Published
  )
}



// 4. Checks

check BikePathsAreWellFormed for 5 but 8 Int
check TripsHaveSingleOwnerAndOptionalPath for 5 but 8 Int
check StreetAdjacencyIsWellFormed for 5 but 8 Int

check PathReportsHaveSingleAuthor for 5 but 8 Int
check PathReportStatusImpliesMinimalWellFormedness for 5 but 8 Int
check SegmentReportsReferOnlyToPathSegmentsWhenRequired for 5 but 8 Int
check NoDuplicateStreetSegmentReportsPerPathReportHolds for 5 but 8 Int
check ObstaclesConsistentWithSegmentsWhenPublished for 5 but 8 Int
check ReportsBasedOnTripsMatchPathsWhenPublished for 5 but 8 Int

check VisualizeAndRankPathsScenarioIsCorrect for 6 but 8 Int
check MergeMultiUserInformationScenarioHasMultipleAuthors for 6 but 8 Int

// For satisfiability of the combined scenario, prefer a RUN (not a CHECK)
run FullSystemScenario for 8 but 8 Int
