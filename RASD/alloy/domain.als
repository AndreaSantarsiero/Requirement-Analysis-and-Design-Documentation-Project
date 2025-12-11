module domain

open util/integer
open util/temporal



// --- Users ---
abstract sig User {}

sig RegisteredUser extends User {}

sig UnregisteredUser extends User {} 
// Unregistered users do not participate in relations below
// they are modeled only to reflect the domain distinction



// --- Enumerations ---
abstract sig MaintenanceStatus {}
one sig Optimal, Medium, Sufficient, RequiresMaintenance extends MaintenanceStatus {}

abstract sig ObstacleType {}
one sig Pothole, SurfaceDamage, LooseMaterial, Mud, StandingWater, IceOrSnow, Debris, Vegetation, ConstructionWork, Other extends ObstacleType {}

abstract sig ReportStatus {}
one sig Draft, Confirmed, Published extends ReportStatus {}



// --- Infrastructure level ---
sig StreetSegment {
  connectedTo: set StreetSegment,   // Adjacent street segments in the underlying network
  status: one MaintenanceStatus
}

sig BikePath {
  segments: some StreetSegment,
  scores: set PathScore
}

sig PathScore {
  path: one BikePath,
  value: one Int
  // In the domain this is a Double value, but here it is abstracted as an Int, since Alloy provides built-in 
  // support only for integers and we are interested mainly in comparison and ranking, not in numeric precision
}



// --- Trip level ---
sig Trip {
  owner: one RegisteredUser,
  path: lone BikePath
  // Trip statistics, motion samples and weather samples are not modeled in this structural view
}



// --- Report level ---
sig Obstacle {
  locatedOn: one StreetSegment,
  kind: one ObstacleType
}

sig PathReport {
  author: one RegisteredUser,
  path: one BikePath,
  relatedTrip: lone Trip,
  segmentReports: some StreetSegmentReport,
  var status: one ReportStatus
}

sig StreetSegmentReport {
  report: one PathReport,
  segment: one StreetSegment,
  segStatus: one MaintenanceStatus,
  obstacles: set Obstacle
}



// --- Structural facts ---
fact StreetAdjacencyIsSymmetricAndIrreflexive {
  all s: StreetSegment | 
    s not in s.connectedTo              // no self-loops
  all s, t: StreetSegment |
    s in t.connectedTo iff t in s.connectedTo  // undirected adjacency
}


fact BikePathsHaveSegmentsAndScores {
  // Each bike path has at least one street segment
  all p: BikePath | some p.segments

  // Each PathScore is associated with exactly one BikePath
  // Each BikePath may have zero or more PathScores associated with it
  // The 'scores' field collects all PathScores defined for that path
  all ps: PathScore | one ps.path
  all p: BikePath | p.scores = { ps: PathScore | ps.path = p }
}


fact TripsHaveOwnersAndOptionalPaths {
  // Every trip has exactly one registered owner
  all t: Trip | one t.owner

  // If a trip is associated with a path, that path must exist
  all t: Trip | t.path in BikePath or no t.path
}


fact PathReportsAreConsistentWithPaths {
  // Every path report refers to exactly one bike path and one author
  all pr: PathReport | one pr.author and one pr.path

  // Each segment report belongs to the segmentReports set of its report
  all sr: StreetSegmentReport | sr in sr.report.segmentReports

  // Segment reports can only refer to segments that belong to the report's path
  all sr: StreetSegmentReport |
    sr.segment in sr.report.path.segments
}


fact ObstaclesAreLocatedOnReportedSegments {
  // Every obstacle is located on exactly one street segment (by signature)
  // Whenever it is mentioned in a StreetSegmentReport, it must be on the same segment
  all sr: StreetSegmentReport, o: sr.obstacles |
    o.locatedOn = sr.segment
}



// --- PathReport state machine (temporal behaviour) ---
fact PathReportStatusTransitions {
  // At every step, PathReports can only move along the sequence:
  // Draft -> Confirmed -> Published, and Published is absorbing.
  always (
    all pr: PathReport |
      (pr.status = Draft     implies pr.status' in Draft + Confirmed) and
      (pr.status = Confirmed implies pr.status' in Confirmed + Published) and
      (pr.status = Published implies pr.status' = Published)
  )
}

fact PathReportStatusHistory {
  // If a PathReport is Published, then it has been Confirmed at least once in the past.
  // If it is Confirmed, then it has been Draft at least once in the past.
  always (
    all pr: PathReport |
      (pr.status = Published implies once (pr.status = Confirmed)) and
      (pr.status = Confirmed implies once (pr.status = Draft))
  )

  // It is possible that some PathReport eventually becomes Published in a trace.
  eventually (some pr: PathReport | pr.status = Published)
}
