;; Fleet Management and Maintenance System
;; Manages shared vehicle fleet including electric cars, e-bikes, and other sustainable transportation
;; with maintenance scheduling, charging coordination, and usage optimization.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-available (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-time (err u106))
(define-constant err-maintenance-required (err u107))

;; Vehicle types
(define-constant vehicle-type-electric-car u1)
(define-constant vehicle-type-ebike u2)
(define-constant vehicle-type-escooter u3)
(define-constant vehicle-type-electric-van u4)

;; Vehicle status
(define-constant status-available u1)
(define-constant status-reserved u2)
(define-constant status-in-use u3)
(define-constant status-maintenance u4)
(define-constant status-charging u5)
(define-constant status-retired u6)

;; Data Variables
(define-data-var next-vehicle-id uint u1)
(define-data-var next-reservation-id uint u1)
(define-data-var next-maintenance-id uint u1)
(define-data-var total-fleet-count uint u0)
(define-data-var total-reservations uint u0)
(define-data-var admin-count uint u1)

;; Data Maps
(define-map vehicles
  { vehicle-id: uint }
  {
    vehicle-type: uint,
    license-plate: (string-ascii 20),
    capacity: uint,
    battery-capacity: uint,
    current-battery: uint,
    odometer: uint,
    status: uint,
    location: (string-ascii 100),
    added-at: uint,
    last-maintenance: uint,
    maintenance-due: uint,
    total-trips: uint,
    condition-score: uint
  }
)

(define-map reservations
  { reservation-id: uint }
  {
    vehicle-id: uint,
    member: principal,
    start-time: uint,
    end-time: uint,
    actual-start: uint,
    actual-end: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map maintenance-records
  { maintenance-id: uint }
  {
    vehicle-id: uint,
    maintenance-type: (string-ascii 50),
    description: (string-ascii 200),
    cost: uint,
    performed-by: principal,
    performed-at: uint,
    next-due: uint,
    parts-replaced: (string-ascii 100)
  }
)

(define-map member-stats
  { member: principal }
  {
    total-reservations: uint,
    total-trips: uint,
    total-distance: uint,
    member-since: uint,
    reliability-score: uint
  }
)

(define-map vehicle-insurance
  { vehicle-id: uint }
  {
    policy-number: (string-ascii 50),
    provider: (string-ascii 100),
    expiry-date: uint,
    coverage-amount: uint,
    premium: uint
  }
)

(define-map admins
  { admin: principal }
  { authorized: bool }
)

;; Initialize contract owner as admin
(map-set admins { admin: contract-owner } { authorized: true })

;; Read-only functions

(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

(define-read-only (get-reservation (reservation-id uint))
  (map-get? reservations { reservation-id: reservation-id })
)

(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

(define-read-only (get-member-stats (member principal))
  (map-get? member-stats { member: member })
)

(define-read-only (get-vehicle-insurance (vehicle-id uint))
  (map-get? vehicle-insurance { vehicle-id: vehicle-id })
)

(define-read-only (is-admin (user principal))
  (default-to false (get authorized (map-get? admins { admin: user })))
)

(define-read-only (get-total-fleet-count)
  (var-get total-fleet-count)
)

(define-read-only (get-total-reservations)
  (var-get total-reservations)
)

(define-read-only (is-vehicle-available (vehicle-id uint))
  (match (map-get? vehicles { vehicle-id: vehicle-id })
    vehicle (is-eq (get status vehicle) status-available)
    false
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
    (var-set admin-count (+ (var-get admin-count) u1))
    (ok true)
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-unauthorized)
    (map-delete admins { admin: admin })
    (var-set admin-count (- (var-get admin-count) u1))
    (ok true)
  )
)

(define-public (register-vehicle
  (vehicle-type uint)
  (license-plate (string-ascii 20))
  (capacity uint)
  (battery-capacity uint)
  (location (string-ascii 100))
)
  (let
    (
      (vehicle-id (var-get next-vehicle-id))
      (current-time stacks-block-height)
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        vehicle-type: vehicle-type,
        license-plate: license-plate,
        capacity: capacity,
        battery-capacity: battery-capacity,
        current-battery: battery-capacity,
        odometer: u0,
        status: status-available,
        location: location,
        added-at: current-time,
        last-maintenance: current-time,
        maintenance-due: (+ current-time u1000),
        total-trips: u0,
        condition-score: u100
      }
    )
    (var-set next-vehicle-id (+ vehicle-id u1))
    (var-set total-fleet-count (+ (var-get total-fleet-count) u1))
    (ok vehicle-id)
  )
)

(define-public (update-vehicle-status (vehicle-id uint) (new-status uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: new-status })
    )
    (ok true)
  )
)

(define-public (create-reservation
  (vehicle-id uint)
  (start-time uint)
  (end-time uint)
)
  (let
    (
      (reservation-id (var-get next-reservation-id))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (current-time stacks-block-height)
    )
    (asserts! (is-eq (get status vehicle) status-available) err-not-available)
    (asserts! (> end-time start-time) err-invalid-time)
    (asserts! (>= start-time current-time) err-invalid-time)
    (map-set reservations
      { reservation-id: reservation-id }
      {
        vehicle-id: vehicle-id,
        member: tx-sender,
        start-time: start-time,
        end-time: end-time,
        actual-start: u0,
        actual-end: u0,
        status: "pending",
        created-at: current-time
      }
    )
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: status-reserved })
    )
    (var-set next-reservation-id (+ reservation-id u1))
    (var-set total-reservations (+ (var-get total-reservations) u1))
    (ok reservation-id)
  )
)

(define-public (start-trip (reservation-id uint))
  (let
    (
      (reservation (unwrap! (map-get? reservations { reservation-id: reservation-id }) err-not-found))
      (vehicle-id (get vehicle-id reservation))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (current-time stacks-block-height)
    )
    (asserts! (is-eq tx-sender (get member reservation)) err-unauthorized)
    (asserts! (is-eq (get status reservation) "pending") err-invalid-status)
    (map-set reservations
      { reservation-id: reservation-id }
      (merge reservation { actual-start: current-time, status: "active" })
    )
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: status-in-use })
    )
    (ok true)
  )
)

(define-public (end-trip (reservation-id uint) (distance uint))
  (let
    (
      (reservation (unwrap! (map-get? reservations { reservation-id: reservation-id }) err-not-found))
      (vehicle-id (get vehicle-id reservation))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (member (get member reservation))
      (current-time stacks-block-height)
      (member-data (default-to
        { total-reservations: u0, total-trips: u0, total-distance: u0, member-since: current-time, reliability-score: u100 }
        (map-get? member-stats { member: member })
      ))
    )
    (asserts! (is-eq tx-sender member) err-unauthorized)
    (asserts! (is-eq (get status reservation) "active") err-invalid-status)
    (map-set reservations
      { reservation-id: reservation-id }
      (merge reservation { actual-end: current-time, status: "completed" })
    )
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        status: status-available,
        odometer: (+ (get odometer vehicle) distance),
        total-trips: (+ (get total-trips vehicle) u1)
      })
    )
    (map-set member-stats
      { member: member }
      {
        total-reservations: (+ (get total-reservations member-data) u1),
        total-trips: (+ (get total-trips member-data) u1),
        total-distance: (+ (get total-distance member-data) distance),
        member-since: (get member-since member-data),
        reliability-score: (get reliability-score member-data)
      }
    )
    (ok true)
  )
)

(define-public (schedule-maintenance
  (vehicle-id uint)
  (maintenance-type (string-ascii 50))
  (description (string-ascii 200))
  (cost uint)
  (parts-replaced (string-ascii 100))
)
  (let
    (
      (maintenance-id (var-get next-maintenance-id))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (current-time stacks-block-height)
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      {
        vehicle-id: vehicle-id,
        maintenance-type: maintenance-type,
        description: description,
        cost: cost,
        performed-by: tx-sender,
        performed-at: current-time,
        next-due: (+ current-time u1000),
        parts-replaced: parts-replaced
      }
    )
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        last-maintenance: current-time,
        maintenance-due: (+ current-time u1000),
        status: status-available
      })
    )
    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)
  )
)

(define-public (update-vehicle-battery (vehicle-id uint) (battery-level uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (asserts! (<= battery-level (get battery-capacity vehicle)) err-invalid-status)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { current-battery: battery-level })
    )
    (ok true)
  )
)

(define-public (add-vehicle-insurance
  (vehicle-id uint)
  (policy-number (string-ascii 50))
  (provider (string-ascii 100))
  (expiry-date uint)
  (coverage-amount uint)
  (premium uint)
)
  (begin
    (asserts! (is-authorized-admin) err-unauthorized)
    (asserts! (is-some (map-get? vehicles { vehicle-id: vehicle-id })) err-not-found)
    (map-set vehicle-insurance
      { vehicle-id: vehicle-id }
      {
        policy-number: policy-number,
        provider: provider,
        expiry-date: expiry-date,
        coverage-amount: coverage-amount,
        premium: premium
      }
    )
    (ok true)
  )
)

(define-public (retire-vehicle (vehicle-id uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-authorized-admin) err-unauthorized)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: status-retired })
    )
    (var-set total-fleet-count (- (var-get total-fleet-count) u1))
    (ok true)
  )
)

;; title: fleet-management-and-maintenance-system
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

