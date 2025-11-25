;; Fundgate - Smart Financial Gateway Protocol
;; A decentralized infrastructure for automated fund allocation on Stacks

;; Constants
(define-constant admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-ticket-not-found (err u101))
(define-constant err-not-authorized (err u102))
(define-constant err-ticket-closed (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-ticket-expired (err u105))

;; Data Variables
(define-data-var ticket-nonce uint u0)

;; Ticket State Types
(define-constant state-active u0)
(define-constant state-resolved u1)
(define-constant state-cancelled u2)

;; Data Maps
(define-map tickets
  { ticket-id: uint }
  {
    payee: principal,
    payer: (optional principal),
    funds: uint,
    metadata: (string-ascii 256),
    state: uint,
    opened: uint,
    closes: uint,
    resolved: (optional uint),
    resolver: (optional principal)
  }
)

(define-map payee-tickets
  { payee: principal, ticket-id: uint }
  { active: bool }
)

(define-map payer-tickets
  { payer: principal, ticket-id: uint }
  { active: bool }
)

;; Read-only functions

(define-read-only (get-ticket (ticket-id uint))
  (map-get? tickets { ticket-id: ticket-id })
)

(define-read-only (get-ticket-nonce)
  (var-get ticket-nonce)
)

(define-read-only (is-resolved (ticket-id uint))
  (match (map-get? tickets { ticket-id: ticket-id })
    ticket (is-eq (get state ticket) state-resolved)
    false
  )
)

(define-read-only (is-expired (ticket-id uint))
  (match (map-get? tickets { ticket-id: ticket-id })
    ticket (> stacks-block-height (get closes ticket))
    false
  )
)

;; Public functions

(define-public (open-ticket 
  (funds uint)
  (metadata (string-ascii 256))
  (closes uint)
  (payer (optional principal))
)
  (let
    (
      (ticket-id (+ (var-get ticket-nonce) u1))
    )
    (asserts! (> funds u0) err-invalid-params)
    (asserts! (> closes stacks-block-height) err-invalid-params)
    
    (map-set tickets
      { ticket-id: ticket-id }
      {
        payee: tx-sender,
        payer: payer,
        funds: funds,
        metadata: metadata,
        state: state-active,
        opened: stacks-block-height,
        closes: closes,
        resolved: none,
        resolver: none
      }
    )
    
    (map-set payee-tickets
      { payee: tx-sender, ticket-id: ticket-id }
      { active: true }
    )
    
    ;; If payer is specified, add to their ticket list
    (match payer
      designated-payer (map-set payer-tickets
        { payer: designated-payer, ticket-id: ticket-id }
        { active: true }
      )
      true
    )
    
    (var-set ticket-nonce ticket-id)
    (ok ticket-id)
  )
)

(define-public (resolve-ticket (ticket-id uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets { ticket-id: ticket-id }) err-ticket-not-found))
      (funds (get funds ticket))
    )
    ;; Check ticket is not already resolved
    (asserts! (is-eq (get state ticket) state-active) err-ticket-closed)
    
    ;; Check ticket is not expired
    (asserts! (<= stacks-block-height (get closes ticket)) err-ticket-expired)
    
    ;; If payer is specified, ensure only they can resolve
    (match (get payer ticket)
      designated-payer (asserts! (is-eq tx-sender designated-payer) err-not-authorized)
      true
    )
    
    ;; Transfer STX from resolver to payee
    (try! (stx-transfer? funds tx-sender (get payee ticket)))
    
    ;; Update ticket state
    (map-set tickets
      { ticket-id: ticket-id }
      (merge ticket {
        state: state-resolved,
        resolved: (some stacks-block-height),
        resolver: (some tx-sender)
      })
    )
    
    ;; Add to payer's resolved tickets if not already tracked
    (map-set payer-tickets
      { payer: tx-sender, ticket-id: ticket-id }
      { active: true }
    )
    
    (ok true)
  )
)

(define-public (cancel-ticket (ticket-id uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets { ticket-id: ticket-id }) err-ticket-not-found))
    )
    ;; Only payee can cancel
    (asserts! (is-eq tx-sender (get payee ticket)) err-not-authorized)
    
    ;; Can only cancel active tickets
    (asserts! (is-eq (get state ticket) state-active) err-ticket-closed)
    
    ;; Update ticket state
    (map-set tickets
      { ticket-id: ticket-id }
      (merge ticket { state: state-cancelled })
    )
    
    (ok true)
  )
)

(define-public (extend-closing (ticket-id uint) (new-closes uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets { ticket-id: ticket-id }) err-ticket-not-found))
    )
    ;; Only payee can extend
    (asserts! (is-eq tx-sender (get payee ticket)) err-not-authorized)
    
    ;; Can only extend active tickets
    (asserts! (is-eq (get state ticket) state-active) err-ticket-closed)
    
    ;; New closing must be in the future
    (asserts! (> new-closes stacks-block-height) err-invalid-params)
    
    ;; Update closing
    (map-set tickets
      { ticket-id: ticket-id }
      (merge ticket { closes: new-closes })
    )
    
    (ok true)
  )
)