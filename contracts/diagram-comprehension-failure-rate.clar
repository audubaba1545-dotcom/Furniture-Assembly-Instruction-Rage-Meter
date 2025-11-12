;; Diagram Comprehension Failure Rate Contract
;; Tracks when pictograms become abstract art during furniture assembly

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u200))
(define-constant err-invalid-step (err u201))
(define-constant err-invalid-severity (err u202))
(define-constant err-record-not-found (err u203))
(define-constant err-invalid-time (err u204))
(define-constant err-already-exists (err u205))
(define-constant max-severity-level u10)
(define-constant max-step-number u500)
(define-constant min-recovery-time u0)

;; Data Variables
(define-data-var total-attempts uint u0)
(define-data-var total-failures uint u0)
(define-data-var total-successes uint u0)
(define-data-var global-confusion-sum uint u0)

;; Data Maps

;; Map for storing comprehension attempts per step
(define-map step-attempts
  { step-number: uint, user: principal, attempt-id: uint }
  {
    success: bool,
    confusion-rating: uint,
    recovery-time: uint,
    diagram-type: (string-ascii 50),
    timestamp: uint,
    notes: (string-ascii 100)
  }
)

;; Map for tracking step statistics
(define-map step-stats
  { step-number: uint }
  {
    total-attempts: uint,
    total-failures: uint,
    total-confusion: uint,
    worst-confusion: uint
  }
)

;; Map for user comprehension profile
(define-map user-comprehension
  { user: principal }
  {
    total-attempts: uint,
    total-failures: uint,
    success-rate: uint,
    average-confusion: uint,
    worst-step: uint,
    total-recovery-time: uint,
    attempt-counter: uint
  }
)

;; Map for tracking attempt existence
(define-map attempt-registry
  { step-number: uint, user: principal, attempt-id: uint }
  { registered: bool }
)

;; Private Functions

(define-private (validate-severity (level uint))
  (<= level max-severity-level)
)

(define-private (validate-step-number (step uint))
  (and (> step u0) (<= step max-step-number))
)

(define-private (calculate-success-rate (failures uint) (total uint))
  (if (is-eq total u0)
    u100
    (let
      (
        (successes (- total failures))
        (rate (* (/ successes total) u100))
      )
      rate
    )
  )
)

;; Public Functions

;; Record a comprehension failure
(define-public (record-failure
    (step-number uint)
    (confusion-rating uint)
    (recovery-time uint)
    (diagram-type (string-ascii 50))
    (notes (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (user-data (default-to 
        { total-attempts: u0, total-failures: u0, success-rate: u100, 
          average-confusion: u0, worst-step: u0, total-recovery-time: u0, attempt-counter: u0 }
        (map-get? user-comprehension { user: caller })))
      (attempt-id (+ (get attempt-counter user-data) u1))
    )
    ;; Validate inputs
    (asserts! (validate-step-number step-number) err-invalid-step)
    (asserts! (validate-severity confusion-rating) err-invalid-severity)
    
    ;; Store attempt data
    (map-set step-attempts
      { step-number: step-number, user: caller, attempt-id: attempt-id }
      {
        success: false,
        confusion-rating: confusion-rating,
        recovery-time: recovery-time,
        diagram-type: diagram-type,
        timestamp: stacks-block-height,
        notes: notes
      }
    )
    
    ;; Register attempt
    (map-set attempt-registry
      { step-number: step-number, user: caller, attempt-id: attempt-id }
      { registered: true }
    )
    
    ;; Update step statistics
    (match (map-get? step-stats { step-number: step-number })
      existing
        (map-set step-stats
          { step-number: step-number }
          {
            total-attempts: (+ (get total-attempts existing) u1),
            total-failures: (+ (get total-failures existing) u1),
            total-confusion: (+ (get total-confusion existing) confusion-rating),
            worst-confusion: (if (> confusion-rating (get worst-confusion existing))
                               confusion-rating
                               (get worst-confusion existing))
          }
        )
      (map-set step-stats
        { step-number: step-number }
        {
          total-attempts: u1,
          total-failures: u1,
          total-confusion: confusion-rating,
          worst-confusion: confusion-rating
        }
      )
    )
    
    ;; Update user comprehension profile
    (let
      (
        (new-total-attempts (+ (get total-attempts user-data) u1))
        (new-total-failures (+ (get total-failures user-data) u1))
        (new-total-confusion (+ (get average-confusion user-data) confusion-rating))
      )
      (map-set user-comprehension
        { user: caller }
        {
          total-attempts: new-total-attempts,
          total-failures: new-total-failures,
          success-rate: (calculate-success-rate new-total-failures new-total-attempts),
          average-confusion: (/ new-total-confusion new-total-attempts),
          worst-step: step-number,
          total-recovery-time: (+ (get total-recovery-time user-data) recovery-time),
          attempt-counter: attempt-id
        }
      )
    )
    
    ;; Update global counters
    (var-set total-attempts (+ (var-get total-attempts) u1))
    (var-set total-failures (+ (var-get total-failures) u1))
    (var-set global-confusion-sum (+ (var-get global-confusion-sum) confusion-rating))
    
    (ok attempt-id)
  )
)

;; Record a comprehension success
(define-public (record-success
    (step-number uint)
    (diagram-type (string-ascii 50))
    (notes (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (user-data (default-to 
        { total-attempts: u0, total-failures: u0, success-rate: u100, 
          average-confusion: u0, worst-step: u0, total-recovery-time: u0, attempt-counter: u0 }
        (map-get? user-comprehension { user: caller })))
      (attempt-id (+ (get attempt-counter user-data) u1))
    )
    ;; Validate
    (asserts! (validate-step-number step-number) err-invalid-step)
    
    ;; Store success attempt
    (map-set step-attempts
      { step-number: step-number, user: caller, attempt-id: attempt-id }
      {
        success: true,
        confusion-rating: u0,
        recovery-time: u0,
        diagram-type: diagram-type,
        timestamp: stacks-block-height,
        notes: notes
      }
    )
    
    ;; Register attempt
    (map-set attempt-registry
      { step-number: step-number, user: caller, attempt-id: attempt-id }
      { registered: true }
    )
    
    ;; Update step statistics
    (match (map-get? step-stats { step-number: step-number })
      existing
        (map-set step-stats
          { step-number: step-number }
          (merge existing { total-attempts: (+ (get total-attempts existing) u1) })
        )
      (map-set step-stats
        { step-number: step-number }
        {
          total-attempts: u1,
          total-failures: u0,
          total-confusion: u0,
          worst-confusion: u0
        }
      )
    )
    
    ;; Update user profile
    (let
      (
        (new-total-attempts (+ (get total-attempts user-data) u1))
      )
      (map-set user-comprehension
        { user: caller }
        {
          total-attempts: new-total-attempts,
          total-failures: (get total-failures user-data),
          success-rate: (calculate-success-rate (get total-failures user-data) new-total-attempts),
          average-confusion: (get average-confusion user-data),
          worst-step: (get worst-step user-data),
          total-recovery-time: (get total-recovery-time user-data),
          attempt-counter: attempt-id
        }
      )
    )
    
    ;; Update global counters
    (var-set total-attempts (+ (var-get total-attempts) u1))
    (var-set total-successes (+ (var-get total-successes) u1))
    
    (ok attempt-id)
  )
)

;; Update failure severity
(define-public (update-failure-severity 
    (step-number uint)
    (attempt-id uint)
    (new-confusion-rating uint))
  (let
    (
      (caller tx-sender)
      (attempt-data (unwrap! 
        (map-get? step-attempts { step-number: step-number, user: caller, attempt-id: attempt-id })
        err-record-not-found))
      (old-rating (get confusion-rating attempt-data))
    )
    ;; Validate
    (asserts! (validate-severity new-confusion-rating) err-invalid-severity)
    (asserts! (not (get success attempt-data)) err-invalid-step)
    
    ;; Update attempt
    (map-set step-attempts
      { step-number: step-number, user: caller, attempt-id: attempt-id }
      (merge attempt-data { confusion-rating: new-confusion-rating })
    )
    
    ;; Update global confusion sum
    (var-set global-confusion-sum 
      (+ (- (var-get global-confusion-sum) old-rating) new-confusion-rating))
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get step attempt data
(define-read-only (get-step-attempt 
    (step-number uint)
    (user principal)
    (attempt-id uint))
  (ok (map-get? step-attempts { step-number: step-number, user: user, attempt-id: attempt-id }))
)

;; Get step statistics
(define-read-only (get-step-stats (step-number uint))
  (ok (map-get? step-stats { step-number: step-number }))
)

;; Get user comprehension profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-comprehension { user: user }))
)

;; Calculate failure rate for a specific step
(define-read-only (calculate-step-failure-rate (step-number uint))
  (match (map-get? step-stats { step-number: step-number })
    stats
      (let
        (
          (total (get total-attempts stats))
          (failures (get total-failures stats))
        )
        (if (> total u0)
          (ok (* (/ failures total) u100))
          (ok u0)
        )
      )
    (ok u0)
  )
)

;; Calculate global failure rate
(define-read-only (calculate-global-failure-rate)
  (let
    (
      (total (var-get total-attempts))
      (failures (var-get total-failures))
    )
    (if (> total u0)
      (ok (* (/ failures total) u100))
      (ok u0)
    )
  )
)

;; Get average confusion rating for step
(define-read-only (get-step-average-confusion (step-number uint))
  (match (map-get? step-stats { step-number: step-number })
    stats
      (let
        (
          (total-confusion (get total-confusion stats))
          (attempts (get total-attempts stats))
        )
        (if (> attempts u0)
          (ok (/ total-confusion attempts))
          (ok u0)
        )
      )
    (ok u0)
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-attempts: (var-get total-attempts),
    total-failures: (var-get total-failures),
    total-successes: (var-get total-successes),
    average-confusion: (if (> (var-get total-attempts) u0)
                         (/ (var-get global-confusion-sum) (var-get total-attempts))
                         u0)
  })
)

;; Get user success rate
(define-read-only (get-user-success-rate (user principal))
  (match (map-get? user-comprehension { user: user })
    profile
      (ok (get success-rate profile))
    (ok u100)
  )
)

;; Check if attempt is registered
(define-read-only (is-attempt-registered 
    (step-number uint)
    (user principal)
    (attempt-id uint))
  (ok (default-to false 
    (get registered (map-get? attempt-registry { step-number: step-number, user: user, attempt-id: attempt-id }))))
)

;; Get most difficult step globally
(define-read-only (get-most-difficult-step-stats (step-number uint))
  (match (map-get? step-stats { step-number: step-number })
    stats
      (ok {
        step: step-number,
        failure-rate: (unwrap-panic (calculate-step-failure-rate step-number)),
        average-confusion: (unwrap-panic (get-step-average-confusion step-number)),
        total-attempts: (get total-attempts stats)
      })
    err-record-not-found
  )
)

;; title: diagram-comprehension-failure-rate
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

