;; Leftover Screw Anxiety Index Contract
;; Measures worry about mystery parts after furniture assembly completion

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-invalid-session (err u101))
(define-constant err-invalid-anxiety-level (err u102))
(define-constant err-session-not-found (err u103))
(define-constant err-invalid-screw-count (err u104))
(define-constant err-session-exists (err u105))
(define-constant max-anxiety-level u100)
(define-constant max-screw-count u1000)

;; Data Variables
(define-data-var total-sessions uint u0)
(define-data-var total-leftover-screws uint u0)
(define-data-var global-anxiety-sum uint u0)

;; Data Maps
;; Map for storing anxiety session data
(define-map anxiety-sessions
  { session-id: uint, user: principal }
  {
    leftover-screws: uint,
    anxiety-level: uint,
    furniture-type: (string-ascii 50),
    timestamp: uint,
    completion-time: uint,
    resolved: bool
  }
)

;; Map for tracking user statistics
(define-map user-stats
  { user: principal }
  {
    total-sessions: uint,
    total-anxiety: uint,
    highest-anxiety: uint,
    total-screws: uint,
    last-session-id: uint
  }
)

;; Map for session existence check
(define-map session-exists
  { session-id: uint, user: principal }
  { exists: bool }
)

;; Private Functions
(define-private (validate-anxiety-level (level uint))
  (<= level max-anxiety-level)
)

(define-private (validate-screw-count (count uint))
  (<= count max-screw-count)
)

(define-private (session-exists-check (session-id uint) (user principal))
  (default-to false (get exists (map-get? session-exists { session-id: session-id, user: user })))
)

;; Public Functions

;; Record a new anxiety session
(define-public (record-anxiety 
    (leftover-screws uint)
    (anxiety-level uint)
    (furniture-type (string-ascii 50))
    (completion-time uint))
  (let
    (
      (caller tx-sender)
      (session-id (+ (var-get total-sessions) u1))
    )
    ;; Validate inputs
    (asserts! (validate-anxiety-level anxiety-level) err-invalid-anxiety-level)
    (asserts! (validate-screw-count leftover-screws) err-invalid-screw-count)
    
    ;; Store session data
    (map-set anxiety-sessions
      { session-id: session-id, user: caller }
      {
        leftover-screws: leftover-screws,
        anxiety-level: anxiety-level,
        furniture-type: furniture-type,
        timestamp: stacks-block-height,
        completion-time: completion-time,
        resolved: false
      }
    )
    
    ;; Mark session as existing
    (map-set session-exists
      { session-id: session-id, user: caller }
      { exists: true }
    )
    
    ;; Update user statistics
    (match (map-get? user-stats { user: caller })
      existing-stats
        (map-set user-stats
          { user: caller }
          {
            total-sessions: (+ (get total-sessions existing-stats) u1),
            total-anxiety: (+ (get total-anxiety existing-stats) anxiety-level),
            highest-anxiety: (if (> anxiety-level (get highest-anxiety existing-stats))
                               anxiety-level
                               (get highest-anxiety existing-stats)),
            total-screws: (+ (get total-screws existing-stats) leftover-screws),
            last-session-id: session-id
          }
        )
      ;; First session for user
      (map-set user-stats
        { user: caller }
        {
          total-sessions: u1,
          total-anxiety: anxiety-level,
          highest-anxiety: anxiety-level,
          total-screws: leftover-screws,
          last-session-id: session-id
        }
      )
    )
    
    ;; Update global counters
    (var-set total-sessions session-id)
    (var-set total-leftover-screws (+ (var-get total-leftover-screws) leftover-screws))
    (var-set global-anxiety-sum (+ (var-get global-anxiety-sum) anxiety-level))
    
    (ok session-id)
  )
)

;; Update anxiety level for existing session
(define-public (update-anxiety-level (session-id uint) (new-anxiety-level uint))
  (let
    (
      (caller tx-sender)
      (session-data (unwrap! (map-get? anxiety-sessions { session-id: session-id, user: caller })
                              err-session-not-found))
      (old-anxiety (get anxiety-level session-data))
    )
    ;; Validate
    (asserts! (validate-anxiety-level new-anxiety-level) err-invalid-anxiety-level)
    (asserts! (session-exists-check session-id caller) err-session-not-found)
    
    ;; Update session
    (map-set anxiety-sessions
      { session-id: session-id, user: caller }
      (merge session-data { anxiety-level: new-anxiety-level })
    )
    
    ;; Update user stats
    (match (map-get? user-stats { user: caller })
      stats
        (map-set user-stats
          { user: caller }
          (merge stats 
            {
              total-anxiety: (+ (- (get total-anxiety stats) old-anxiety) new-anxiety-level),
              highest-anxiety: (if (> new-anxiety-level (get highest-anxiety stats))
                                 new-anxiety-level
                                 (get highest-anxiety stats))
            }
          )
        )
      false
    )
    
    ;; Update global sum
    (var-set global-anxiety-sum (+ (- (var-get global-anxiety-sum) old-anxiety) new-anxiety-level))
    
    (ok true)
  )
)

;; Mark session as resolved
(define-public (resolve-session (session-id uint))
  (let
    (
      (caller tx-sender)
      (session-data (unwrap! (map-get? anxiety-sessions { session-id: session-id, user: caller })
                              err-session-not-found))
    )
    (asserts! (session-exists-check session-id caller) err-session-not-found)
    
    (map-set anxiety-sessions
      { session-id: session-id, user: caller }
      (merge session-data { resolved: true })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get session anxiety data
(define-read-only (get-session-anxiety (session-id uint) (user principal))
  (ok (map-get? anxiety-sessions { session-id: session-id, user: user }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

;; Get user's average anxiety
(define-read-only (get-user-average-anxiety (user principal))
  (match (map-get? user-stats { user: user })
    stats
      (let
        (
          (total (get total-anxiety stats))
          (count (get total-sessions stats))
        )
        (if (> count u0)
          (ok (/ total count))
          (ok u0)
        )
      )
    (ok u0)
  )
)

;; Get global average anxiety
(define-read-only (get-global-average-anxiety)
  (let
    (
      (total (var-get global-anxiety-sum))
      (count (var-get total-sessions))
    )
    (if (> count u0)
      (ok (/ total count))
      (ok u0)
    )
  )
)

;; Get total sessions count
(define-read-only (get-total-sessions)
  (ok (var-get total-sessions))
)

;; Get total leftover screws
(define-read-only (get-total-leftover-screws)
  (ok (var-get total-leftover-screws))
)

;; Calculate anxiety score (weighted by screws and level)
(define-read-only (calculate-anxiety-score (session-id uint) (user principal))
  (match (map-get? anxiety-sessions { session-id: session-id, user: user })
    session
      (let
        (
          (screws (get leftover-screws session))
          (level (get anxiety-level session))
          ;; Score = (screws * 10) + (level * 5)
          (score (+ (* screws u10) (* level u5)))
        )
        (ok score)
      )
    err-session-not-found
  )
)

;; Check if session exists
(define-read-only (check-session-exists (session-id uint) (user principal))
  (ok (session-exists-check session-id user))
)

;; Get user's last session
(define-read-only (get-last-session (user principal))
  (match (map-get? user-stats { user: user })
    stats
      (get-session-anxiety (get last-session-id stats) user)
    (ok none)
  )
)

;; title: leftover-screw-anxiety-index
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

