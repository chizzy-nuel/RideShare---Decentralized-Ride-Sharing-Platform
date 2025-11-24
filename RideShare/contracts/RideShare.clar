;; RideShare - Decentralized Ride-Sharing Platform
;; Driver-rider matching, fare calculation, and reputation system

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-ride-active (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-rating (err u105))

(define-constant min-driver-rating u350)
(define-constant platform-fee-percent u15)

(define-data-var next-ride-id uint u1)
(define-data-var next-driver-id uint u1)
(define-data-var total-rides uint u0)
(define-data-var total-earnings uint u0)

(define-map rides
  uint
  {
    rider: principal,
    driver: (optional principal),
    pickup-location: (string-ascii 128),
    dropoff-location: (string-ascii 128),
    fare: uint,
    distance: uint,
    status: (string-ascii 16),
    requested-at: uint,
    started-at: (optional uint),
    completed-at: (optional uint)
  }
)

(define-map drivers
  uint
  {
    wallet: principal,
    name: (string-ascii 64),
    vehicle-type: (string-ascii 32),
    license-plate: (string-ascii 16),
    rating: uint,
    total-rides: uint,
    total-earned: uint,
    active: bool,
    verified: bool,
    joined-at: uint
  }
)

(define-map driver-lookup principal uint)

(define-map rider-profiles
  principal
  {
    name: (string-ascii 64),
    rating: uint,
    total-rides: uint,
    total-spent: uint,
    joined-at: uint
  }
)

(define-map ride-ratings
  uint
  {
    ride-id: uint,
    rider-rating: (optional uint),
    driver-rating: (optional uint),
    rider-comment: (optional (string-ascii 256)),
    driver-comment: (optional (string-ascii 256))
  }
)

(define-map surge-pricing
  (string-ascii 64)
  {
    multiplier: uint,
    active: bool,
    updated-at: uint
  }
)

(define-public (register-driver
    (name (string-ascii 64))
    (vehicle-type (string-ascii 32))
    (license-plate (string-ascii 16)))
  (let ((driver-id (var-get next-driver-id)))
    (asserts! (is-none (map-get? driver-lookup tx-sender)) err-invalid-status)

    (map-set drivers driver-id {
      wallet: tx-sender,
      name: name,
      vehicle-type: vehicle-type,
      license-plate: license-plate,
      rating: u500,
      total-rides: u0,
      total-earned: u0,
      active: true,
      verified: false,
      joined-at: block-height
    })

    (map-set driver-lookup tx-sender driver-id)
    (var-set next-driver-id (+ driver-id u1))

    (print {event: "driver-registered", driver-id: driver-id, wallet: tx-sender})
    (ok driver-id)
  )
)

(define-public (register-rider (name (string-ascii 64)))
  (begin
    (asserts! (is-none (map-get? rider-profiles tx-sender)) err-invalid-status)

    (map-set rider-profiles tx-sender {
      name: name,
      rating: u500,
      total-rides: u0,
      total-spent: u0,
      joined-at: block-height
    })

    (print {event: "rider-registered", rider: tx-sender})
    (ok true)
  )
)

(define-public (request-ride
    (pickup (string-ascii 128))
    (dropoff (string-ascii 128))
    (distance uint))
  (let (
    (ride-id (var-get next-ride-id))
    (base-fare (calculate-fare distance))
  )
    (asserts! (is-some (map-get? rider-profiles tx-sender)) err-not-found)

    (map-set rides ride-id {
      rider: tx-sender,
      driver: none,
      pickup-location: pickup,
      dropoff-location: dropoff,
      fare: base-fare,
      distance: distance,
      status: "requested",
      requested-at: block-height,
      started-at: none,
      completed-at: none
    })

    (var-set next-ride-id (+ ride-id u1))

    (print {event: "ride-requested", ride-id: ride-id, rider: tx-sender, fare: base-fare})
    (ok ride-id)
  )
)

(define-public (accept-ride (ride-id uint))
  (let (
    (ride (unwrap! (map-get? rides ride-id) err-not-found))
    (driver-id (unwrap! (map-get? driver-lookup tx-sender) err-not-found))
    (driver (unwrap! (map-get? drivers driver-id) err-not-found))
  )
    (asserts! (is-eq (get status ride) "requested") err-ride-active)
    (asserts! (get active driver) err-unauthorized)
    (asserts! (get verified driver) err-unauthorized)

    (map-set rides ride-id
      (merge ride {
        driver: (some tx-sender),
        status: "accepted"
      }))

    (print {event: "ride-accepted", ride-id: ride-id, driver: tx-sender})
    (ok true)
  )
)

(define-public (start-ride (ride-id uint))
  (let ((ride (unwrap! (map-get? rides ride-id) err-not-found)))
    (asserts! (is-some (get driver ride)) err-not-found)
    (asserts! (is-eq (unwrap-panic (get driver ride)) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status ride) "accepted") err-ride-active)

    (map-set rides ride-id
      (merge ride {
        status: "in-progress",
        started-at: (some block-height)
      }))

    (print {event: "ride-started", ride-id: ride-id})
    (ok true)
  )
)

(define-public (complete-ride (ride-id uint))
  (let (
    (ride (unwrap! (map-get? rides ride-id) err-not-found))
    (driver-id (unwrap! (map-get? driver-lookup tx-sender) err-not-found))
    (driver (unwrap! (map-get? drivers driver-id) err-not-found))
    (platform-fee (/ (* (get fare ride) platform-fee-percent) u100))
    (driver-earnings (- (get fare ride) platform-fee))
  )
    (asserts! (is-eq (unwrap-panic (get driver ride)) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status ride) "in-progress") err-ride-active)

    (map-set rides ride-id
      (merge ride {
        status: "completed",
        completed-at: (some block-height)
      }))

    (map-set drivers driver-id
      (merge driver {
        total-rides: (+ (get total-rides driver) u1),
        total-earned: (+ (get total-earned driver) driver-earnings)
      }))

    (let ((rider (unwrap! (map-get? rider-profiles (get rider ride)) err-not-found)))
      (map-set rider-profiles (get rider ride)
        (merge rider {
          total-rides: (+ (get total-rides rider) u1),
          total-spent: (+ (get total-spent rider) (get fare ride))
        }))
    )

    (var-set total-rides (+ (var-get total-rides) u1))
    (var-set total-earnings (+ (var-get total-earnings) (get fare ride)))

    (print {event: "ride-completed", ride-id: ride-id, earnings: driver-earnings})
    (ok true)
  )
)

(define-public (rate-ride (ride-id uint) (rating uint) (comment (string-ascii 256)))
  (let ((ride (unwrap! (map-get? rides ride-id) err-not-found)))
    (asserts! (or (is-eq (get rider ride) tx-sender)
                  (is-eq (unwrap-panic (get driver ride)) tx-sender)) err-unauthorized)
    (asserts! (is-eq (get status ride) "completed") err-invalid-status)
    (asserts! (<= rating u500) err-insufficient-rating)

    (let ((existing-rating (default-to
          {ride-id: ride-id, rider-rating: none, driver-rating: none, rider-comment: none, driver-comment: none}
          (map-get? ride-ratings ride-id))))

      (if (is-eq (get rider ride) tx-sender)
        (map-set ride-ratings ride-id
          (merge existing-rating {
            driver-rating: (some rating),
            rider-comment: (some comment)
          }))
        (map-set ride-ratings ride-id
          (merge existing-rating {
            rider-rating: (some rating),
            driver-comment: (some comment)
          }))
      )
    )

    (print {event: "ride-rated", ride-id: ride-id, rating: rating})
    (ok true)
  )
)

(define-public (cancel-ride (ride-id uint))
  (let ((ride (unwrap! (map-get? rides ride-id) err-not-found)))
    (asserts! (is-eq (get rider ride) tx-sender) err-unauthorized)
    (asserts! (or (is-eq (get status ride) "requested") (is-eq (get status ride) "accepted")) err-ride-active)

    (map-set rides ride-id (merge ride {status: "cancelled"}))

    (print {event: "ride-cancelled", ride-id: ride-id})
    (ok true)
  )
)

(define-public (verify-driver (driver-id uint))
  (let ((driver (unwrap! (map-get? drivers driver-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set drivers driver-id (merge driver {verified: true}))

    (print {event: "driver-verified", driver-id: driver-id})
    (ok true)
  )
)

(define-private (calculate-fare (distance uint))
  (+ u1000 (* distance u50))
)

(define-read-only (get-ride (ride-id uint))
  (map-get? rides ride-id)
)

(define-read-only (get-driver (driver-id uint))
  (map-get? drivers driver-id)
)

(define-read-only (get-rider-profile (rider principal))
  (map-get? rider-profiles rider)
)

(define-read-only (get-ride-rating (ride-id uint))
  (map-get? ride-ratings ride-id)
)

(define-read-only (get-platform-stats)
  (ok {
    total-rides: (var-get total-rides),
    total-earnings: (var-get total-earnings)
  })
)
