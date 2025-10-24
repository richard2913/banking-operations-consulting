;; title: workflow-optimizer
;; version: 1.0.0
;; summary: Banking operations workflow optimization platform
;; description: Smart contract for managing process optimization workflows with efficiency tracking and technology integration

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))

(define-data-var workflow-nonce uint u0)

(define-map workflows
  { workflow-id: uint }
  {
    client: principal,
    process-name: (string-ascii 100),
    efficiency-score: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: uint
  }
)

(define-map optimization-metrics
  { workflow-id: uint }
  {
    baseline-time: uint,
    optimized-time: uint,
    cost-reduction: uint,
    technology-score: uint
  }
)

(define-public (create-workflow (client principal) (process-name (string-ascii 100)))
  (let
    (
      (workflow-id (+ (var-get workflow-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set workflows
      { workflow-id: workflow-id }
      {
        client: client,
        process-name: process-name,
        efficiency-score: u0,
        status: "pending",
        created-at: stacks-block-height,
        completed-at: u0
      }
    )
    (var-set workflow-nonce workflow-id)
    (ok workflow-id)
  )
)

(define-public (update-metrics (workflow-id uint) (baseline-time uint) (optimized-time uint) (cost-reduction uint) (tech-score uint))
  (let
    (
      (workflow (unwrap! (map-get? workflows { workflow-id: workflow-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set optimization-metrics
      { workflow-id: workflow-id }
      {
        baseline-time: baseline-time,
        optimized-time: optimized-time,
        cost-reduction: cost-reduction,
        technology-score: tech-score
      }
    )
    (ok true)
  )
)

(define-public (complete-workflow (workflow-id uint) (final-efficiency uint))
  (let
    (
      (workflow (unwrap! (map-get? workflows { workflow-id: workflow-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set workflows
      { workflow-id: workflow-id }
      (merge workflow {
        efficiency-score: final-efficiency,
        status: "completed",
        completed-at: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-read-only (get-workflow (workflow-id uint))
  (ok (map-get? workflows { workflow-id: workflow-id }))
)

(define-read-only (get-metrics (workflow-id uint))
  (ok (map-get? optimization-metrics { workflow-id: workflow-id }))
)

(define-read-only (get-workflow-count)
  (ok (var-get workflow-nonce))
)
