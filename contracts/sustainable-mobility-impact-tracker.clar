;; Sustainable Mobility Impact Tracker
;; Tracks environmental impact of shared transportation including carbon emission reductions,
;; energy consumption, and traditional vehicle displacement with member impact reporting.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-data (err u203))
(define-constant err-already-exists (err u204))

;; Carbon emission factors (grams per km)
(define-constant traditional-car-emissions u180)
(define-constant electric-car-emissions u50)
(define-constant ebike-emissions u5)
(define-constant escooter-emissions u8)

;; Energy consumption factors (watt-hours per km)
(define-constant electric-car-energy u200)
(define-constant ebike-energy u15)
(define-constant escooter-energy u20)

;; Data Variables
(define-data-var next-impact-id uint u1)
(define-data-var next-goal-id uint u1)
(define-data-var total-carbon-saved uint u0)
(define-data-var total-distance-traveled uint u0)
(define-data-var total-energy-consumed uint u0)
(define-data-var traditional-vehicles-displaced uint u0)
(define-data-var renewable-energy-percentage uint u0)

;; Data Maps
(define-map impact-records
  { impact-id: uint }
  {
    member: principal,
    vehicle-type: uint,
    distance: uint,
    carbon-saved: uint,
    energy-consumed: uint,
    trip-date: uint,
    renewable-energy-used: bool,
    trip-duration: uint
  }
)

(define-map member-impact
  { member: principal }
  {
    total-trips: uint,
    total-distance: uint,
    total-carbon-saved: uint,
    total-energy-consumed: uint,
    renewable-trips: uint,
    impact-score: uint,
    first-trip-date: uint,
    last-updated: uint
  }
)

(define-map environmental-goals
  { goal-id: uint }
  {
    goal-type: (string-ascii 50),
    target-value: uint,
    current-value: uint,
    deadline: uint,
    description: (string-ascii 200),
    created-by: principal,
    created-at: uint,
    completed: bool
  }
)

(define-map carbon-offset-programs
  { program-id: uint }
  {
    program-name: (string-ascii 100),
    carbon-offset-rate: uint,
    total-offset: uint,
    partner-organization: (string-ascii 100),
    active: bool
  }
)

(define-map energy-sources
  { source-id: uint }
  {
    source-name: (string-ascii 50),
    source-type: (string-ascii 30),
    is-renewable: bool,
    capacity: uint,
    current-usage: uint,
    carbon-intensity: uint
  }
)

(define-map monthly-statistics
  { month: uint, year: uint }
  {
    total-trips: uint,
    total-distance: uint,
    total-carbon-saved: uint,
    total-energy-used: uint,
    unique-members: uint,
    vehicles-displaced: uint
  }
)

(define-map admins
  { admin: principal }
  { authorized: bool }
)

;; Initialize contract owner as admin
(map-set admins { admin: contract-owner } { authorized: true })

;; Read-only functions

(define-read-only (get-impact-record (impact-id uint))
  (map-get? impact-records { impact-id: impact-id })
)

(define-read-only (get-member-impact (member principal))
  (map-get? member-impact { member: member })
)

(define-read-only (get-environmental-goal (goal-id uint))
  (map-get? environmental-goals { goal-id: goal-id })
)

(define-read-only (get-carbon-offset-program (program-id uint))
  (map-get? carbon-offset-programs { program-id: program-id })
)

(define-read-only (get-energy-source (source-id uint))
  (map-get? energy-sources { source-id: source-id })
)

(define-read-only (get-monthly-statistics (month uint) (year uint))
  (map-get? monthly-statistics { month: month, year: year })
)

(define-read-only (get-total-carbon-saved)
  (var-get total-carbon-saved)
)

(define-read-only (get-total-distance-traveled)
  (var-get total-distance-traveled)
)

(define-read-only (get-total-energy-consumed)
  (var-get total-energy-consumed)
)

(define-read-only (get-vehicles-displaced)
  (var-get traditional-vehicles-displaced)
)

(define-read-only (get-renewable-energy-percentage)
  (var-get renewable-energy-percentage)
)

(define-read-only (is-admin (user principal))
  (default-to false (get authorized (map-get? admins { admin: user })))
)

(define-read-only (calculate-carbon-savings (vehicle-type uint) (distance uint))
  (let
    (
      (ev-emissions (if (is-eq vehicle-type u1)
        (* electric-car-emissions distance)
        (if (is-eq vehicle-type u2)
          (* ebike-emissions distance)
          (* escooter-emissions distance)
        )
      ))
      (traditional-emissions (* traditional-car-emissions distance))
    )
    (if (> traditional-emissions ev-emissions)
      (ok (- traditional-emissions ev-emissions))
      (ok u0)
    )
  )
)

(define-read-only (calculate-energy-consumption (vehicle-type uint) (distance uint))
  (ok
    (if (is-eq vehicle-type u1)
      (* electric-car-energy distance)
      (if (is-eq vehicle-type u2)
        (* ebike-energy distance)
        (* escooter-energy distance)
      )
    )
  )
)

;; Private functions

(define-private (is-authorized-admin)
  (is-admin tx-sender)
)

;; Public functions

(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? admins { admin: new-admin })) err-already-exists)
    (map-set admins { admin: new-admin } { authorized: true })
    (ok true)
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-unauthorized)
    (map-delete admins { admin: admin })
    (ok true)
  )
)

(define-public (record-trip-impact
  (member principal)
  (vehicle-type uint)
  (distance uint)
  (trip-duration uint)
  (renewable-energy-used bool)
)
  (let
    (
      (impact-id (var-get next-impact-id))
      (carbon-saved (unwrap! (calculate-carbon-savings vehicle-type distance) err-invalid-data))
      (energy-consumed (unwrap! (calculate-energy-consumption vehicle-type distance) err-invalid-data))
      (current-time stacks-block-height)
      (member-data (default-to
        {
          total-trips: u0,
          total-distance: u0,
          total-carbon-saved: u0,
          total-energy-consumed: u0,
          renewable-trips: u0,
          impact-score: u0,
          first-trip-date: current-time,
          last-updated: current-time
        }
        (map-get? member-impact { member: member })
      ))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set impact-records
      { impact-id: impact-id }
      {
        member: member,
        vehicle-type: vehicle-type,
        distance: distance,
        carbon-saved: carbon-saved,
        energy-consumed: energy-consumed,
        trip-date: current-time,
        renewable-energy-used: renewable-energy-used,
        trip-duration: trip-duration
      }
    )
    (map-set member-impact
      { member: member }
      {
        total-trips: (+ (get total-trips member-data) u1),
        total-distance: (+ (get total-distance member-data) distance),
        total-carbon-saved: (+ (get total-carbon-saved member-data) carbon-saved),
        total-energy-consumed: (+ (get total-energy-consumed member-data) energy-consumed),
        renewable-trips: (if renewable-energy-used
          (+ (get renewable-trips member-data) u1)
          (get renewable-trips member-data)
        ),
        impact-score: (+ (get impact-score member-data) (/ carbon-saved u100)),
        first-trip-date: (get first-trip-date member-data),
        last-updated: current-time
      }
    )
    (var-set total-carbon-saved (+ (var-get total-carbon-saved) carbon-saved))
    (var-set total-distance-traveled (+ (var-get total-distance-traveled) distance))
    (var-set total-energy-consumed (+ (var-get total-energy-consumed) energy-consumed))
    (var-set next-impact-id (+ impact-id u1))
    (ok impact-id)
  )
)

(define-public (create-environmental-goal
  (goal-type (string-ascii 50))
  (target-value uint)
  (deadline uint)
  (description (string-ascii 200))
)
  (let
    (
      (goal-id (var-get next-goal-id))
      (current-time stacks-block-height)
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (asserts! (> deadline current-time) err-invalid-data)
    (map-set environmental-goals
      { goal-id: goal-id }
      {
        goal-type: goal-type,
        target-value: target-value,
        current-value: u0,
        deadline: deadline,
        description: description,
        created-by: tx-sender,
        created-at: current-time,
        completed: false
      }
    )
    (var-set next-goal-id (+ goal-id u1))
    (ok goal-id)
  )
)

(define-public (update-goal-progress (goal-id uint) (new-value uint))
  (let
    (
      (goal (unwrap! (map-get? environmental-goals { goal-id: goal-id }) err-not-found))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set environmental-goals
      { goal-id: goal-id }
      (merge goal {
        current-value: new-value,
        completed: (>= new-value (get target-value goal))
      })
    )
    (ok true)
  )
)

(define-public (register-carbon-offset-program
  (program-id uint)
  (program-name (string-ascii 100))
  (carbon-offset-rate uint)
  (partner-organization (string-ascii 100))
)
  (begin
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set carbon-offset-programs
      { program-id: program-id }
      {
        program-name: program-name,
        carbon-offset-rate: carbon-offset-rate,
        total-offset: u0,
        partner-organization: partner-organization,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (update-carbon-offset (program-id uint) (offset-amount uint))
  (let
    (
      (program (unwrap! (map-get? carbon-offset-programs { program-id: program-id }) err-not-found))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set carbon-offset-programs
      { program-id: program-id }
      (merge program {
        total-offset: (+ (get total-offset program) offset-amount)
      })
    )
    (ok true)
  )
)

(define-public (add-energy-source
  (source-id uint)
  (source-name (string-ascii 50))
  (source-type (string-ascii 30))
  (is-renewable bool)
  (capacity uint)
  (carbon-intensity uint)
)
  (begin
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set energy-sources
      { source-id: source-id }
      {
        source-name: source-name,
        source-type: source-type,
        is-renewable: is-renewable,
        capacity: capacity,
        current-usage: u0,
        carbon-intensity: carbon-intensity
      }
    )
    (ok true)
  )
)

(define-public (update-energy-usage (source-id uint) (usage uint))
  (let
    (
      (source (unwrap! (map-get? energy-sources { source-id: source-id }) err-not-found))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (asserts! (<= usage (get capacity source)) err-invalid-data)
    (map-set energy-sources
      { source-id: source-id }
      (merge source { current-usage: usage })
    )
    (ok true)
  )
)

(define-public (update-vehicles-displaced (count uint))
  (begin
    (asserts! (is-authorized-admin) err-unauthorized)
    (var-set traditional-vehicles-displaced count)
    (ok true)
  )
)

(define-public (update-renewable-percentage (percentage uint))
  (begin
    (asserts! (is-authorized-admin) err-unauthorized)
    (asserts! (<= percentage u100) err-invalid-data)
    (var-set renewable-energy-percentage percentage)
    (ok true)
  )
)

(define-public (record-monthly-statistics
  (month uint)
  (year uint)
  (trips uint)
  (distance uint)
  (carbon-saved uint)
  (energy-used uint)
  (unique-members uint)
  (vehicles-displaced uint)
)
  (begin
    (asserts! (is-authorized-admin) err-unauthorized)
    (asserts! (and (<= month u12) (> month u0)) err-invalid-data)
    (map-set monthly-statistics
      { month: month, year: year }
      {
        total-trips: trips,
        total-distance: distance,
        total-carbon-saved: carbon-saved,
        total-energy-used: energy-used,
        unique-members: unique-members,
        vehicles-displaced: vehicles-displaced
      }
    )
    (ok true)
  )
)

(define-public (generate-member-report (member principal))
  (let
    (
      (member-data (unwrap! (map-get? member-impact { member: member }) err-not-found))
    )
    (ok {
      total-trips: (get total-trips member-data),
      total-distance: (get total-distance member-data),
      carbon-saved: (get total-carbon-saved member-data),
      energy-consumed: (get total-energy-consumed member-data),
      renewable-trips: (get renewable-trips member-data),
      impact-score: (get impact-score member-data),
      member-since: (get first-trip-date member-data)
    })
  )
)

;; title: sustainable-mobility-impact-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

