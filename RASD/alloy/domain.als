module domain

open util/integer



// Users
abstract sig User {}

sig RegisteredUser extends User {}

sig UnregisteredUser extends User {} 
// unregistered users do not participate in relations below
// they are modeled only to reflect the domain distinction



// Enumerations
abstract sig MaintenanceStatus {}
one sig Optimal, Medium, Sufficient, RequiresMaintenance extends MaintenanceStatus {}

abstract sig ObstacleType {}
one sig Pothole, SurfaceDamage, LooseMaterial, Mud, StandingWater, IceOrSnow, Debris, Vegetation, ConstructionWork, Other extends ObstacleType {}

abstract sig ReportStatus {}
one sig Draft, Confirmed, Published extends ReportStatus {}



// Paths
sig StreetSegment {
  connectedTo: set StreetSegment,   // adjacent street segments in the underlying network
  var status: one MaintenanceStatus
}

sig BikePath {
  segments: some StreetSegment,
  scores: set PathScore
}

sig PathScore {
  path: one BikePath,
  value: one Int
  // in the domain this is a Double value, but here it is abstracted as an Int, since Alloy provides built-in 
  // support only for integers and we are interested mainly in comparison and ranking, not in numeric precision
}



// Trips
sig Trip {
  owner: one RegisteredUser,
  var path: lone BikePath
  // Trip statistics, motion samples and weather samples are not modeled in this structural view
}



// Reports and Obstacles
sig Obstacle {
  locatedOn: one StreetSegment,
  kind: one ObstacleType
}

sig PathReport {
  author: one RegisteredUser,
  var path: lone BikePath,
  relatedTrip: lone Trip,
  segmentReports: set StreetSegmentReport,
  var status: one ReportStatus
}

sig StreetSegmentReport {
  report: one PathReport,
  segment: one StreetSegment,
  segStatus: one MaintenanceStatus,
  obstacles: set Obstacle
}



// Structural facts
fact StreetAdjacencyIsSymmetricAndIrreflexive {
  all s: StreetSegment | s not in s.connectedTo
  all s, t: StreetSegment | s in t.connectedTo iff t in s.connectedTo
}


fact StreetSegmentsExistOnlyIfInSomeBikePath {
  all s: StreetSegment |
    some p: BikePath | s in p.segments
}


fact BikePathsHaveSegmentsAndScores {
  all p: BikePath | some p.segments
  all ps: PathScore | one ps.path
  all p: BikePath | p.scores = { ps: PathScore | ps.path = p }
}


fact NoDuplicatePathScoreValuesPerBikePath {
  all p: BikePath |
    all ps1, ps2: p.scores |
      ps1 != ps2 implies ps1.value != ps2.value
}


fact NoBikePathSegmentsSubsetOfAnother {
  all a, b: BikePath |
    a != b implies not (a.segments in b.segments)
}


fact TripsHaveOwnersAndOptionalPaths {
  all t: Trip | one t.owner

  // if a Trip is associated with a BikePath, that path must exist
  always (all t: Trip | t.path in BikePath or no t.path)
}


fact PathReportsAreConsistentWithPaths {
  all pr: PathReport | one pr.author
  all sr: StreetSegmentReport | sr in sr.report.segmentReports

  // if a PathReport is Confirmed, it must have at least one StreetSegmentReport
  always (
    all pr: PathReport |
      (pr.status = Confirmed implies some pr.segmentReports)
  )

  // if a PathReport is Published, it must be associated with a BikePath and have at least one StreetSegmentReport
  always (
    all pr: PathReport |
      (pr.status = Published implies some pr.path and some pr.segmentReports)
  )

  // if a PathReport is Published, then each of its StreetSegmentReports must refer to a StreetSegment included in that BikePath
  always (
    all sr: StreetSegmentReport |
      (sr.report.status = Published implies sr.segment in sr.report.path.segments)
  )

  // if a PathReport is Confirmed and already associated to an existing BikePath, then each of its StreetSegmentReports must refer to a StreetSegment included in that BikePath
  always (
    all sr: StreetSegmentReport |
      (sr.report.status = Confirmed and some sr.report.path implies sr.segment in sr.report.path.segments)
  )
}


// Bidirectional association between PathReport and StreetSegmentReport
fact PathReportStreetSegmentReportBidirectional {
  all pr: PathReport, sr: StreetSegmentReport |
    (sr in pr.segmentReports) iff (sr.report = pr)
}


fact NoDuplicateStreetSegmentReportsPerPathReport {
  // no two StreetSegmentReports of the same PathReport can refer to the same StreetSegment
  all pr: PathReport, s: StreetSegment | lone { sr: pr.segmentReports | sr.segment = s }
}


fact StreetSegmentsExistOnlyIfAlwaysEventuallyReportedInSomePublishedPathReport {
  always all s: StreetSegment |
    eventually (
      some sr: StreetSegmentReport |
        sr.segment = s and sr.report.status = Published
    )
}


fact StreetSegmentStatusChosenFromPublishedReports {
  always all s: StreetSegment |
    let pubSR = { sr: StreetSegmentReport | sr.segment = s and sr.report.status = Published } |
      no pubSR or s.status in pubSR.segStatus
}


fact ObstaclesAreLocatedOnReportedSegments {
  // if an Obstacle exists in the system, then it has been reported at least once in some StreetSegmentReport
  all o: Obstacle | some sr: StreetSegmentReport | o in sr.obstacles

  // whenever an Obstacle is mentioned in a published StreetSegmentReport, it must be on that StreetSegment
  always (
    all sr: StreetSegmentReport, o: sr.obstacles |
      (sr.report.status = Published implies o.locatedOn = sr.segment)
  )
}



// PathReport state machine
fact PathReportStatusTransitions {
  // PathReports can only move along the sequence Draft -> Confirmed -> Published
  always (
    all pr: PathReport |
      (pr.status = Draft implies pr.status' in Draft + Confirmed) and
      (pr.status = Confirmed implies pr.status' in Confirmed + Published) and
      (pr.status = Published implies pr.status' = Published and pr.path' = pr.path) and
      (pr.status' = Published implies some pr.path')
  )
}


fact PathReportStatusHistory {
  // if a PathReport is Published, then it has been Confirmed at least once in the past
  // if it is Confirmed, then it has been Draft at least once in the past
  always (
    all pr: PathReport |
      (pr.status = Published implies once (pr.status = Confirmed)) and
      (pr.status = Confirmed implies once (pr.status = Draft))
  )

  // it is possible that some PathReport eventually becomes Published
  eventually (some pr: PathReport | pr.status = Published)
}
