;; BitGov - Bitcoin-Native DAO Governance Protocol on Stacks
;; A smart contract for decentralized community governance with proposal voting and treasury management

;; Constants
(define-constant PROTOCOL-OWNER tx-sender)
(define-constant VOTE-WINDOW u1008) ;; ~7 days in blocks
(define-constant MIN-STAKE-THRESHOLD u1000000) ;; Minimum tokens to create proposal
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-PROP (err u101))
(define-constant ERR-VOTE-CLOSED (err u102))
(define-constant ERR-DUPLICATE-VOTE (err u103))
(define-constant ERR-LOW-BALANCE (err u104))
(define-constant ERR-BAD-ACTION-TYPE (err u105))

;; Data Maps
(define-map governance-proposals
  { prop-id: uint }
  {
    creator: principal,
    prop-title: (string-ascii 256),
    prop-desc: (string-ascii 1024),
    yes-votes: uint,
    no-votes: uint,
    init-block: uint,
    final-block: uint,
    result: (string-ascii 16),
    prop-action: (string-ascii 32),
    action-payload: (optional (buff 256))
  }
)

(define-map vote-records
  { prop-id: uint, voter: principal }
  { vote-type: (string-ascii 8), vote-weight: uint }
)

(define-map stakeholder-deposits
  { stakeholder: principal }
  { locked-amount: uint, deposit-block: uint }
)

(define-map treasury-ledger
  { account: principal }
  { balance: uint }
)

;; Data Variables
(define-data-var total-proposals uint u0)
(define-data-var total-locked-stake uint u0)

;; Get next proposal ID
(define-private (increment-proposal-counter)
  (let ((current (var-get total-proposals)))
    (var-set total-proposals (+ current u1))
    current
  )
)

;; Create a new governance proposal
(define-public (submit-proposal (prop-title (string-ascii 256)) (prop-desc (string-ascii 1024)) (prop-action (string-ascii 32)))
  (let (
    (creator-stake (default-to u0 (get locked-amount (map-get? stakeholder-deposits { stakeholder: tx-sender }))))
    (prop-id (increment-proposal-counter))
    (final-block (+ burn-block-height VOTE-WINDOW))
  )
    (asserts! (>= creator-stake MIN-STAKE-THRESHOLD) ERR-LOW-BALANCE)
    (asserts! (or (is-eq prop-action "distribute") (is-eq prop-action "parameter-update") (is-eq prop-action "protocol-upgrade")) ERR-BAD-ACTION-TYPE)
    (map-insert governance-proposals
      { prop-id: prop-id }
      {
        creator: tx-sender,
        prop-title: prop-title,
        prop-desc: prop-desc,
        yes-votes: u0,
        no-votes: u0,
        init-block: burn-block-height,
        final-block: final-block,
        result: "pending",
        prop-action: prop-action,
        action-payload: none
      }
    )
    (ok prop-id)
  )
)

;; Lock tokens to gain voting rights
(define-public (lock-stake (amount uint))
  (let ((existing-stake (default-to u0 (get locked-amount (map-get? stakeholder-deposits { stakeholder: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set stakeholder-deposits
      { stakeholder: tx-sender }
      { locked-amount: (+ existing-stake amount), deposit-block: burn-block-height }
    )
    (var-set total-locked-stake (+ (var-get total-locked-stake) amount))
    (ok true)
  )
)

;; Submit a vote on an active proposal
(define-public (submit-vote (prop-id uint) (vote-type (string-ascii 8)))
  (let (
    (proposal (unwrap! (map-get? governance-proposals { prop-id: prop-id }) ERR-INVALID-PROP))
    (voter-stake (default-to u0 (get locked-amount (map-get? stakeholder-deposits { stakeholder: tx-sender }))))
    (prior-vote (map-get? vote-records { prop-id: prop-id, voter: tx-sender }))
  )
    (asserts! (is-eq (get result proposal) "pending") ERR-VOTE-CLOSED)
    (asserts! (< burn-block-height (get final-block proposal)) ERR-VOTE-CLOSED)
    (asserts! (is-none prior-vote) ERR-DUPLICATE-VOTE)
    (asserts! (> voter-stake u0) ERR-LOW-BALANCE)
    (asserts! (or (is-eq vote-type "yes") (is-eq vote-type "no")) ERR-INVALID-PROP)
    
    (if (is-eq vote-type "yes")
      (map-set governance-proposals
        { prop-id: prop-id }
        (merge proposal { yes-votes: (+ (get yes-votes proposal) voter-stake) })
      )
      (map-set governance-proposals
        { prop-id: prop-id }
        (merge proposal { no-votes: (+ (get no-votes proposal) voter-stake) })
      )
    )
    
    (map-insert vote-records
      { prop-id: prop-id, voter: tx-sender }
      { vote-type: vote-type, vote-weight: voter-stake }
    )
    (ok true)
  )
)

;; Tally and finalize proposal results
(define-public (execute-finalization (prop-id uint))
  (let ((proposal (unwrap! (map-get? governance-proposals { prop-id: prop-id }) ERR-INVALID-PROP)))
    (asserts! (>= burn-block-height (get final-block proposal)) ERR-VOTE-CLOSED)
    (asserts! (is-eq (get result proposal) "pending") ERR-INVALID-PROP)
    
    (if (> (get yes-votes proposal) (get no-votes proposal))
      (map-set governance-proposals
        { prop-id: prop-id }
        (merge proposal { result: "approved" })
      )
      (map-set governance-proposals
        { prop-id: prop-id }
        (merge proposal { result: "rejected" })
      )
    )
    (ok true)
  )
)

;; Release locked tokens
(define-public (release-stake (amount uint))
  (let ((current-deposit (unwrap! (map-get? stakeholder-deposits { stakeholder: tx-sender }) ERR-LOW-BALANCE)))
    (asserts! (>= (get locked-amount current-deposit) amount) ERR-LOW-BALANCE)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set stakeholder-deposits
      { stakeholder: tx-sender }
      { locked-amount: (- (get locked-amount current-deposit) amount), deposit-block: (get deposit-block current-deposit) }
    )
    (var-set total-locked-stake (- (var-get total-locked-stake) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (fetch-proposal (prop-id uint))
  (map-get? governance-proposals { prop-id: prop-id })
)

(define-read-only (fetch-vote-record (prop-id uint) (voter principal))
  (map-get? vote-records { prop-id: prop-id, voter: voter })
)

(define-read-only (fetch-stakeholder-info (stakeholder principal))
  (map-get? stakeholder-deposits { stakeholder: stakeholder })
)

(define-read-only (get-total-locked)
  (var-get total-locked-stake)
)

(define-read-only (get-proposal-count)
  (var-get total-proposals)
)