;; title: pool-permit-manager
;; version: 1.0.0
;; summary: Pool permit management system for construction and operation licensing
;; description: Manages pool permits, safety inspections, and operation licensing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-approved (err u105))
(define-constant err-no-inspection (err u106))

;; Permit status constants
(define-constant status-pending u1)
(define-constant status-approved u2)
(define-constant status-denied u3)
(define-constant status-expired u4)

;; Inspection result constants
(define-constant inspection-passed u1)
(define-constant inspection-failed u2)

;; Data Variables
(define-data-var permit-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var license-counter uint u0)

;; Data Maps
(define-map permits
    { permit-id: (string-ascii 50) }
    {
        applicant: principal,
        property-address: (string-utf8 200),
        pool-type: (string-ascii 50),
        applied-at: uint,
        status: uint,
        reviewed-by: (optional principal),
        reviewed-at: (optional uint)
    }
)

(define-map inspections
    { inspection-id: (string-ascii 50) }
    {
        permit-id: (string-ascii 50),
        inspector: principal,
        scheduled-date: uint,
        conducted-date: (optional uint),
        result: (optional uint),
        notes: (string-utf8 500)
    }
)

(define-map licenses
    { permit-id: (string-ascii 50) }
    {
        issued-at: uint,
        expires-at: uint,
        license-number: (string-ascii 50),
        issued-by: principal,
        valid: bool
    }
)

(define-map authorized-inspectors
    { inspector: principal }
    { authorized: bool, added-at: uint }
)

(define-map permit-inspections
    { permit-id: (string-ascii 50) }
    { inspection-id: (string-ascii 50), completed: bool }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-inspector (inspector principal))
    (default-to false (get authorized (map-get? authorized-inspectors { inspector: inspector })))
)

;; Public Functions
(define-public (apply-permit
    (permit-id (string-ascii 50))
    (property-address (string-utf8 200))
    (pool-type (string-ascii 50)))
    (begin
        (asserts! (is-none (map-get? permits { permit-id: permit-id })) err-already-exists)
        (map-set permits
            { permit-id: permit-id }
            {
                applicant: tx-sender,
                property-address: property-address,
                pool-type: pool-type,
                applied-at: block-height,
                status: status-pending,
                reviewed-by: none,
                reviewed-at: none
            }
        )
        (var-set permit-counter (+ (var-get permit-counter) u1))
        (ok true)
    )
)

(define-public (approve-permit (permit-id (string-ascii 50)))
    (let ((permit (unwrap! (map-get? permits { permit-id: permit-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (map-set permits
            { permit-id: permit-id }
            (merge permit {
                status: status-approved,
                reviewed-by: (some tx-sender),
                reviewed-at: (some block-height)
            })
        )
        (ok true)
    )
)

(define-public (deny-permit (permit-id (string-ascii 50)))
    (let ((permit (unwrap! (map-get? permits { permit-id: permit-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (map-set permits
            { permit-id: permit-id }
            (merge permit {
                status: status-denied,
                reviewed-by: (some tx-sender),
                reviewed-at: (some block-height)
            })
        )
        (ok true)
    )
)

(define-public (schedule-inspection
    (inspection-id (string-ascii 50))
    (permit-id (string-ascii 50))
    (scheduled-date uint)
    (notes (string-utf8 500)))
    (let ((permit (unwrap! (map-get? permits { permit-id: permit-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit) status-approved) err-not-approved)
        (asserts! (is-none (map-get? inspections { inspection-id: inspection-id })) err-already-exists)
        (map-set inspections
            { inspection-id: inspection-id }
            {
                permit-id: permit-id,
                inspector: tx-sender,
                scheduled-date: scheduled-date,
                conducted-date: none,
                result: none,
                notes: notes
            }
        )
        (map-set permit-inspections
            { permit-id: permit-id }
            { inspection-id: inspection-id, completed: false }
        )
        (var-set inspection-counter (+ (var-get inspection-counter) u1))
        (ok true)
    )
)

(define-public (conduct-inspection
    (inspection-id (string-ascii 50))
    (result uint))
    (let (
        (inspection (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
        (permit-id (get permit-id inspection))
    )
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (<= result inspection-failed) err-invalid-status)
        (map-set inspections
            { inspection-id: inspection-id }
            (merge inspection {
                conducted-date: (some block-height),
                result: (some result)
            })
        )
        (map-set permit-inspections
            { permit-id: permit-id }
            { inspection-id: inspection-id, completed: true }
        )
        (ok true)
    )
)

(define-public (issue-license
    (permit-id (string-ascii 50))
    (license-number (string-ascii 50))
    (validity-days uint))
    (let (
        (permit (unwrap! (map-get? permits { permit-id: permit-id }) err-not-found))
        (permit-inspection (unwrap! (map-get? permit-inspections { permit-id: permit-id }) err-no-inspection))
    )
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit) status-approved) err-not-approved)
        (asserts! (get completed permit-inspection) err-no-inspection)
        (map-set licenses
            { permit-id: permit-id }
            {
                issued-at: block-height,
                expires-at: (+ block-height validity-days),
                license-number: license-number,
                issued-by: tx-sender,
                valid: true
            }
        )
        (var-set license-counter (+ (var-get license-counter) u1))
        (ok true)
    )
)

(define-public (revoke-license (permit-id (string-ascii 50)))
    (let ((license (unwrap! (map-get? licenses { permit-id: permit-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (map-set licenses
            { permit-id: permit-id }
            (merge license { valid: false })
        )
        (ok true)
    )
)

(define-public (authorize-inspector (inspector principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-inspectors
            { inspector: inspector }
            { authorized: true, added-at: block-height }
        )
        (ok true)
    )
)

(define-public (revoke-inspector (inspector principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-inspectors
            { inspector: inspector }
            { authorized: false, added-at: block-height }
        )
        (ok true)
    )
)

;; Read-Only Functions
(define-read-only (get-permit-info (permit-id (string-ascii 50)))
    (ok (unwrap! (map-get? permits { permit-id: permit-id }) err-not-found))
)

(define-read-only (get-inspection-details (inspection-id (string-ascii 50)))
    (ok (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
)

(define-read-only (get-license-status (permit-id (string-ascii 50)))
    (ok (unwrap! (map-get? licenses { permit-id: permit-id }) err-not-found))
)

(define-read-only (is-inspector-authorized (inspector principal))
    (ok (is-authorized-inspector inspector))
)

(define-read-only (get-total-permits)
    (ok (var-get permit-counter))
)

(define-read-only (get-total-inspections)
    (ok (var-get inspection-counter))
)

(define-read-only (get-total-licenses)
    (ok (var-get license-counter))
)

(define-read-only (get-permit-inspection (permit-id (string-ascii 50)))
    (ok (unwrap! (map-get? permit-inspections { permit-id: permit-id }) err-not-found))
)

