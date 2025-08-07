;; Massage Establishment Permitting Contract
;; Manages permits for massage therapy businesses and spas

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-PERMIT (err u201))
(define-constant ERR-PERMIT-EXPIRED (err u202))
(define-constant ERR-INVALID-INPUT (err u203))
(define-constant ERR-ESTABLISHMENT-EXISTS (err u204))

;; Data Variables
(define-data-var next-permit-id uint u1)
(define-data-var permit-fee uint u1000000)

;; Data Maps
(define-map permits
  { permit-id: uint }
  {
    establishment: principal,
    business-name: (string-ascii 100),
    permit-type: (string-ascii 50),
    issue-date: uint,
    expiration-date: uint,
    status: (string-ascii 20),
    compliance-score: uint
  }
)

(define-map establishment-permits
  { establishment: principal }
  { permit-id: uint }
)

(define-map inspections
  { permit-id: uint, inspection-id: uint }
  {
    inspector: principal,
    inspection-date: uint,
    score: uint,
    notes: (string-ascii 500),
    passed: bool
  }
)

(define-map inspection-counters
  { permit-id: uint }
  { count: uint }
)

(define-map authorized-inspectors
  { inspector: principal }
  { authorized: bool }
)

;; Authorization Functions
(define-public (add-authorized-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-inspectors { inspector: inspector } { authorized: true }))
  )
)

(define-public (remove-authorized-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-inspectors { inspector: inspector } { authorized: false }))
  )
)

;; Permit Management Functions
(define-public (issue-permit (establishment principal) (business-name (string-ascii 100)) (permit-type (string-ascii 50)) (expiration-date uint))
  (let
    (
      (permit-id (var-get next-permit-id))
      (current-block block-height)
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> expiration-date current-block) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? establishment-permits { establishment: establishment })) ERR-ESTABLISHMENT-EXISTS)

    (map-set permits
      { permit-id: permit-id }
      {
        establishment: establishment,
        business-name: business-name,
        permit-type: permit-type,
        issue-date: current-block,
        expiration-date: expiration-date,
        status: "active",
        compliance-score: u100
      }
    )

    (map-set establishment-permits
      { establishment: establishment }
      { permit-id: permit-id }
    )

    (map-set inspection-counters
      { permit-id: permit-id }
      { count: u0 }
    )

    (var-set next-permit-id (+ permit-id u1))
    (ok permit-id)
  )
)

(define-public (conduct-inspection (permit-id uint) (score uint) (notes (string-ascii 500)) (passed bool))
  (let
    (
      (permit-data (unwrap! (map-get? permits { permit-id: permit-id }) ERR-INVALID-PERMIT))
      (inspection-count (default-to u0 (get count (map-get? inspection-counters { permit-id: permit-id }))))
      (new-inspection-id (+ inspection-count u1))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= score u100) ERR-INVALID-INPUT)

    (map-set inspections
      { permit-id: permit-id, inspection-id: new-inspection-id }
      {
        inspector: tx-sender,
        inspection-date: block-height,
        score: score,
        notes: notes,
        passed: passed
      }
    )

    (map-set inspection-counters
      { permit-id: permit-id }
      { count: new-inspection-id }
    )

    (map-set permits
      { permit-id: permit-id }
      (merge permit-data {
        compliance-score: score,
        status: (if passed "active" "suspended")
      })
    )

    (ok new-inspection-id)
  )
)

(define-public (renew-permit (permit-id uint) (new-expiration-date uint))
  (let
    (
      (permit-data (unwrap! (map-get? permits { permit-id: permit-id }) ERR-INVALID-PERMIT))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> new-expiration-date block-height) ERR-INVALID-INPUT)
    (asserts! (>= (get compliance-score permit-data) u70) ERR-INVALID-INPUT)

    (ok (map-set permits
      { permit-id: permit-id }
      (merge permit-data {
        expiration-date: new-expiration-date,
        status: "active"
      })
    ))
  )
)

(define-public (suspend-permit (permit-id uint))
  (let
    (
      (permit-data (unwrap! (map-get? permits { permit-id: permit-id }) ERR-INVALID-PERMIT))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)

    (ok (map-set permits
      { permit-id: permit-id }
      (merge permit-data { status: "suspended" })
    ))
  )
)

(define-public (reactivate-permit (permit-id uint))
  (let
    (
      (permit-data (unwrap! (map-get? permits { permit-id: permit-id }) ERR-INVALID-PERMIT))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (get expiration-date permit-data) block-height) ERR-PERMIT-EXPIRED)
    (asserts! (>= (get compliance-score permit-data) u70) ERR-INVALID-INPUT)

    (ok (map-set permits
      { permit-id: permit-id }
      (merge permit-data { status: "active" })
    ))
  )
)

;; Read-only Functions
(define-read-only (get-permit (permit-id uint))
  (map-get? permits { permit-id: permit-id })
)

(define-read-only (get-establishment-permit (establishment principal))
  (match (map-get? establishment-permits { establishment: establishment })
    permit-info (map-get? permits { permit-id: (get permit-id permit-info) })
    none
  )
)

(define-read-only (get-inspection (permit-id uint) (inspection-id uint))
  (map-get? inspections { permit-id: permit-id, inspection-id: inspection-id })
)

(define-read-only (is-permit-valid (permit-id uint))
  (match (map-get? permits { permit-id: permit-id })
    permit-data
      (and
        (is-eq (get status permit-data) "active")
        (> (get expiration-date permit-data) block-height)
      )
    false
  )
)

(define-read-only (is-authorized-inspector (inspector principal))
  (default-to false (get authorized (map-get? authorized-inspectors { inspector: inspector })))
)

(define-read-only (get-permit-fee)
  (var-get permit-fee)
)

;; Initialize contract
(map-set authorized-inspectors { inspector: CONTRACT-OWNER } { authorized: true })
