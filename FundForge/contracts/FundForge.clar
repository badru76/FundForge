;; FundForge Campaign Smart Contract
;; Define error constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u200))
(define-constant ERR-CAMPAIGN-ALREADY-BACKED (err u201))
(define-constant ERR-WALLET-INSUFFICIENT (err u202))
(define-constant ERR-CAMPAIGN-INACTIVE (err u203))
(define-constant ERR-FUNDING-PERIOD-ACTIVE (err u204))

;; Define data maps
(define-map campaigns 
  { campaign-id: uint }
  {
    creator: principal,
    backer: (optional principal),
    target-amount: uint,
    reward-percentage: uint,
    duration: uint,
    launch-block: (optional uint),
    state: (string-ascii 20)
  }
)

(define-map creator-wallets principal uint)

;; Initialize campaign counter
(define-data-var campaign-counter uint u0)

;; Define functions
(define-public (launch-campaign (target-amount uint) (reward-percentage uint) (duration uint))
  (let ((campaign-id (+ (var-get campaign-counter) u1)))
    (map-set campaigns 
      { campaign-id: campaign-id }
      {
        creator: tx-sender,
        backer: none,
        target-amount: target-amount,
        reward-percentage: reward-percentage,
        duration: duration,
        launch-block: none,
        state: "SEEKING"
      }
    )
    (var-set campaign-counter campaign-id)
    (ok campaign-id)
  )
)

(define-public (back-campaign (campaign-id uint))
  (let (
    (campaign (unwrap! (map-get? campaigns { campaign-id: campaign-id }) ERR-CAMPAIGN-INACTIVE))
    (backer-wallet (default-to u0 (map-get? creator-wallets tx-sender)))
  )
    (asserts! (is-none (get backer campaign)) ERR-CAMPAIGN-ALREADY-BACKED)
    (asserts! (>= backer-wallet (get target-amount campaign)) ERR-WALLET-INSUFFICIENT)
    
    (map-set campaigns { campaign-id: campaign-id }
      (merge campaign { 
        backer: (some tx-sender),
        launch-block: (some stacks-block-height),
        state: "FUNDED"
      })
    )
    (map-set creator-wallets tx-sender (- backer-wallet (get target-amount campaign)))
    (map-set creator-wallets (get creator campaign) (+ (default-to u0 (map-get? creator-wallets (get creator campaign))) (get target-amount campaign)))
    (ok true)
  )
)

(define-public (claim-rewards (campaign-id uint))
  (let (
    (campaign (unwrap! (map-get? campaigns { campaign-id: campaign-id }) ERR-CAMPAIGN-INACTIVE))
    (creator-wallet (default-to u0 (map-get? creator-wallets tx-sender)))
    (reward-amount (+ (get target-amount campaign) (/ (* (get target-amount campaign) (get reward-percentage campaign)) u100)))
  )
    (asserts! (is-eq (get creator campaign) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get state campaign) "FUNDED") ERR-CAMPAIGN-INACTIVE)
    (asserts! (>= (- stacks-block-height (unwrap! (get launch-block campaign) ERR-CAMPAIGN-INACTIVE)) (get duration campaign)) ERR-FUNDING-PERIOD-ACTIVE)
    (asserts! (>= creator-wallet reward-amount) ERR-WALLET-INSUFFICIENT)
    
    (map-set creator-wallets tx-sender (- creator-wallet reward-amount))
    (map-set creator-wallets (unwrap! (get backer campaign) ERR-CAMPAIGN-INACTIVE) (+ (default-to u0 (map-get? creator-wallets (unwrap! (get backer campaign) ERR-CAMPAIGN-INACTIVE))) reward-amount))
    (map-set campaigns { campaign-id: campaign-id } (merge campaign { state: "COMPLETED" }))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-campaign (campaign-id uint))
  (map-get? campaigns { campaign-id: campaign-id })
)

(define-read-only (get-wallet-balance (user principal))
  (default-to u0 (map-get? creator-wallets user))
)

;; Helper function to get current block height
(define-read-only (get-current-block-height)
  stacks-block-height
)