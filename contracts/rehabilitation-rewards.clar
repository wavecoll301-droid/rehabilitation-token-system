;; Rehabilitation Token System
;; A blockchain-based platform for rewarding inmates who complete rehabilitation programs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-participant-exists (err u102))
(define-constant err-participant-not-found (err u103))
(define-constant err-program-exists (err u104))
(define-constant err-program-not-found (err u105))
(define-constant err-program-inactive (err u106))
(define-constant err-already-completed (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-insufficient-balance (err u109))
(define-constant err-invalid-participant-id (err u110))
(define-constant err-invalid-program-id (err u111))
(define-constant err-administrator-exists (err u112))
(define-constant err-administrator-not-found (err u113))
(define-constant err-cannot-remove-owner (err u114))

;; Data Variables
(define-data-var total-participants uint u0)
(define-data-var total-programs uint u0)
(define-data-var total-tokens-distributed uint u0)
(define-data-var system-active bool true)

;; Data Maps

;; Administrator management
(define-map administrators
  principal
  {
    added-at: uint,
    added-by: principal,
    active: bool
  }
)

;; Participant records
(define-map participants
  uint
  {
    principal-id: principal,
    registration-date: uint,
    token-balance: uint,
    programs-completed: uint,
    active-status: bool,
    registered-by: principal
  }
)

;; Reverse lookup for participant by principal
(define-map participant-principals
  principal
  uint
)

;; Rehabilitation programs
(define-map programs
  uint
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    token-reward: uint,
    category: (string-ascii 50),
    duration-hours: uint,
    created-at: uint,
    created-by: principal,
    total-completions: uint,
    active: bool
  }
)

;; Program completion records
(define-map completions
  { participant-id: uint, program-id: uint }
  {
    completion-date: uint,
    tokens-awarded: uint,
    verified-by: principal,
    notes: (string-ascii 200)
  }
)

;; Token redemption records
(define-map redemptions
  { participant-id: uint, redemption-id: uint }
  {
    amount: uint,
    redemption-date: uint,
    purpose: (string-ascii 200),
    approved-by: principal
  }
)

;; Participant redemption counter
(define-map participant-redemption-count
  uint
  uint
)

;; Private Functions

(define-private (is-administrator (account principal))
  (or
    (is-eq account contract-owner)
    (default-to false (get active (map-get? administrators account)))
  )
)

(define-private (is-valid-participant (participant-id uint))
  (is-some (map-get? participants participant-id))
)

(define-private (is-valid-program (program-id uint))
  (is-some (map-get? programs program-id))
)

(define-private (has-completed-program (participant-id uint) (program-id uint))
  (is-some (map-get? completions { participant-id: participant-id, program-id: program-id }))
)

;; Read-only Functions

(define-read-only (get-administrator (admin principal))
  (map-get? administrators admin)
)

(define-read-only (get-participant (participant-id uint))
  (map-get? participants participant-id)
)

(define-read-only (get-participant-by-principal (account principal))
  (match (map-get? participant-principals account)
    participant-id (map-get? participants participant-id)
    none
  )
)

(define-read-only (get-program (program-id uint))
  (map-get? programs program-id)
)

(define-read-only (get-completion (participant-id uint) (program-id uint))
  (map-get? completions { participant-id: participant-id, program-id: program-id })
)

(define-read-only (get-redemption (participant-id uint) (redemption-id uint))
  (map-get? redemptions { participant-id: participant-id, redemption-id: redemption-id })
)

(define-read-only (get-participant-redemption-count (participant-id uint))
  (default-to u0 (map-get? participant-redemption-count participant-id))
)

(define-read-only (get-total-participants)
  (var-get total-participants)
)

(define-read-only (get-total-programs)
  (var-get total-programs)
)

(define-read-only (get-total-tokens-distributed)
  (var-get total-tokens-distributed)
)

(define-read-only (get-system-active)
  (var-get system-active)
)

(define-read-only (get-participant-balance (participant-id uint))
  (match (map-get? participants participant-id)
    participant (ok (get token-balance participant))
    err-participant-not-found
  )
)

(define-read-only (is-program-completed (participant-id uint) (program-id uint))
  (ok (has-completed-program participant-id program-id))
)

;; Public Functions - Administrator Management

(define-public (add-administrator (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? administrators new-admin)) err-administrator-exists)
    (map-set administrators
      new-admin
      {
        added-at: stacks-block-height,
        added-by: tx-sender,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (remove-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-cannot-remove-owner)
    (asserts! (is-some (map-get? administrators admin)) err-administrator-not-found)
    (map-delete administrators admin)
    (ok true)
  )
)

(define-public (toggle-system-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set system-active (not (var-get system-active)))
    (ok (var-get system-active))
  )
)

;; Public Functions - Participant Management

(define-public (register-participant (participant-principal principal))
  (let
    (
      (new-id (+ (var-get total-participants) u1))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (asserts! (is-none (map-get? participant-principals participant-principal)) err-participant-exists)
    (asserts! (> new-id u0) err-invalid-participant-id)
    
    (map-set participants
      new-id
      {
        principal-id: participant-principal,
        registration-date: stacks-block-height,
        token-balance: u0,
        programs-completed: u0,
        active-status: true,
        registered-by: tx-sender
      }
    )
    (map-set participant-principals participant-principal new-id)
    (var-set total-participants new-id)
    (ok new-id)
  )
)

(define-public (update-participant-status (participant-id uint) (new-status bool))
  (let
    (
      (participant (unwrap! (map-get? participants participant-id) err-participant-not-found))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (map-set participants
      participant-id
      (merge participant { active-status: new-status })
    )
    (ok true)
  )
)

;; Public Functions - Program Management

(define-public (create-program
  (name (string-ascii 100))
  (description (string-ascii 500))
  (token-reward uint)
  (category (string-ascii 50))
  (duration-hours uint)
)
  (let
    (
      (new-id (+ (var-get total-programs) u1))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (asserts! (> token-reward u0) err-invalid-amount)
    (asserts! (> new-id u0) err-invalid-program-id)
    
    (map-set programs
      new-id
      {
        name: name,
        description: description,
        token-reward: token-reward,
        category: category,
        duration-hours: duration-hours,
        created-at: stacks-block-height,
        created-by: tx-sender,
        total-completions: u0,
        active: true
      }
    )
    (var-set total-programs new-id)
    (ok new-id)
  )
)

(define-public (update-program-status (program-id uint) (new-status bool))
  (let
    (
      (program (unwrap! (map-get? programs program-id) err-program-not-found))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (map-set programs
      program-id
      (merge program { active: new-status })
    )
    (ok true)
  )
)

(define-public (update-program-reward (program-id uint) (new-reward uint))
  (let
    (
      (program (unwrap! (map-get? programs program-id) err-program-not-found))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (asserts! (> new-reward u0) err-invalid-amount)
    (map-set programs
      program-id
      (merge program { token-reward: new-reward })
    )
    (ok true)
  )
)

;; Public Functions - Program Completion and Token Distribution

(define-public (record-completion
  (participant-id uint)
  (program-id uint)
  (notes (string-ascii 200))
)
  (let
    (
      (participant (unwrap! (map-get? participants participant-id) err-participant-not-found))
      (program (unwrap! (map-get? programs program-id) err-program-not-found))
      (token-reward (get token-reward program))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (asserts! (get active program) err-program-inactive)
    (asserts! (get active-status participant) err-participant-not-found)
    (asserts! (not (has-completed-program participant-id program-id)) err-already-completed)
    
    ;; Record completion
    (map-set completions
      { participant-id: participant-id, program-id: program-id }
      {
        completion-date: stacks-block-height,
        tokens-awarded: token-reward,
        verified-by: tx-sender,
        notes: notes
      }
    )
    
    ;; Update participant record
    (map-set participants
      participant-id
      (merge participant
        {
          token-balance: (+ (get token-balance participant) token-reward),
          programs-completed: (+ (get programs-completed participant) u1)
        }
      )
    )
    
    ;; Update program statistics
    (map-set programs
      program-id
      (merge program
        {
          total-completions: (+ (get total-completions program) u1)
        }
      )
    )
    
    ;; Update global statistics
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) token-reward))
    
    (ok token-reward)
  )
)

;; Public Functions - Token Redemption

(define-public (redeem-tokens
  (participant-id uint)
  (amount uint)
  (purpose (string-ascii 200))
)
  (let
    (
      (participant (unwrap! (map-get? participants participant-id) err-participant-not-found))
      (current-balance (get token-balance participant))
      (redemption-count (get-participant-redemption-count participant-id))
      (new-redemption-id (+ redemption-count u1))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (asserts! (get active-status participant) err-participant-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= current-balance amount) err-insufficient-balance)
    
    ;; Record redemption
    (map-set redemptions
      { participant-id: participant-id, redemption-id: new-redemption-id }
      {
        amount: amount,
        redemption-date: stacks-block-height,
        purpose: purpose,
        approved-by: tx-sender
      }
    )
    
    ;; Update participant balance
    (map-set participants
      participant-id
      (merge participant
        {
          token-balance: (- current-balance amount)
        }
      )
    )
    
    ;; Update redemption counter
    (map-set participant-redemption-count participant-id new-redemption-id)
    
    (ok new-redemption-id)
  )
)

;; Initialize contract owner as first administrator
(map-set administrators
  contract-owner
  {
    added-at: u0,
    added-by: contract-owner,
    active: true
  }
)

;; title: rehabilitation-rewards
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

