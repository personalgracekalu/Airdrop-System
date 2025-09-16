;; Token Airdrop Distribution System Smart Contract
;;
;; A comprehensive smart contract system for managing cryptocurrency token airdrops
;; to pre-approved recipients with administrative controls and security features.
;; 
;; Core Features:
;; - Secure whitelist management for eligible token recipients
;; - One-time token claiming with duplicate prevention mechanisms  
;; - Administrative pause/resume controls for distribution management
;; - Automatic unclaimed token recovery after configurable time periods
;; - Comprehensive event logging and audit trail capabilities
;; - Batch processing support for efficient whitelist management
;; - Overflow protection and mathematical safety checks
;; - Multi-tier reward system with customizable reward amounts per tier

;; Primary reward token definition for airdrop distribution
(define-fungible-token airdrop-reward-token u1000000000)

;; Contract administrator principal storage
(define-data-var contract-administrator principal tx-sender)

;; Reward tier definitions
(define-constant TIER-BRONZE u1)
(define-constant TIER-SILVER u2)
(define-constant TIER-GOLD u3)
(define-constant TIER-PLATINUM u4)

;; Comprehensive error code definitions
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-DUPLICATE-CLAIM-ATTEMPT (err u101))
(define-constant ERR-RECIPIENT-NOT-ELIGIBLE (err u102))
(define-constant ERR-INSUFFICIENT-TOKEN-BALANCE (err u103))
(define-constant ERR-DISTRIBUTION-CURRENTLY-PAUSED (err u104))
(define-constant ERR-INVALID-REWARD-AMOUNT (err u105))
(define-constant ERR-PREMATURE-RECLAIM-ATTEMPT (err u106))
(define-constant ERR-RECIPIENT-ALREADY-WHITELISTED (err u107))
(define-constant ERR-INVALID-TIME-PERIOD (err u108))
(define-constant ERR-MATHEMATICAL-OVERFLOW-DETECTED (err u109))
(define-constant ERR-ZERO-AMOUNT-PROVIDED (err u110))
(define-constant ERR-TOKEN-MINTING-FAILURE (err u111))
(define-constant ERR-INVALID-PRINCIPAL-ADDRESS (err u112))
(define-constant ERR-INVALID-TIER-LEVEL (err u113))
(define-constant ERR-TIER-ALREADY-SET (err u114))

;; Distribution state management variables
(define-data-var is-distribution-enabled bool true)
(define-data-var total-tokens-distributed uint u0)
(define-data-var individual-reward-amount uint u100)
(define-data-var contract-deployment-block uint block-height)
(define-data-var token-lockup-period-blocks uint u10000)

;; Multi-tier reward system variables
(define-data-var bronze-tier-reward uint u100)
(define-data-var silver-tier-reward uint u250)
(define-data-var gold-tier-reward uint u500)
(define-data-var platinum-tier-reward uint u1000)
(define-data-var tier-system-enabled bool false)

;; Recipient eligibility and claim tracking data structures
(define-map eligible-recipients-registry principal bool)
(define-map recipient-claim-records principal uint)
(define-map recipient-tier-assignments principal uint)

;; Comprehensive event logging system
(define-data-var global-event-counter uint u0)
(define-map contract-event-log uint {action-type: (string-ascii 20), event-details: (string-ascii 256)})

;; Enhanced mathematical safety function with consistent return handling
(define-private (perform-safe-addition (first-operand uint) (second-operand uint))
  (let ((calculated-sum (+ first-operand second-operand)))
    (if (>= calculated-sum first-operand) 
        calculated-sum
        (begin
          (print "Mathematical overflow prevention activated")
          u0))))

;; Centralized event recording function for audit trail maintenance
(define-private (record-contract-event (action-type (string-ascii 20)) (event-details (string-ascii 256)))
  (let ((current-event-id (var-get global-event-counter)))
    (map-set contract-event-log current-event-id {action-type: action-type, event-details: event-details})
    (var-set global-event-counter (+ current-event-id u1))
    current-event-id))

;; Administrative privilege verification function
(define-private (verify-administrative-access)
  (is-eq tx-sender (var-get contract-administrator)))

;; Principal address validation function
(define-private (is-valid-principal (address principal))
  (and 
    (not (is-eq address (as-contract tx-sender)))
    (not (is-eq address 'SP000000000000000000002Q6VF78))))

;; Tier validation function
(define-private (is-valid-tier (tier-level uint))
  (and 
    (>= tier-level TIER-BRONZE)
    (<= tier-level TIER-PLATINUM)))

;; Get reward amount based on tier level
(define-private (get-tier-reward-amount (tier-level uint))
  (if (var-get tier-system-enabled)
    (if (is-eq tier-level TIER-BRONZE)
        (var-get bronze-tier-reward)
        (if (is-eq tier-level TIER-SILVER)
            (var-get silver-tier-reward)
            (if (is-eq tier-level TIER-GOLD)
                (var-get gold-tier-reward)
                (if (is-eq tier-level TIER-PLATINUM)
                    (var-get platinum-tier-reward)
                    (var-get individual-reward-amount)))))
    (var-get individual-reward-amount)))

;; Contract ownership transfer with security validation
(define-public (transfer-administrative-control (new-administrator-address principal))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal new-administrator-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (not (is-eq new-administrator-address (var-get contract-administrator))) ERR-INVALID-PRINCIPAL-ADDRESS)
    (var-set contract-administrator new-administrator-address)
    (record-contract-event "ownership-transfer" "Administrative control transferred successfully")
    (ok true)))

;; Distribution status toggle functionality for emergency controls
(define-public (toggle-distribution-status)
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (let ((updated-distribution-status (not (var-get is-distribution-enabled))))
      (var-set is-distribution-enabled updated-distribution-status)
      (record-contract-event "status-change" (if updated-distribution-status "Distribution activated" "Distribution suspended"))
      (ok updated-distribution-status))))

;; Toggle tier system functionality
(define-public (toggle-tier-system)
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (let ((updated-tier-status (not (var-get tier-system-enabled))))
      (var-set tier-system-enabled updated-tier-status)
      (record-contract-event "tier-system-toggle" (if updated-tier-status "Tier system activated" "Tier system deactivated"))
      (ok updated-tier-status))))

;; Set tier-specific reward amounts
(define-public (configure-tier-rewards (bronze-amount uint) (silver-amount uint) (gold-amount uint) (platinum-amount uint))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> bronze-amount u0) ERR-INVALID-REWARD-AMOUNT)
    (asserts! (> silver-amount u0) ERR-INVALID-REWARD-AMOUNT)
    (asserts! (> gold-amount u0) ERR-INVALID-REWARD-AMOUNT)
    (asserts! (> platinum-amount u0) ERR-INVALID-REWARD-AMOUNT)
    (var-set bronze-tier-reward bronze-amount)
    (var-set silver-tier-reward silver-amount)
    (var-set gold-tier-reward gold-amount)
    (var-set platinum-tier-reward platinum-amount)
    (record-contract-event "tier-rewards-config" "Tier-specific reward amounts configured successfully")
    (ok true)))

;; Individual recipient registration with optional tier assignment
(define-public (register-eligible-recipient (recipient-address principal))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal recipient-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (is-none (map-get? eligible-recipients-registry recipient-address)) ERR-RECIPIENT-ALREADY-WHITELISTED)
    (map-set eligible-recipients-registry recipient-address true)
    (record-contract-event "recipient-added" "New eligible recipient registered successfully")
    (ok true)))

;; Register recipient with specific tier level
(define-public (register-recipient-with-tier (recipient-address principal) (tier-level uint))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal recipient-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (is-valid-tier tier-level) ERR-INVALID-TIER-LEVEL)
    (asserts! (is-none (map-get? eligible-recipients-registry recipient-address)) ERR-RECIPIENT-ALREADY-WHITELISTED)
    (map-set eligible-recipients-registry recipient-address true)
    (map-set recipient-tier-assignments recipient-address tier-level)
    (record-contract-event "tiered-recipient-add" "Recipient registered with tier assignment successfully")
    (ok true)))

;; Update existing recipient's tier level
(define-public (update-recipient-tier (recipient-address principal) (new-tier-level uint))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal recipient-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (is-valid-tier new-tier-level) ERR-INVALID-TIER-LEVEL)
    (asserts! (is-some (map-get? eligible-recipients-registry recipient-address)) ERR-RECIPIENT-NOT-ELIGIBLE)
    (asserts! (is-none (map-get? recipient-claim-records recipient-address)) ERR-DUPLICATE-CLAIM-ATTEMPT)
    (map-set recipient-tier-assignments recipient-address new-tier-level)
    (record-contract-event "tier-updated" "Recipient tier level updated successfully")
    (ok true)))

;; Batch register recipients with tiers
(define-public (register-recipients-with-tiers (recipient-tier-list (list 25 {recipient: principal, tier: uint})))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (record-contract-event "batch-tier-register" "Multiple recipients registered with tier assignments")
    (ok (map process-recipient-with-tier recipient-tier-list))))

;; Helper function for batch tier registration
(define-private (process-recipient-with-tier (recipient-tier-data {recipient: principal, tier: uint}))
  (let (
    (recipient-address (get recipient recipient-tier-data))
    (tier-level (get tier recipient-tier-data))
  )
    (if (and 
          (is-valid-principal recipient-address)
          (is-valid-tier tier-level)
          (not (default-to false (map-get? eligible-recipients-registry recipient-address))))
        (begin
          (map-set eligible-recipients-registry recipient-address true)
          (map-set recipient-tier-assignments recipient-address tier-level)
          true)
        false)))

;; Recipient removal from eligibility registry
(define-public (remove-recipient-eligibility (recipient-address principal))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal recipient-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (is-some (map-get? eligible-recipients-registry recipient-address)) ERR-RECIPIENT-NOT-ELIGIBLE)
    (map-delete eligible-recipients-registry recipient-address)
    (map-delete recipient-tier-assignments recipient-address)
    (record-contract-event "recipient-removed" "Recipient eligibility revoked successfully")
    (ok true)))

;; Batch recipient registration for efficient whitelist management
(define-public (register-multiple-recipients (recipient-address-list (list 50 principal)))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (record-contract-event "batch-registration" "Multiple recipients registered via batch process")
    (ok (map process-individual-recipient recipient-address-list))))

;; Streamlined helper function for batch registration processing with validation
(define-private (process-individual-recipient (recipient-address principal))
  (begin
    (if (and 
          (is-valid-principal recipient-address)
          (not (default-to false (map-get? eligible-recipients-registry recipient-address))))
        (map-set eligible-recipients-registry recipient-address true)
        false)
    true))

;; Dynamic reward amount adjustment capability
(define-public (update-individual-reward-amount (new-reward-amount uint))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> new-reward-amount u0) ERR-INVALID-REWARD-AMOUNT)
    (var-set individual-reward-amount new-reward-amount)
    (record-contract-event "reward-modified" "Individual reward amount updated successfully")
    (ok new-reward-amount)))

;; Lockup period configuration for unclaimed token management
(define-public (configure-lockup-duration (new-lockup-period uint))
  (begin
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> new-lockup-period u0) ERR-INVALID-TIME-PERIOD)
    (var-set token-lockup-period-blocks new-lockup-period)
    (record-contract-event "lockup-configured" "Token lockup period successfully modified")
    (ok new-lockup-period)))

;; Primary token claiming function with comprehensive validation and tier support
(define-public (claim-airdrop-tokens)
  (let (
    (claiming-recipient tx-sender)
    (recipient-tier (default-to TIER-BRONZE (map-get? recipient-tier-assignments claiming-recipient)))
    (allocated-tokens (get-tier-reward-amount recipient-tier))
  )
    (asserts! (var-get is-distribution-enabled) ERR-DISTRIBUTION-CURRENTLY-PAUSED)
    (asserts! (is-some (map-get? eligible-recipients-registry claiming-recipient)) ERR-RECIPIENT-NOT-ELIGIBLE)
    (asserts! (is-none (map-get? recipient-claim-records claiming-recipient)) ERR-DUPLICATE-CLAIM-ATTEMPT)
    (asserts! (<= allocated-tokens (ft-get-balance airdrop-reward-token (var-get contract-administrator))) ERR-INSUFFICIENT-TOKEN-BALANCE)
    
    (match (ft-transfer? airdrop-reward-token allocated-tokens (var-get contract-administrator) claiming-recipient)
      transfer-success (begin
        (map-set recipient-claim-records claiming-recipient allocated-tokens)
        (let ((updated-distribution-total (perform-safe-addition (var-get total-tokens-distributed) allocated-tokens)))
          (asserts! (> updated-distribution-total u0) ERR-MATHEMATICAL-OVERFLOW-DETECTED)
          (var-set total-tokens-distributed updated-distribution-total)
          (record-contract-event "tokens-claimed" "Airdrop tokens successfully claimed by recipient")
          (ok allocated-tokens)))
      transfer-error (err transfer-error))))

;; Administrative function for reclaiming unclaimed tokens after lockup period
(define-public (reclaim-remaining-tokens (destination-address principal))
  (let (
    (current-block-height block-height)
    (token-unlock-block (+ (var-get contract-deployment-block) (var-get token-lockup-period-blocks)))
  )
    (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal destination-address) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (not (is-eq destination-address (var-get contract-administrator))) ERR-INVALID-PRINCIPAL-ADDRESS)
    (asserts! (>= current-block-height token-unlock-block) ERR-PREMATURE-RECLAIM-ATTEMPT)
    
    (let (
      (available-token-balance (ft-get-balance airdrop-reward-token (var-get contract-administrator)))
    )
      (asserts! (> available-token-balance u0) ERR-ZERO-AMOUNT-PROVIDED)
      (match (ft-transfer? airdrop-reward-token available-token-balance (var-get contract-administrator) destination-address)
        reclaim-success (begin
          (record-contract-event "tokens-reclaimed" "Remaining unclaimed tokens successfully reclaimed")
          (ok available-token-balance))
        reclaim-error (err reclaim-error)))))

;; Query function for current contract administrator
(define-read-only (get-current-administrator)
  (var-get contract-administrator))

;; Distribution status verification function
(define-read-only (get-distribution-status)
  (var-get is-distribution-enabled))

;; Tier system status verification function
(define-read-only (get-tier-system-status)
  (var-get tier-system-enabled))

;; Get all tier reward amounts
(define-read-only (get-tier-reward-amounts)
  {
    bronze: (var-get bronze-tier-reward),
    silver: (var-get silver-tier-reward),
    gold: (var-get gold-tier-reward),
    platinum: (var-get platinum-tier-reward)
  })

;; Get recipient's tier level
(define-read-only (get-recipient-tier (recipient-address principal))
  (default-to TIER-BRONZE (map-get? recipient-tier-assignments recipient-address)))

;; Get recipient's potential reward amount based on tier
(define-read-only (get-recipient-potential-reward (recipient-address principal))
  (let ((recipient-tier (default-to TIER-BRONZE (map-get? recipient-tier-assignments recipient-address))))
    (get-tier-reward-amount recipient-tier)))

;; Recipient eligibility verification function
(define-read-only (check-recipient-eligibility (recipient-address principal))
  (default-to false (map-get? eligible-recipients-registry recipient-address)))

;; Claim status verification for specific recipients
(define-read-only (verify-claim-status (recipient-address principal))
  (is-some (map-get? recipient-claim-records recipient-address)))

;; Individual claim amount retrieval function
(define-read-only (get-claimed-token-amount (recipient-address principal))
  (default-to u0 (map-get? recipient-claim-records recipient-address)))

;; Total distribution statistics retrieval
(define-read-only (get-cumulative-distribution-total)
  (var-get total-tokens-distributed))

;; Current reward amount configuration query
(define-read-only (get-current-reward-amount)
  (var-get individual-reward-amount))

;; Lockup period configuration query
(define-read-only (get-configured-lockup-period)
  (var-get token-lockup-period-blocks))

;; Contract deployment block information
(define-read-only (get-deployment-block-height)
  (var-get contract-deployment-block))

;; Event log retrieval for audit purposes
(define-read-only (retrieve-event-details (event-identifier uint))
  (map-get? contract-event-log event-identifier))

;; Contract initialization function with proper error handling
(define-private (initialize-airdrop-contract)
  (begin
    (match (ft-mint? airdrop-reward-token u1000000000 tx-sender)
      minting-success (begin
        (record-contract-event "contract-deployed" "Airdrop distribution system successfully initialized")
        true)
      minting-error false)))

;; Execute contract initialization upon deployment
(initialize-airdrop-contract)