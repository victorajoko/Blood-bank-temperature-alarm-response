;; title: blood-bank-alarm-responder
;; version: 1.0.0
;; summary: Blood storage safety platform for temperature alarm response
;; description: Respond to temperature alarms, assess product viability, document excursions, coordinate corrective actions, and ensure transfusion safety

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-assessed (err u104))
(define-constant err-unit-quarantined (err u105))
(define-constant err-not-quarantined (err u106))
(define-constant err-invalid-severity (err u107))

;; Alarm severity levels
(define-constant severity-minor u1)
(define-constant severity-moderate u2)
(define-constant severity-critical u3)

;; Unit status codes
(define-constant status-normal u1)
(define-constant status-under-review u2)
(define-constant status-quarantined u3)
(define-constant status-approved u4)
(define-constant status-discarded u5)

;; Viability assessment results
(define-constant viable-safe u1)
(define-constant viable-marginal u2)
(define-constant viable-unsafe u3)

;; Data Variables
(define-data-var alarm-counter uint u0)
(define-data-var action-counter uint u0)
(define-data-var total-units-affected uint u0)
(define-data-var total-units-discarded uint u0)

;; Data Maps

;; Temperature alarm events
(define-map alarm-events
  { alarm-id: uint }
  {
    equipment-id: (string-ascii 100),
    reported-by: principal,
    reported-at: uint,
    severity: uint,
    temperature-recorded: int,
    duration-minutes: uint,
    description: (string-ascii 500),
    resolved: bool,
    resolved-at: (optional uint)
  }
)

;; Blood units affected by alarms
(define-map affected-units
  { unit-id: (string-ascii 50) }
  {
    alarm-id: uint,
    product-type: (string-ascii 100),
    donation-date: uint,
    expiration-date: uint,
    current-status: uint,
    assessed: bool,
    viability-result: (optional uint),
    assessed-by: (optional principal),
    assessed-at: (optional uint),
    notes: (optional (string-ascii 300))
  }
)

;; Viability assessments
(define-map viability-assessments
  { assessment-id: uint, unit-id: (string-ascii 50) }
  {
    alarm-id: uint,
    assessor: principal,
    assessment-date: uint,
    viability-determination: uint,
    temperature-exposure: int,
    exposure-duration: uint,
    product-condition: (string-ascii 200),
    recommendation: (string-ascii 300),
    approved-for-use: bool
  }
)

;; Corrective actions
(define-map corrective-actions
  { action-id: uint }
  {
    alarm-id: uint,
    action-type: (string-ascii 100),
    description: (string-ascii 400),
    responsible-party: principal,
    created-at: uint,
    completed: bool,
    completed-at: (optional uint),
    effectiveness: (optional (string-ascii 200))
  }
)

;; Equipment tracking
(define-map equipment-status
  { equipment-id: (string-ascii 100) }
  {
    alarm-count: uint,
    last-alarm-date: uint,
    maintenance-required: bool,
    operational: bool
  }
)

;; Public Functions

;; Create a temperature alarm event
(define-public (create-alarm-event 
    (equipment-id (string-ascii 100))
    (severity uint)
    (temperature int)
    (duration uint)
    (description (string-ascii 500)))
  (let
    (
      (new-alarm-id (+ (var-get alarm-counter) u1))
      (current-time block-height)
    )
    (asserts! (or (is-eq severity severity-minor) 
                  (is-eq severity severity-moderate)
                  (is-eq severity severity-critical)) err-invalid-severity)
    
    ;; Create alarm event
    (map-set alarm-events
      { alarm-id: new-alarm-id }
      {
        equipment-id: equipment-id,
        reported-by: tx-sender,
        reported-at: current-time,
        severity: severity,
        temperature-recorded: temperature,
        duration-minutes: duration,
        description: description,
        resolved: false,
        resolved-at: none
      }
    )
    
    ;; Update equipment status
    (let
      (
        (equip-status (default-to
          { alarm-count: u0, last-alarm-date: u0, maintenance-required: false, operational: true }
          (map-get? equipment-status { equipment-id: equipment-id })
        ))
      )
      (map-set equipment-status
        { equipment-id: equipment-id }
        {
          alarm-count: (+ (get alarm-count equip-status) u1),
          last-alarm-date: current-time,
          maintenance-required: (is-eq severity severity-critical),
          operational: (not (is-eq severity severity-critical))
        }
      )
    )
    
    (var-set alarm-counter new-alarm-id)
    (ok new-alarm-id)
  )
)

;; Add blood units affected by an alarm
(define-public (add-affected-unit
    (unit-id (string-ascii 50))
    (alarm-id uint)
    (product-type (string-ascii 100))
    (donation-date uint)
    (expiration-date uint))
  (let
    (
      (alarm (unwrap! (map-get? alarm-events { alarm-id: alarm-id }) err-not-found))
    )
    (map-set affected-units
      { unit-id: unit-id }
      {
        alarm-id: alarm-id,
        product-type: product-type,
        donation-date: donation-date,
        expiration-date: expiration-date,
        current-status: status-under-review,
        assessed: false,
        viability-result: none,
        assessed-by: none,
        assessed-at: none,
        notes: none
      }
    )
    
    (var-set total-units-affected (+ (var-get total-units-affected) u1))
    (ok true)
  )
)

;; Assess unit viability
(define-public (assess-unit-viability
    (unit-id (string-ascii 50))
    (viability uint)
    (product-condition (string-ascii 200))
    (recommendation (string-ascii 300))
    (approve bool))
  (let
    (
      (unit (unwrap! (map-get? affected-units { unit-id: unit-id }) err-not-found))
      (alarm (unwrap! (map-get? alarm-events { alarm-id: (get alarm-id unit) }) err-not-found))
      (current-time block-height)
      (assessment-id (+ (var-get alarm-counter) u1))
    )
    (asserts! (not (get assessed unit)) err-already-assessed)
    
    ;; Create viability assessment
    (map-set viability-assessments
      { assessment-id: assessment-id, unit-id: unit-id }
      {
        alarm-id: (get alarm-id unit),
        assessor: tx-sender,
        assessment-date: current-time,
        viability-determination: viability,
        temperature-exposure: (get temperature-recorded alarm),
        exposure-duration: (get duration-minutes alarm),
        product-condition: product-condition,
        recommendation: recommendation,
        approved-for-use: approve
      }
    )
    
    ;; Update unit status
    (map-set affected-units
      { unit-id: unit-id }
      (merge unit {
        assessed: true,
        viability-result: (some viability),
        assessed-by: (some tx-sender),
        assessed-at: (some current-time),
        current-status: (if approve status-approved status-quarantined)
      })
    )
    
    ;; Track discarded units
    (if (not approve)
      (var-set total-units-discarded (+ (var-get total-units-discarded) u1))
      true
    )
    
    (ok true)
  )
)

;; Quarantine a unit
(define-public (quarantine-unit (unit-id (string-ascii 50)) (notes (string-ascii 300)))
  (let
    (
      (unit (unwrap! (map-get? affected-units { unit-id: unit-id }) err-not-found))
    )
    (asserts! (not (is-eq (get current-status unit) status-discarded)) err-invalid-status)
    
    (map-set affected-units
      { unit-id: unit-id }
      (merge unit {
        current-status: status-quarantined,
        notes: (some notes)
      })
    )
    (ok true)
  )
)

;; Approve unit for use after assessment
(define-public (approve-for-use (unit-id (string-ascii 50)))
  (let
    (
      (unit (unwrap! (map-get? affected-units { unit-id: unit-id }) err-not-found))
    )
    (asserts! (get assessed unit) err-not-found)
    (asserts! (is-eq (get current-status unit) status-quarantined) err-not-quarantined)
    (asserts! (is-eq (unwrap! (get viability-result unit) err-not-found) viable-safe) err-invalid-status)
    
    (map-set affected-units
      { unit-id: unit-id }
      (merge unit { current-status: status-approved })
    )
    (ok true)
  )
)

;; Discard unsafe unit
(define-public (discard-unit (unit-id (string-ascii 50)) (reason (string-ascii 300)))
  (let
    (
      (unit (unwrap! (map-get? affected-units { unit-id: unit-id }) err-not-found))
    )
    (map-set affected-units
      { unit-id: unit-id }
      (merge unit {
        current-status: status-discarded,
        notes: (some reason)
      })
    )
    (var-set total-units-discarded (+ (var-get total-units-discarded) u1))
    (ok true)
  )
)

;; Document corrective action
(define-public (document-corrective-action
    (alarm-id uint)
    (action-type (string-ascii 100))
    (description (string-ascii 400)))
  (let
    (
      (new-action-id (+ (var-get action-counter) u1))
      (current-time block-height)
      (alarm (unwrap! (map-get? alarm-events { alarm-id: alarm-id }) err-not-found))
    )
    (map-set corrective-actions
      { action-id: new-action-id }
      {
        alarm-id: alarm-id,
        action-type: action-type,
        description: description,
        responsible-party: tx-sender,
        created-at: current-time,
        completed: false,
        completed-at: none,
        effectiveness: none
      }
    )
    
    (var-set action-counter new-action-id)
    (ok new-action-id)
  )
)

;; Complete corrective action
(define-public (complete-corrective-action (action-id uint) (effectiveness (string-ascii 200)))
  (let
    (
      (action (unwrap! (map-get? corrective-actions { action-id: action-id }) err-not-found))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender (get responsible-party action)) err-unauthorized)
    
    (map-set corrective-actions
      { action-id: action-id }
      (merge action {
        completed: true,
        completed-at: (some current-time),
        effectiveness: (some effectiveness)
      })
    )
    (ok true)
  )
)

;; Resolve alarm event
(define-public (resolve-alarm (alarm-id uint))
  (let
    (
      (alarm (unwrap! (map-get? alarm-events { alarm-id: alarm-id }) err-not-found))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set alarm-events
      { alarm-id: alarm-id }
      (merge alarm {
        resolved: true,
        resolved-at: (some current-time)
      })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get alarm event details
(define-read-only (get-alarm-event (alarm-id uint))
  (ok (map-get? alarm-events { alarm-id: alarm-id }))
)

;; Get unit status
(define-read-only (get-unit-status (unit-id (string-ascii 50)))
  (ok (map-get? affected-units { unit-id: unit-id }))
)

;; Get viability assessment
(define-read-only (get-viability-assessment (assessment-id uint) (unit-id (string-ascii 50)))
  (ok (map-get? viability-assessments { assessment-id: assessment-id, unit-id: unit-id }))
)

;; Get corrective action
(define-read-only (get-corrective-action (action-id uint))
  (ok (map-get? corrective-actions { action-id: action-id }))
)

;; Get equipment status
(define-read-only (get-equipment-status (equipment-id (string-ascii 100)))
  (ok (map-get? equipment-status { equipment-id: equipment-id }))
)

;; Check if unit is safe for transfusion
(define-read-only (is-unit-safe (unit-id (string-ascii 50)))
  (let
    (
      (unit (unwrap! (map-get? affected-units { unit-id: unit-id }) err-not-found))
    )
    (ok (is-eq (get current-status unit) status-approved))
  )
)

;; Get total units affected
(define-read-only (get-total-affected-units)
  (ok (var-get total-units-affected))
)

;; Get total units discarded
(define-read-only (get-total-discarded-units)
  (ok (var-get total-units-discarded))
)

;; Get alarm statistics
(define-read-only (get-alarm-statistics)
  (ok {
    total-alarms: (var-get alarm-counter),
    total-affected-units: (var-get total-units-affected),
    total-discarded-units: (var-get total-units-discarded),
    total-actions: (var-get action-counter)
  })
)

