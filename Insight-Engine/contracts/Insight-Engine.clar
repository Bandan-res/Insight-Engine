;; Insight Engine - Real-time Analytics with Predictive Modeling
;; Built on Stacks Blockchain using Clarity

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-data (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var next-data-id uint u1)
(define-data-var next-model-id uint u1)
(define-data-var analytics-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
;; Store analytics data points
(define-map analytics-data
  { data-id: uint }
  {
    timestamp: uint,
    source: principal,
    data-type: (string-ascii 50),
    value: int,
    metadata: (string-ascii 500),
    block-height: uint
  }
)

;; Store predictive models
(define-map predictive-models
  { model-id: uint }
  {
    creator: principal,
    model-name: (string-ascii 100),
    algorithm-type: (string-ascii 50),
    parameters: (string-ascii 1000),
    accuracy-score: uint,
    created-at: uint,
    is-active: bool
  }
)

;; Store predictions
(define-map predictions
  { prediction-id: uint, model-id: uint }
  {
    predicted-value: int,
    confidence-level: uint,
    input-data-ids: (list 20 uint),
    timestamp: uint,
    predictor: principal
  }
)

;; Store authorized data providers
(define-map authorized-providers
  { provider: principal }
  { authorized: bool, reputation-score: uint }
)

;; Store aggregated insights
(define-map insights
  { insight-id: uint }
  {
    insight-type: (string-ascii 50),
    description: (string-ascii 500),
    data-range: { start-id: uint, end-id: uint },
    computed-value: int,
    reliability-score: uint,
    created-at: uint
  }
)

;; Private helper functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-provider (provider principal))
  (default-to false (get authorized (map-get? authorized-providers { provider: provider })))
)

(define-private (calculate-reputation-bonus (provider principal))
  (let ((reputation (default-to u0 (get reputation-score (map-get? authorized-providers { provider: provider })))))
    (if (> reputation u80)
        u10
        (if (> reputation u60)
            u5
            u0))))

(define-private (min-uint (a uint) (b uint))
  (if (<= a b) a b))

;; Public functions

;; Initialize contract (only owner)
(define-public (initialize)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    ;; Authorize contract owner as initial provider
    (map-set authorized-providers 
      { provider: contract-owner } 
      { authorized: true, reputation-score: u100 })
    (ok true)
  )
)

;; Authorize a data provider
(define-public (authorize-provider (provider principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (map-set authorized-providers 
      { provider: provider } 
      { authorized: true, reputation-score: u50 })
    (ok true)
  )
)

;; Submit analytics data
(define-public (submit-data (data-type (string-ascii 50)) (value int) (metadata (string-ascii 500)))
  (let ((data-id (var-get next-data-id)))
    (begin
      (asserts! (is-authorized-provider tx-sender) err-unauthorized)
      (asserts! (> (len data-type) u0) err-invalid-data)
      
      ;; Store the data
      (map-set analytics-data
        { data-id: data-id }
        {
          timestamp: stacks-block-height,
          source: tx-sender,
          data-type: data-type,
          value: value,
          metadata: metadata,
          block-height: stacks-block-height
        }
      )
      
      ;; Increment data ID counter
      (var-set next-data-id (+ data-id u1))
      
      ;; Update provider reputation
      (update-provider-reputation tx-sender u1)
      
      (ok data-id)
    )
  )
)

;; Create a predictive model
(define-public (create-model 
  (model-name (string-ascii 100)) 
  (algorithm-type (string-ascii 50)) 
  (parameters (string-ascii 1000))
  (accuracy-score uint))
  (let ((model-id (var-get next-model-id)))
    (begin
      (asserts! (> (len model-name) u0) err-invalid-data)
      (asserts! (<= accuracy-score u100) err-invalid-data)
      
      ;; Pay fee for model creation
      (try! (stx-transfer? (var-get analytics-fee) tx-sender contract-owner))
      
      (map-set predictive-models
        { model-id: model-id }
        {
          creator: tx-sender,
          model-name: model-name,
          algorithm-type: algorithm-type,
          parameters: parameters,
          accuracy-score: accuracy-score,
          created-at: stacks-block-height,
          is-active: true
        }
      )
      
      (var-set next-model-id (+ model-id u1))
      (ok model-id)
    )
  )
)

;; Make a prediction using a model
(define-public (make-prediction 
  (model-id uint) 
  (input-data-ids (list 20 uint)) 
  (predicted-value int) 
  (confidence-level uint))
  (let ((model (map-get? predictive-models { model-id: model-id })))
    (begin
      (asserts! (is-some model) err-not-found)
      (asserts! (get is-active (unwrap-panic model)) err-invalid-data)
      (asserts! (<= confidence-level u100) err-invalid-data)
      (asserts! (> (len input-data-ids) u0) err-invalid-data)
      
      (map-set predictions
        { prediction-id: stacks-block-height, model-id: model-id }
        {
          predicted-value: predicted-value,
          confidence-level: confidence-level,
          input-data-ids: input-data-ids,
          timestamp: stacks-block-height,
          predictor: tx-sender
        }
      )
      
      (ok true)
    )
  )
)

;; Generate insight from data range
(define-public (generate-insight 
  (insight-type (string-ascii 50)) 
  (description (string-ascii 500))
  (start-id uint) 
  (end-id uint) 
  (computed-value int))
  (let ((insight-id stacks-block-height))
    (begin
      (asserts! (is-authorized-provider tx-sender) err-unauthorized)
      (asserts! (< start-id end-id) err-invalid-data)
      (asserts! (> (len insight-type) u0) err-invalid-data)
      
      (map-set insights
        { insight-id: insight-id }
        {
          insight-type: insight-type,
          description: description,
          data-range: { start-id: start-id, end-id: end-id },
          computed-value: computed-value,
          reliability-score: (+ u70 (calculate-reputation-bonus tx-sender)),
          created-at: stacks-block-height
        }
      )
      
      (ok insight-id)
    )
  )
)

;; Update provider reputation (internal)
(define-private (update-provider-reputation (provider principal) (score-change uint))
  (let ((current-data (map-get? authorized-providers { provider: provider })))
    (match current-data
      provider-info 
        (map-set authorized-providers
          { provider: provider }
          (merge provider-info { reputation-score: (min-uint u100 (+ (get reputation-score provider-info) score-change)) })
        )
      false
    )
  )
)

;; Toggle model active status
(define-public (toggle-model-status (model-id uint))
  (let ((model (map-get? predictive-models { model-id: model-id })))
    (match model
      model-data
        (begin
          (asserts! (is-eq tx-sender (get creator model-data)) err-unauthorized)
          (map-set predictive-models
            { model-id: model-id }
            (merge model-data { is-active: (not (get is-active model-data)) })
          )
          (ok true)
        )
      err-not-found
    )
  )
)

;; Update analytics fee (owner only)
(define-public (update-fee (new-fee uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set analytics-fee new-fee)
    (ok true)
  )
)

;; Read-only functions

;; Get analytics data by ID
(define-read-only (get-analytics-data (data-id uint))
  (map-get? analytics-data { data-id: data-id })
)

;; Get model by ID
(define-read-only (get-model (model-id uint))
  (map-get? predictive-models { model-id: model-id })
)

;; Get prediction
(define-read-only (get-prediction (prediction-id uint) (model-id uint))
  (map-get? predictions { prediction-id: prediction-id, model-id: model-id })
)

;; Get insight
(define-read-only (get-insight (insight-id uint))
  (map-get? insights { insight-id: insight-id })
)

;; Check if provider is authorized
(define-read-only (is-provider-authorized (provider principal))
  (is-authorized-provider provider)
)

;; Get provider reputation
(define-read-only (get-provider-reputation (provider principal))
  (default-to u0 (get reputation-score (map-get? authorized-providers { provider: provider })))
)

;; Get current data ID counter
(define-read-only (get-next-data-id)
  (var-get next-data-id)
)

;; Get current model ID counter
(define-read-only (get-next-model-id)
  (var-get next-model-id)
)

;; Get analytics fee
(define-read-only (get-analytics-fee)
  (var-get analytics-fee)
)

;; Get contract info
(define-read-only (get-contract-info)
  {
    owner: contract-owner,
    next-data-id: (var-get next-data-id),
    next-model-id: (var-get next-model-id),
    analytics-fee: (var-get analytics-fee)
  }
)