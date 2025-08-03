;; RevelaBox Smart Contract
;; A mystery box system where users can purchase and reveal boxes with random rewards

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INSUFFICIENT-FUNDS (err u102))
(define-constant ERR-ALREADY-REVEALED (err u103))
(define-constant ERR-BOX-NOT-OWNED (err u104))
(define-constant ERR-INVALID-PRICE (err u105))
(define-constant ERR-INVALID-TIER (err u106))

;; Data Variables
(define-data-var next-box-id uint u1)
(define-data-var contract-paused bool false)

;; Box tiers with different prices and reward ranges
(define-map box-tiers uint {
    name: (string-ascii 32),
    price: uint,
    min-reward: uint,
    max-reward: uint,
    active: bool
})

;; Individual boxes owned by users
(define-map boxes uint {
    owner: principal,
    tier: uint,
    revealed: bool,
    reward-amount: uint,
    purchase-block: uint
})

;; User statistics
(define-map user-stats principal {
    boxes-purchased: uint,
    boxes-revealed: uint,
    total-spent: uint,
    total-rewards: uint
})

;; Contract statistics
(define-data-var total-boxes-sold uint u0)
(define-data-var total-revenue uint u0)
(define-data-var total-rewards-distributed uint u0)

;; Initialize default box tiers
(map-set box-tiers u1 {
    name: "Bronze Box",
    price: u1000000, ;; 1 STX
    min-reward: u500000,
    max-reward: u2000000,
    active: true
})

(map-set box-tiers u2 {
    name: "Silver Box",
    price: u5000000, ;; 5 STX
    min-reward: u2500000,
    max-reward: u10000000,
    active: true
})

(map-set box-tiers u3 {
    name: "Gold Box",
    price: u10000000, ;; 10 STX
    min-reward: u7500000,
    max-reward: u25000000,
    active: true
})

;; Private Functions

;; Generate pseudo-random number based on available data
(define-private (generate-random-seed (box-id uint))
    (let ((box-mod (mod box-id u982451653))
          (next-id-mod (mod (var-get next-box-id) u982451653))
          (total-sold-mod (mod (var-get total-boxes-sold) u982451653)))
        (+ box-mod next-id-mod total-sold-mod)))

;; Calculate reward amount within tier range
(define-private (calculate-reward (tier-id uint) (seed uint))
    (let ((tier-data (unwrap-panic (map-get? box-tiers tier-id)))
          (min-reward (get min-reward tier-data))
          (max-reward (get max-reward tier-data))
          (range (- max-reward min-reward)))
        (+ min-reward (mod seed range))))

;; Update user statistics
(define-private (update-user-stats (user principal) (spent uint) (reward uint) (purchased bool) (revealed bool))
    (let ((current-stats (default-to {boxes-purchased: u0, boxes-revealed: u0, total-spent: u0, total-rewards: u0}
                                   (map-get? user-stats user))))
        (map-set user-stats user {
            boxes-purchased: (if purchased (+ (get boxes-purchased current-stats) u1) (get boxes-purchased current-stats)),
            boxes-revealed: (if revealed (+ (get boxes-revealed current-stats) u1) (get boxes-revealed current-stats)),
            total-spent: (+ (get total-spent current-stats) spent),
            total-rewards: (+ (get total-rewards current-stats) reward)
        })))

;; Public Functions

;; Purchase a mystery box
(define-public (purchase-box (tier-id uint))
    (let ((tier-data (unwrap! (map-get? box-tiers tier-id) ERR-NOT-FOUND))
          (box-price (get price tier-data))
          (box-id (var-get next-box-id)))
        (asserts! (not (var-get contract-paused)) (err u107))
        (asserts! (get active tier-data) ERR-INVALID-TIER)
        (asserts! (>= (stx-get-balance tx-sender) box-price) ERR-INSUFFICIENT-FUNDS)
        
        ;; Transfer STX to contract
        (try! (stx-transfer? box-price tx-sender (as-contract tx-sender)))
        
        ;; Create the box
        (map-set boxes box-id {
            owner: tx-sender,
            tier: tier-id,
            revealed: false,
            reward-amount: u0,
            purchase-block: u0
        })
        
        ;; Update statistics
        (update-user-stats tx-sender box-price u0 true false)
        (var-set total-boxes-sold (+ (var-get total-boxes-sold) u1))
        (var-set total-revenue (+ (var-get total-revenue) box-price))
        (var-set next-box-id (+ box-id u1))
        
        (ok box-id)))

;; Reveal a purchased box
(define-public (reveal-box (box-id uint))
    (let ((box-data (unwrap! (map-get? boxes box-id) ERR-NOT-FOUND)))
        (asserts! (is-eq (get owner box-data) tx-sender) ERR-BOX-NOT-OWNED)
        (asserts! (not (get revealed box-data)) ERR-ALREADY-REVEALED)
        
        ;; Generate reward
        (let ((seed (generate-random-seed box-id))
              (reward (calculate-reward (get tier box-data) seed)))
            
            ;; Update box with reward
            (map-set boxes box-id (merge box-data {revealed: true, reward-amount: reward}))
            
            ;; Transfer reward to user
            (try! (as-contract (stx-transfer? reward tx-sender (get owner box-data))))
            
            ;; Update statistics
            (update-user-stats tx-sender u0 reward false true)
            (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward))
            
            (ok reward))))

;; Admin function to add or update box tier
(define-public (set-box-tier (tier-id uint) (name (string-ascii 32)) (price uint) (min-reward uint) (max-reward uint) (active bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> price u0) ERR-INVALID-PRICE)
        (asserts! (< min-reward max-reward) (err u108))
        
        (map-set box-tiers tier-id {
            name: name,
            price: price,
            min-reward: min-reward,
            max-reward: max-reward,
            active: active
        })
        (ok true)))

;; Admin function to pause/unpause contract
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (var-set contract-paused paused)
        (ok true)))

;; Admin function to withdraw contract balance
(define-public (withdraw-funds (amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (try! (as-contract (stx-transfer? amount tx-sender CONTRACT-OWNER)))
        (ok true)))

;; Read-only Functions

;; Get box information
(define-read-only (get-box (box-id uint))
    (map-get? boxes box-id))

;; Get box tier information
(define-read-only (get-box-tier (tier-id uint))
    (map-get? box-tiers tier-id))

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (map-get? user-stats user))

;; Get contract statistics
(define-read-only (get-contract-stats)
    {
        total-boxes-sold: (var-get total-boxes-sold),
        total-revenue: (var-get total-revenue),
        total-rewards-distributed: (var-get total-rewards-distributed),
        contract-balance: (stx-get-balance (as-contract tx-sender)),
        next-box-id: (var-get next-box-id),
        contract-paused: (var-get contract-paused)
    })

;; Check if user owns a specific box
(define-read-only (is-box-owner (box-id uint) (user principal))
    (match (map-get? boxes box-id)
        box-data (is-eq (get owner box-data) user)
        false))

;; Get all box IDs owned by a user (helper for frontend)
(define-read-only (get-user-box-count (user principal))
    (default-to u0 (get boxes-purchased (map-get? user-stats user))))

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT-OWNER)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (var-get contract-paused))