;; Presence Ghosting Detector
;; Resolves phantom motion events caused by your own past automations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-event-not-found (err u201))
(define-constant err-invalid-sensor (err u202))
(define-constant err-already-marked (err u203))
(define-constant err-sensitivity-range (err u204))
(define-constant err-conflict-not-found (err u205))
(define-constant max-sensor-name-length u64)
(define-constant default-sensitivity u50)
(define-constant max-sensitivity u100)

;; Data Variables
(define-data-var event-counter uint u0)
(define-data-var ghost-event-count uint u0)
(define-data-var conflict-counter uint u0)
(define-data-var global-sensitivity uint default-sensitivity)
(define-data-var detection-enabled bool true)

;; Data Maps
(define-map motion-events
  { event-id: uint }
  {
    sensor-name: (string-ascii 64),
    detected-at: uint,
    is-ghost: bool,
    confidence-score: uint,
    resolved: bool,
    triggered-by: (optional uint)
  }
)

(define-map sensor-registry
  { sensor-name: (string-ascii 64) }
  {
    location: (string-ascii 64),
    registered-at: uint,
    total-events: uint,
    ghost-events: uint,
    is-active: bool,
    sensitivity: uint
  }
)

(define-map automation-conflicts
  { conflict-id: uint }
  {
    event-id-a: uint,
    event-id-b: uint,
    detected-at: uint,
    conflict-type: (string-ascii 32),
    resolved: bool,
    resolution-method: (optional (string-ascii 64))
  }
)

(define-map ghost-patterns
  { pattern-id: uint }
  {
    sensor-name: (string-ascii 64),
    time-window: uint,
    occurrence-count: uint,
    probability: uint
  }
)

;; Private Functions
(define-private (is-valid-sensor-name (name (string-ascii 64)))
  (> (len name) u0)
)

(define-private (increment-event-counter)
  (let ((current (var-get event-counter)))
    (var-set event-counter (+ current u1))
    current
  )
)

(define-private (increment-ghost-counter)
  (let ((current (var-get ghost-event-count)))
    (var-set ghost-event-count (+ current u1))
    current
  )
)

(define-private (increment-conflict-counter)
  (let ((current (var-get conflict-counter)))
    (var-set conflict-counter (+ current u1))
    current
  )
)

(define-private (calculate-confidence (sensor-sensitivity uint) (time-delta uint))
  (if (< time-delta u10)
    (/ (* sensor-sensitivity u120) u100)
    sensor-sensitivity
  )
)

;; Read-Only Functions
(define-read-only (get-motion-event (event-id uint))
  (map-get? motion-events { event-id: event-id })
)

(define-read-only (get-sensor-info (sensor-name (string-ascii 64)))
  (map-get? sensor-registry { sensor-name: sensor-name })
)

(define-read-only (get-conflict (conflict-id uint))
  (map-get? automation-conflicts { conflict-id: conflict-id })
)

(define-read-only (get-ghost-pattern (pattern-id uint))
  (map-get? ghost-patterns { pattern-id: pattern-id })
)

(define-read-only (get-event-counter)
  (ok (var-get event-counter))
)

(define-read-only (get-ghost-event-count)
  (ok (var-get ghost-event-count))
)

(define-read-only (get-global-sensitivity)
  (ok (var-get global-sensitivity))
)

(define-read-only (is-detection-enabled)
  (ok (var-get detection-enabled))
)

(define-read-only (calculate-ghost-probability (event-id uint))
  (match (map-get? motion-events { event-id: event-id })
    event-data
      (ok (if (get is-ghost event-data)
        u100
        (get confidence-score event-data)
      ))
    (err err-event-not-found)
  )
)

;; Public Functions
(define-public (register-sensor (sensor-name (string-ascii 64)) (location (string-ascii 64)))
  (begin
    (asserts! (is-valid-sensor-name sensor-name) err-invalid-sensor)
    (asserts! (is-none (map-get? sensor-registry { sensor-name: sensor-name })) err-already-marked)
    
    (map-set sensor-registry
      { sensor-name: sensor-name }
      {
        location: location,
        registered-at: stacks-block-height,
        total-events: u0,
        ghost-events: u0,
        is-active: true,
        sensitivity: (var-get global-sensitivity)
      }
    )
    (ok true)
  )
)

(define-public (log-motion-event (sensor-name (string-ascii 64)) (triggered-by (optional uint)))
  (let
    (
      (event-id (increment-event-counter))
      (sensor (unwrap! (map-get? sensor-registry { sensor-name: sensor-name }) err-invalid-sensor))
      (confidence (calculate-confidence (get sensitivity sensor) u5))
    )
    (asserts! (var-get detection-enabled) err-owner-only)
    (asserts! (get is-active sensor) err-invalid-sensor)
    
    (map-set motion-events
      { event-id: event-id }
      {
        sensor-name: sensor-name,
        detected-at: stacks-block-height,
        is-ghost: false,
        confidence-score: confidence,
        resolved: false,
        triggered-by: triggered-by
      }
    )
    
    (map-set sensor-registry
      { sensor-name: sensor-name }
      (merge sensor { total-events: (+ (get total-events sensor) u1) })
    )
    (ok event-id)
  )
)

(define-public (mark-as-ghost (event-id uint))
  (let
    (
      (event (unwrap! (map-get? motion-events { event-id: event-id }) err-event-not-found))
      (sensor (unwrap! (map-get? sensor-registry { sensor-name: (get sensor-name event) }) err-invalid-sensor))
    )
    (asserts! (not (get is-ghost event)) err-already-marked)
    
    (map-set motion-events
      { event-id: event-id }
      (merge event { is-ghost: true, resolved: true })
    )
    
    (map-set sensor-registry
      { sensor-name: (get sensor-name event) }
      (merge sensor { ghost-events: (+ (get ghost-events sensor) u1) })
    )
    
    (increment-ghost-counter)
    (ok true)
  )
)

(define-public (resolve-conflict (event-id-a uint) (event-id-b uint) (conflict-type (string-ascii 32)))
  (let
    (
      (conflict-id (increment-conflict-counter))
      (event-a (unwrap! (map-get? motion-events { event-id: event-id-a }) err-event-not-found))
      (event-b (unwrap! (map-get? motion-events { event-id: event-id-b }) err-event-not-found))
    )
    (map-set automation-conflicts
      { conflict-id: conflict-id }
      {
        event-id-a: event-id-a,
        event-id-b: event-id-b,
        detected-at: stacks-block-height,
        conflict-type: conflict-type,
        resolved: false,
        resolution-method: none
      }
    )
    (ok conflict-id)
  )
)

(define-public (update-sensitivity (sensor-name (string-ascii 64)) (new-sensitivity uint))
  (let
    (
      (sensor (unwrap! (map-get? sensor-registry { sensor-name: sensor-name }) err-invalid-sensor))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-sensitivity max-sensitivity) err-sensitivity-range)
    
    (map-set sensor-registry
      { sensor-name: sensor-name }
      (merge sensor { sensitivity: new-sensitivity })
    )
    (ok true)
  )
)

(define-public (update-global-sensitivity (new-sensitivity uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-sensitivity max-sensitivity) err-sensitivity-range)
    (var-set global-sensitivity new-sensitivity)
    (ok true)
  )
)

(define-public (toggle-detection)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set detection-enabled (not (var-get detection-enabled)))
    (ok (var-get detection-enabled))
  )
)

(define-public (clear-ghost-events (event-id uint))
  (let
    (
      (event (unwrap! (map-get? motion-events { event-id: event-id }) err-event-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get is-ghost event) err-event-not-found)
    
    (map-set motion-events
      { event-id: event-id }
      (merge event { resolved: true })
    )
    (ok true)
  )
)

(define-public (deactivate-sensor (sensor-name (string-ascii 64)))
  (let
    (
      (sensor (unwrap! (map-get? sensor-registry { sensor-name: sensor-name }) err-invalid-sensor))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set sensor-registry
      { sensor-name: sensor-name }
      (merge sensor { is-active: false })
    )
    (ok true)
  )
)

;; title: presence-ghosting-detector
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

