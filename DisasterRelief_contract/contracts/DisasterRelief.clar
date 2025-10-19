;; title: DisasterRelief
;; version: 1.0.0
;; summary: Multi-signature wallet for disaster aid requiring agency and recipient approval
;; description: This contract manages disaster relief funds with a two-party approval system.
;;              Aid agencies can propose fund disbursements, and recipients must approve them
;;              before funds can be released.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-approved (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-already-disbursed (err u105))
(define-constant err-not-approved (err u106))
(define-constant err-invalid-amount (err u107))

;; data vars
;;
(define-data-var proposal-counter uint u0)

;; data maps
;;

;; Map to store registered aid agencies
(define-map agencies principal bool)

;; Map to store registered recipients
(define-map recipients principal bool)

;; Map to store relief proposals
(define-map proposals
  uint
  {
    agency: principal,
    recipient: principal,
    amount: uint,
    description: (string-ascii 256),
    agency-approved: bool,
    recipient-approved: bool,
    disbursed: bool,
    created-at: uint
  }
)

;; Map to track total donations by donor
(define-map donations principal uint)

;; Track contract balance
(define-data-var contract-balance uint u0)

;; public functions
;;

;; Register an aid agency (only contract owner)
(define-public (register-agency (agency principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set agencies agency true))
  )
)

;; Register a recipient (only contract owner)
(define-public (register-recipient (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set recipients recipient true))
  )
)

;; Donate funds to the contract
(define-public (donate (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set contract-balance (+ (var-get contract-balance) amount))
    (map-set donations tx-sender
      (+ (default-to u0 (map-get? donations tx-sender)) amount))
    (ok amount)
  )
)

;; Create a relief proposal (only registered agencies)
(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
    )
    (asserts! (default-to false (map-get? agencies tx-sender)) err-not-authorized)
    (asserts! (default-to false (map-get? recipients recipient)) err-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount (var-get contract-balance)) err-insufficient-funds)

    (map-set proposals proposal-id
      {
        agency: tx-sender,
        recipient: recipient,
        amount: amount,
        description: description,
        agency-approved: true,
        recipient-approved: false,
        disbursed: false,
        created-at: stacks-block-height
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Recipient approves a proposal
(define-public (approve-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get recipient proposal)) err-not-authorized)
    (asserts! (not (get disbursed proposal)) err-already-disbursed)
    (asserts! (not (get recipient-approved proposal)) err-already-approved)

    (ok (map-set proposals proposal-id (merge proposal { recipient-approved: true })))
  )
)

;; Disburse funds once both parties have approved
(define-public (disburse-funds (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (amount (get amount proposal))
      (recipient (get recipient proposal))
    )
    (asserts! (or
      (is-eq tx-sender (get agency proposal))
      (is-eq tx-sender (get recipient proposal))
      (is-eq tx-sender contract-owner)
    ) err-not-authorized)
    (asserts! (not (get disbursed proposal)) err-already-disbursed)
    (asserts! (get agency-approved proposal) err-not-approved)
    (asserts! (get recipient-approved proposal) err-not-approved)
    (asserts! (<= amount (var-get contract-balance)) err-insufficient-funds)

    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (var-set contract-balance (- (var-get contract-balance) amount))
    (map-set proposals proposal-id (merge proposal { disbursed: true }))
    (ok amount)
  )
)

;; Revoke agency approval (before recipient approval)
(define-public (revoke-agency-approval (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get agency proposal)) err-not-authorized)
    (asserts! (not (get disbursed proposal)) err-already-disbursed)
    (asserts! (not (get recipient-approved proposal)) err-already-approved)

    (ok (map-set proposals proposal-id (merge proposal { agency-approved: false })))
  )
)

;; read only functions
;;

;; Check if an address is a registered agency
(define-read-only (is-agency (address principal))
  (default-to false (map-get? agencies address))
)

;; Check if an address is a registered recipient
(define-read-only (is-recipient (address principal))
  (default-to false (map-get? recipients address))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get current proposal counter
(define-read-only (get-proposal-count)
  (ok (var-get proposal-counter))
)

;; Get contract balance
(define-read-only (get-contract-balance)
  (ok (var-get contract-balance))
)

;; Get total donations by a donor
(define-read-only (get-donor-total (donor principal))
  (ok (default-to u0 (map-get? donations donor)))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;
