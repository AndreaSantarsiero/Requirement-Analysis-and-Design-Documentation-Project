# Presentation - Andrea Santarsiero

## Domain-level class diagram
After modeling the system goals and boundaries, we focused on the domain: this image represents a class diagram of the domain and it is mainly organized in four sections: Users, Trips, Bike Paths and Reports.
As you can see, we distinguished between Unregistered users, who are passive consumers of data, and Registered Users, who are the active producers.
This production starts with Trips. A Trip captures the "experience layer" of the domain. We decided to model also the aggregates sample data as they represent the core structure of a Trip in the domain.
Next, the Infrastructure itself, which is the most complex part. We decoupled the logical route, represented by the class BikePath, from the Street Segments. Since multiple bike paths can partially share the same street, we introduced the PathSegment association class. This allows us to map specific sub-intervals of a street to a bike path.
Finally, we have the feedback layer, modeled throught Reports. Every report contains a list of Street Reports, each linked to a different Street Segment, that specify the current status and the presence of Obstacles

---

## Architectural Styles & Patterns
For the BBP system, we adopted a Microservices architecture organized around Bounded Contexts.
To guarantee independent and fine-grained scalability, we applied the Database-per-Service pattern, ensuring that services remain loosely coupled with data that are not included in their context.
Regarding reliability, we focused on two critical patterns. First, to address unstable network coverage during outdoor cycling, we designed an Offline-First strategy. The client uses a Store-and-Forward mechanism, buffering data locally and syncing it only when connectivity is available.
Second, to handle backend faults, we implemented Circuit Breakers. This prevents cascading failures and ensures the system maintains Graceful Degradation, keeping core features alive even if a non-critical service fails.

---

## Implementation, Integration and Testing
Regarding the implementation, we adopted an incremental, risk-driven approach with a bottom-up testing strategy.
First, we started by setting up the API Gateway and the Authentication backbone. This allowed us to enforce security tokens immediately.
Next, the Trip Lifecycle where we focused on validating the Offline-First recording logic, ensuring that ride data is never lost, even if the network fails.
Then, we moved to the reporting logic. The biggest challenge here was to implement the street network logics and mapping feedbacks to the corresponding physical streets.
Finally, with the data layer complete, we built the Search and Aggregation engine, implementing the merging protocol to calculate path scores and suggest the best routes to the community.
Tests can be implemented indipendently at the end of every module, and integration comes easily from REST API contracts and bounded responsibilities.
