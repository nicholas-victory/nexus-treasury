;; NEXUS TREASURY - DECENTRALIZED AUTONOMOUS TREASURY MANAGEMENT
;;
;; Revolutionary on-chain treasury system that democratizes fund management
;; through community-driven governance and transparent decision-making on Stacks.
;;
;; Built for DAOs, investment clubs, and collective organizations seeking 
;; trustless, transparent, and efficient capital allocation with built-in
;; accountability mechanisms and fair reward distribution.
;;
;; Key Features: Stake-based voting, time-locked deposits, automated execution,
;; anti-manipulation safeguards, and proportional reward systems.

;; ERROR CONSTANTS
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-initialized (err u101))
(define-constant err-already-initialized (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-proposal-not-found (err u106))
(define-constant err-proposal-expired (err u107))
(define-constant err-already-voted (err u108))
(define-constant err-below-minimum (err u109))
(define-constant err-locked-period (err u110))
(define-constant err-transfer-failed (err u111))
(define-constant err-invalid-duration (err u112))
(define-constant err-zero-amount (err u113))
(define-constant err-invalid-target (err u114))
(define-constant err-invalid-description (err u115))
(define-constant err-invalid-proposal-id (err u116))
(define-constant err-invalid-vote (err u117))

;; SYSTEM PARAMETERS
(define-constant minimum-duration u144) ;; 1 day minimum (144 blocks @ 10min)
(define-constant maximum-duration u20160) ;; 14 days maximum

;; STATE VARIABLES
(define-data-var total-supply uint u0)
(define-data-var minimum-deposit uint u1000000) ;; 1 STX minimum in microSTX
(define-data-var lock-period uint u1440) ;; ~10 days lock period
(define-data-var initialized bool false)
(define-data-var last-rebalance uint u0)
(define-data-var proposal-count uint u0)

;; DATA STORAGE MAPS

;; User token balances (voting power)
(define-map balances
  principal
  uint
)

;; Deposit tracking with time-lock mechanism
(define-map deposits
  principal
  {
    amount: uint,
    lock-until: uint,
    last-reward-block: uint,
  }
)

;; Proposal registry with comprehensive metadata
(define-map proposals
  uint
  {
    proposer: principal,
    description: (string-ascii 256),
    amount: uint,
    target: principal,
    expires-at: uint,
    executed: bool,
    yes-votes: uint,
    no-votes: uint,
  }
)

;; Vote tracking to prevent double-voting
(define-map votes
  {
    proposal-id: uint,
    voter: principal,
  }
  bool
)

;; INTERNAL UTILITY FUNCTIONS

;; Verify contract owner privileges
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Ensure contract is properly initialized before operations
(define-private (check-initialized)
  (ok (asserts! (var-get initialized) err-not-initialized))
)

;; Validate proposal ID exists within valid range
(define-private (validate-proposal-id (proposal-id uint))
  (ok (asserts! (<= proposal-id (var-get proposal-count)) err-invalid-proposal-id))
)
