;; Patent Chain - Fractional IP Ownership with Licensing Automation
;; A smart contract for managing fractional intellectual property ownership and automated licensing

;; ============================================================================
;; CONSTANTS AND ERROR CODES
;; ============================================================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PATENT_NOT_FOUND (err u101))
(define-constant ERR_INSUFFICIENT_FUNDS (err u102))
(define-constant ERR_INVALID_PERCENTAGE (err u103))
(define-constant ERR_PATENT_ALREADY_EXISTS (err u104))
(define-constant ERR_LICENSE_NOT_FOUND (err u105))
(define-constant ERR_LICENSE_EXPIRED (err u106))
(define-constant ERR_INSUFFICIENT_SHARES (err u107))
(define-constant ERR_INVALID_DURATION (err u108))

;; ============================================================================
;; DATA VARIABLES
;; ============================================================================

(define-data-var next-patent-id uint u1)
(define-data-var next-license-id uint u1)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points

;; ============================================================================
;; DATA MAPS
;; ============================================================================

;; Patent registry
(define-map patents
  { patent-id: uint }
  {
    title: (string-ascii 256),
    description: (string-ascii 512),
    creator: principal,
    total-shares: uint,
    license-price-per-share: uint,
    created-at: uint,
    is-active: bool
  }
)

;; Fractional ownership tracking
(define-map patent-ownership
  { patent-id: uint, owner: principal }
  { shares: uint }
)

;; License tracking
(define-map licenses
  {
    license-id: uint
  }
  {
    patent-id: uint,
    licensee: principal,
    shares-licensed: uint,
    price-paid: uint,
    start-block: uint,
    duration-blocks: uint,
    is-active: bool
  }
)

;; Reputation system
(define-map user-reputation
  { user: principal }
  {
    total-patents-created: uint,
    total-licenses-purchased: uint,
    total-revenue-earned: uint,
    total-spent: uint,
    reputation-score: uint,
    last-updated: uint
  }
)

;; Patent revenue tracking
(define-map patent-revenue
  { patent-id: uint }
  { total-earned: uint, total-licenses: uint }
)

;; ============================================================================
;; READ-ONLY FUNCTIONS
;; ============================================================================

;; Get patent information
(define-read-only (get-patent (patent-id uint))
  (map-get? patents { patent-id: patent-id })
)

;; Get ownership information
(define-read-only (get-ownership (patent-id uint) (owner principal))
  (default-to u0 (get shares (map-get? patent-ownership { patent-id: patent-id, owner: owner })))
)

;; Get license information
(define-read-only (get-license (license-id uint))
  (map-get? licenses { license-id: license-id })
)

;; Get user reputation
(define-read-only (get-reputation (user principal))
  (default-to 
    {
      total-patents-created: u0,
      total-licenses-purchased: u0,
      total-revenue-earned: u0,
      total-spent: u0,
      reputation-score: u1000, ;; Starting score of 1000
      last-updated: u0
    }
    (map-get? user-reputation { user: user })
  )
)

;; Get patent revenue statistics
(define-read-only (get-patent-revenue (patent-id uint))
  (default-to 
    { total-earned: u0, total-licenses: u0 }
    (map-get? patent-revenue { patent-id: patent-id })
  )
)

;; Check if license is currently valid
(define-read-only (is-license-valid (license-id uint))
  (match (map-get? licenses { license-id: license-id })
    license-data 
    (and 
      (get is-active license-data)
      (< stacks-block-height (+ (get start-block license-data) (get duration-blocks license-data)))
    )
    false
  )
)

;; Calculate reputation score based on activity
(define-read-only (calculate-reputation-score (user principal))
  (let ((rep (get-reputation user)))
    (+ u1000 ;; Base score
       (* (get total-patents-created rep) u50) ;; +50 per patent
       (* (get total-licenses-purchased rep) u25) ;; +25 per license
       (/ (get total-revenue-earned rep) u1000000) ;; +1 per 1M microSTX earned
    )
  )
)

;; ============================================================================
;; PRIVATE FUNCTIONS
;; ============================================================================

;; Update user reputation
(define-private (update-reputation (user principal) (patents-delta uint) (licenses-delta uint) (revenue-delta uint) (spent-delta uint))
  (let ((current-rep (get-reputation user)))
    (map-set user-reputation
      { user: user }
      {
        total-patents-created: (+ (get total-patents-created current-rep) patents-delta),
        total-licenses-purchased: (+ (get total-licenses-purchased current-rep) licenses-delta),
        total-revenue-earned: (+ (get total-revenue-earned current-rep) revenue-delta),
        total-spent: (+ (get total-spent current-rep) spent-delta),
        reputation-score: (calculate-reputation-score user),
        last-updated: stacks-block-height
      }
    )
  )
)

;; Distribute licensing revenue to patent owners
(define-private (distribute-revenue (patent-id uint) (total-amount uint))
  (match (get-patent patent-id)
    patent-data
    (let ((platform-fee (/ (* total-amount (var-get platform-fee-percentage)) u10000))
          (owner-revenue (- total-amount platform-fee)))
      ;; Update patent revenue tracking
      (match (map-get? patent-revenue { patent-id: patent-id })
        current-revenue
        (map-set patent-revenue
          { patent-id: patent-id }
          {
            total-earned: (+ (get total-earned current-revenue) owner-revenue),
            total-licenses: (+ (get total-licenses current-revenue) u1)
          }
        )
        (map-set patent-revenue
          { patent-id: patent-id }
          { total-earned: owner-revenue, total-licenses: u1 }
        )
      )
      (ok owner-revenue)
    )
    (err u0)
  )
)

;; ============================================================================
;; PUBLIC FUNCTIONS
;; ============================================================================

;; Register a new patent
(define-public (register-patent (title (string-ascii 256)) (description (string-ascii 512)) (total-shares uint) (license-price-per-share uint))
  (let ((patent-id (var-get next-patent-id)))
    (asserts! (> total-shares u0) ERR_INVALID_PERCENTAGE)
    (asserts! (> license-price-per-share u0) ERR_INVALID_PERCENTAGE)
    
    ;; Create patent record
    (map-set patents
      { patent-id: patent-id }
      {
        title: title,
        description: description,
        creator: tx-sender,
        total-shares: total-shares,
        license-price-per-share: license-price-per-share,
        created-at: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Assign full ownership to creator
    (map-set patent-ownership
      { patent-id: patent-id, owner: tx-sender }
      { shares: total-shares }
    )
    
    ;; Update creator's reputation
    (update-reputation tx-sender u1 u0 u0 u0)
    
    ;; Increment patent ID
    (var-set next-patent-id (+ patent-id u1))
    
    (ok patent-id)
  )
)

;; Transfer patent shares
(define-public (transfer-shares (patent-id uint) (recipient principal) (shares uint))
  (let ((current-shares (get-ownership patent-id tx-sender)))
    (asserts! (>= current-shares shares) ERR_INSUFFICIENT_SHARES)
    (asserts! (> shares u0) ERR_INVALID_PERCENTAGE)
    
    ;; Update sender's shares
    (if (> current-shares shares)
      (map-set patent-ownership
        { patent-id: patent-id, owner: tx-sender }
        { shares: (- current-shares shares) }
      )
      (map-delete patent-ownership { patent-id: patent-id, owner: tx-sender })
    )
    
    ;; Update recipient's shares
    (let ((recipient-current-shares (get-ownership patent-id recipient)))
      (map-set patent-ownership
        { patent-id: patent-id, owner: recipient }
        { shares: (+ recipient-current-shares shares) }
      )
    )
    
    (ok true)
  )
)

;; Purchase a license
(define-public (purchase-license (patent-id uint) (shares-to-license uint) (duration-blocks uint))
  (match (get-patent patent-id)
    patent-data
    (begin
      (asserts! (get is-active patent-data) ERR_PATENT_NOT_FOUND)
      (asserts! (> shares-to-license u0) ERR_INVALID_PERCENTAGE)
      (asserts! (<= shares-to-license (get total-shares patent-data)) ERR_INSUFFICIENT_SHARES)
      (asserts! (> duration-blocks u0) ERR_INVALID_DURATION)
      
      (let ((total-cost (* shares-to-license (get license-price-per-share patent-data)))
            (license-id (var-get next-license-id)))
        
        ;; Transfer payment
        (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
        
        ;; Create license record
        (map-set licenses
          { license-id: license-id }
          {
            patent-id: patent-id,
            licensee: tx-sender,
            shares-licensed: shares-to-license,
            price-paid: total-cost,
            start-block: stacks-block-height,
            duration-blocks: duration-blocks,
            is-active: true
          }
        )
        
        ;; Distribute revenue
        (try! (distribute-revenue patent-id total-cost))
        
        ;; Update licensee's reputation
        (update-reputation tx-sender u0 u1 u0 total-cost)
        
        ;; Update patent creator's reputation with revenue
        (update-reputation (get creator patent-data) u0 u0 total-cost u0)
        
        ;; Increment license ID
        (var-set next-license-id (+ license-id u1))
        
        (ok license-id)
      )
    )
    ERR_PATENT_NOT_FOUND
  )
)

;; Claim revenue share (for patent owners)
(define-public (claim-revenue (patent-id uint))
  (match (get-patent patent-id)
    patent-data
    (let ((owner-shares (get-ownership patent-id tx-sender))
          (patent-rev (get-patent-revenue patent-id)))
      (asserts! (> owner-shares u0) ERR_NOT_AUTHORIZED)
      
      (let ((owner-percentage (/ (* owner-shares u10000) (get total-shares patent-data)))
            (claimable-amount (/ (* (get total-earned patent-rev) owner-percentage) u10000)))
        
        (asserts! (> claimable-amount u0) ERR_INSUFFICIENT_FUNDS)
        
        ;; Transfer revenue share
        (try! (as-contract (stx-transfer? claimable-amount tx-sender tx-sender)))
        
        ;; Reset patent revenue (simplified - in production, track claimed amounts)
        (map-set patent-revenue
          { patent-id: patent-id }
          { total-earned: u0, total-licenses: (get total-licenses patent-rev) }
        )
        
        (ok claimable-amount)
      )
    )
    ERR_PATENT_NOT_FOUND
  )
)

;; Deactivate a license (by licensee or after expiration)
(define-public (deactivate-license (license-id uint))
  (match (get-license license-id)
    license-data
    (begin
      (asserts! 
        (or 
          (is-eq tx-sender (get licensee license-data))
          (>= stacks-block-height (+ (get start-block license-data) (get duration-blocks license-data)))
        )
        ERR_NOT_AUTHORIZED
      )
      
      (map-set licenses
        { license-id: license-id }
        (merge license-data { is-active: false })
      )
      
      (ok true)
    )
    ERR_LICENSE_NOT_FOUND
  )
)

;; Admin function to update platform fee
(define-public (set-platform-fee (new-fee-percentage uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (<= new-fee-percentage u1000) ERR_INVALID_PERCENTAGE) ;; Max 10%
    (var-set platform-fee-percentage new-fee-percentage)
    (ok true)
  )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-patents: (- (var-get next-patent-id) u1),
    total-licenses: (- (var-get next-license-id) u1),
    platform-fee-percentage: (var-get platform-fee-percentage)
  }
)