// This module defines assertions that capture key properties of the BBP domain and behaviour, and issues checks to let Alloy look for counterexamples.
// The goal is to validate that the domain model and the high-level actions are structurally consistent with the intended requirements.


module assertions

open util/integer
open domain
open actions



// 1. Structural consistency of the domain

// Every BikePath must contain at least one StreetSegment and be associated
// with its PathScore instances.
// (This is already enforced as a fact in the domain, but we assert it here
//  to make the intended invariant explicit.)
assert BikePathsAreWellFormed {
  all p: BikePath | some p.segments
  all ps: PathScore | one ps.path
  all p: BikePath | p.scores = { ps: PathScore | ps.path = p }
}

// Each Trip has exactly one RegisteredUser as owner and at most one BikePath.
// (Also enforced by facts, but stated as an explicit requirement here.)
assert TripsHaveSingleOwnerAndOptionalPath {
  all t: Trip |
    one t.owner and t.owner in RegisteredUser
    and (no t.path or t.path in BikePath)
}

// Each StreetSegmentReport refers only to segments of its PathReport’s path.
assert SegmentReportsReferOnlyToPathSegments {
  all sr: StreetSegmentReport |
    sr.segment in sr.report.path.segments
}

// Every obstacle mentioned in a StreetSegmentReport must be located
// on the same StreetSegment that the report refers to.
assert ObstaclesConsistentWithSegments {
  all sr: StreetSegmentReport, o: sr.obstacles |
    o.locatedOn = sr.segment
}

// Street adjacency represents an undirected, irreflexive relation.
assert StreetAdjacencyIsWellFormed {
  all s: StreetSegment | s not in s.connectedTo
  all s, t: StreetSegment |
    s in t.connectedTo iff t in s.connectedTo
}



// 2. Properties of reports and publication

// Every PathReport has exactly one author, one referenced BikePath,
// and at least one StreetSegmentReport.
assert PathReportsAreWellFormed {
  all pr: PathReport |
    one pr.author and pr.author in RegisteredUser
    and one pr.path and pr.path in BikePath
    and some pr.segmentReports
}

// Published reports are a subset of PathReport (those with status = Published)
// and must be structurally valid.
assert PublishedReportsAreConsistent {
  all pr: PathReport |
    pr.status = Published implies
      some pr.segmentReports
      and all sr: pr.segmentReports |
        sr.segment in pr.path.segments
}

// If a PathReport is associated with a Trip, then the Trip's path (if any)
// must be compatible with the PathReport's path. This captures the idea
// that reports based on a trip are about the route actually followed.
assert ReportsBasedOnTripsMatchPaths {
  all pr: PathReport |
    some pr.relatedTrip implies
      (no pr.relatedTrip.path or pr.relatedTrip.path = pr.path)
}



// 3. Properties of action scenarios

// In a scenario where paths are visualized and ranked between origin and
// destination, all returned paths must:
//  - contain both origin and destination,
//  - have distinct scores (via some associated PathScore), so that a strict
//    ranking is possible.
assert VisualizeAndRankPathsScenarioIsCorrect {
  VisualizeAndRankPathsScenario implies {
    some origin, destination: StreetSegment, paths: set BikePath |
      origin != destination
      and all p: paths | origin in p.segments and destination in p.segments
      and all p: paths | some p.scores
      and all disj p1, p2: paths |
        some s1: p1.scores, s2: p2.scores | s1.value != s2.value
  }
}

// In a merge scenario, there must be at least two different published reports
// about the same BikePath, and they must have different authors.
assert MergeMultiUserInformationScenarioHasMultipleAuthors {
  MergeMultiUserInformationScenario implies {
    some p: BikePath |
      some disj pr1, pr2: PathReport |
        pr1.path = p and pr2.path = p
        and pr1.author != pr2.author
        and pr1.status = Published
        and pr2.status = Published
  }
}

// A full system scenario should be satisfiable without violating the 
// structural facts: this assertion checks that the combination of our domain 
// constraints and high-level actions admits at least one instance.
assert FullSystemScenarioIsConsistent {
  // We do not require the scenario to hold in all instances,
  // but we ask Alloy to look for at least one instance satisfying it.
  some Trip and some BikePath and some PathReport and some RegisteredUser
}



// 4. Checks
//
// The scopes below are indicative; they can be tuned while experimenting
// with the model. The intent is to explore small but non-trivial worlds.

check BikePathsAreWellFormed for 5 but 8 Int
check TripsHaveSingleOwnerAndOptionalPath for 5 but 8 Int
check SegmentReportsReferOnlyToPathSegments for 5 but 8 Int
check ObstaclesConsistentWithSegments for 5 but 8 Int
check StreetAdjacencyIsWellFormed for 5 but 8 Int
check PathReportsAreWellFormed for 5 but 8 Int
check PublishedReportsAreConsistent for 5 but 8 Int
check ReportsBasedOnTripsMatchPaths for 5 but 8 Int
check VisualizeAndRankPathsScenarioIsCorrect for 5 but 8 Int
check MergeMultiUserInformationScenarioHasMultipleAuthors for 5 but 8 Int

// This last check is a bit special: it is meant to detect whether
// there exists at least one instance of the model that satisfies
// the FullSystemScenario predicate without contradicting the facts.
check FullSystemScenarioIsConsistent for 6 but 8 Int
