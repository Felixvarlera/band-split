;; Band Split - Music Royalty Distribution Contract
;; Automatically distributes NFT royalties among band members

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PERCENTAGE (err u101))
(define-constant ERR-MEMBER-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-DISTRIBUTION-FAILED (err u104))
(define-constant ERR-ALREADY-MEMBER (err u105))

;; Data Variables
(define-data-var band-name (string-ascii 50) "")
(define-data-var total-members uint u0)
(define-data-var contract-balance uint u0)

;; Data Maps
(define-map band-members 
  principal 
  {
    name: (string-ascii 30),
    percentage: uint,
    total-earned: uint,
    is-active: bool
  }
)

(define-map member-list uint principal)

;; Read-only functions

;; Get band information
(define-read-only (get-band-info)
  {
    name: (var-get band-name),
    total-members: (var-get total-members),
    contract-balance: (var-get contract-balance)
  }
)

;; Get member details
(define-read-only (get-member-info (member principal))
  (map-get? band-members member)
)

;; Get member by index
(define-read-only (get-member-by-index (index uint))
  (map-get? member-list index)
)

;; Check if address is a band member
(define-read-only (is-band-member (member principal))
  (is-some (map-get? band-members member))
)

;; Get contract balance
(define-read-only (get-balance)
  (var-get contract-balance)
)

;; Private functions

;; Validate percentage (must be between 1 and 100)
(define-private (is-valid-percentage (percentage uint))
  (and (>= percentage u1) (<= percentage u100))
)

;; Update contract balance
(define-private (update-balance (amount uint))
  (var-set contract-balance (+ (var-get contract-balance) amount))
)

;; Public functions

;; Initialize band (only contract owner)
(define-public (initialize-band (name (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set band-name name)
    (ok true)
  )
)

;; Add band member (only contract owner)
(define-public (add-member (member principal) (name (string-ascii 30)) (percentage uint))
  (let 
    (
      (current-members (var-get total-members))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-percentage percentage) ERR-INVALID-PERCENTAGE)
    (asserts! (is-none (map-get? band-members member)) ERR-ALREADY-MEMBER)
    
    ;; Add member to maps
    (map-set band-members member {
      name: name,
      percentage: percentage,
      total-earned: u0,
      is-active: true
    })
    
    (map-set member-list current-members member)
    (var-set total-members (+ current-members u1))
    (ok true)
  )
)

;; Update member percentage (only contract owner)
(define-public (update-member-percentage (member principal) (new-percentage uint))
  (let 
    (
      (member-data (unwrap! (map-get? band-members member) ERR-MEMBER-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-percentage new-percentage) ERR-INVALID-PERCENTAGE)
    
    (map-set band-members member (merge member-data { percentage: new-percentage }))
    (ok true)
  )
)

;; Deactivate member (only contract owner)
(define-public (deactivate-member (member principal))
  (let 
    (
      (member-data (unwrap! (map-get? band-members member) ERR-MEMBER-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    
    (map-set band-members member (merge member-data { is-active: false }))
    (ok true)
  )
)

;; Receive royalty payment
(define-public (receive-royalty)
  (let 
    (
      (amount (stx-get-balance tx-sender))
    )
    (asserts! (> amount u0) ERR-INSUFFICIENT-BALANCE)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (update-balance amount)
    (ok amount)
  )
)

;; Distribute royalties to all active members
(define-public (distribute-royalties)
  (let 
    (
      (balance (var-get contract-balance))
    )
    (asserts! (> balance u0) ERR-INSUFFICIENT-BALANCE)
    
    ;; Use fold to distribute to all members
    (fold distribute-to-member-fold 
      (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9) ;; Support up to 10 members
      { total-amount: balance, success: true })
    
    (var-set contract-balance u0)
    (ok true)
  )
)

;; Helper function for fold-based distribution
(define-private (distribute-to-member-fold (index uint) (acc { total-amount: uint, success: bool }))
  (if (get success acc)
    (match (map-get? member-list index)
      member-principal
      (match (map-get? band-members member-principal)
        member-data
        (if (get is-active member-data)
          (let 
            (
              (member-share (/ (* (get total-amount acc) (get percentage member-data)) u100))
              (updated-earnings (+ (get total-earned member-data) member-share))
            )
            ;; Transfer share to member
            (match (as-contract (stx-transfer? member-share tx-sender member-principal))
              success-result
              (begin
                ;; Update member's total earnings
                (map-set band-members member-principal 
                  (merge member-data { total-earned: updated-earnings }))
                acc ;; Continue with success
              )
              error-result
              { total-amount: (get total-amount acc), success: false } ;; Mark as failed
            )
          )
          acc ;; Skip inactive member, continue
        )
        acc ;; Member data not found, continue
      )
      acc ;; Member principal not found, continue
    )
    acc ;; Already failed, pass through
  )
)

;; Emergency withdraw (only contract owner)
(define-public (emergency-withdraw)
  (let 
    (
      (balance (var-get contract-balance))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> balance u0) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? balance tx-sender CONTRACT-OWNER)))
    (var-set contract-balance u0)
    (ok balance)
  )
)

;; Get total percentage allocated (for validation)
(define-read-only (get-total-percentage)
  (fold calculate-total-percentage-iter 
    (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9) ;; Support up to 10 members
    u0)
)

(define-private (calculate-total-percentage-iter (index uint) (total uint))
  (match (map-get? member-list index)
    member-principal
    (match (map-get? band-members member-principal)
      member-data
      (if (get is-active member-data)
        (+ total (get percentage member-data))
        total
      )
      total
    )
    total
  )
)