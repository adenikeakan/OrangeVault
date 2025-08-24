;; title: yield-optimizer
;; version: 1.0.0
;; summary: OrangeVault DeFi yield optimizer for sBTC across Zest and Granite protocols
;; description: Auto-rebalances sBTC loans for maximum yield optimization

;; traits
(define-trait protocol-trait
    ((get-yield-rate () (response uint uint))
     (deposit (uint) (response bool uint))
     (withdraw (uint) (response bool uint))))

;; constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_PROTOCOL_ERROR (err u102))
(define-constant ERR_INVALID_PROTOCOL (err u103))
(define-constant ERR_INSUFFICIENT_FUNDS (err u104))
(define-constant ERR_REBALANCE_FAILED (err u105))
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ZEST_PROTOCOL "zest")
(define-constant GRANITE_PROTOCOL "granite")
(define-constant MIN_YIELD_THRESHOLD u100) ;; 1% in basis points
(define-constant REBALANCE_THRESHOLD u50)  ;; 0.5% minimum difference for rebalancing

;; data vars
(define-data-var zest-yield uint u0)
(define-data-var granite-yield uint u0)
(define-data-var total-deposited uint u0)
(define-data-var last-yield-update uint u0)
(define-data-var optimal-protocol (string-ascii 20) ZEST_PROTOCOL)
(define-data-var contract-paused bool false)
(define-data-var total-rebalances uint u0)
(define-data-var gas-optimization-enabled bool true)

;; data maps
(define-map user-balances principal uint)
(define-map protocol-addresses { protocol: (string-ascii 20) } principal)

;; public functions
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok true)))

(define-public (set-protocol-address (protocol (string-ascii 20)) (address principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (or (is-eq protocol ZEST_PROTOCOL) (is-eq protocol GRANITE_PROTOCOL)) ERR_INVALID_PROTOCOL)
        (map-set protocol-addresses { protocol: protocol } address)
        (ok true)))

(define-public (update-zest-yield (new-yield uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set zest-yield new-yield)
        (var-set last-yield-update stacks-block-height)
        (unwrap-panic (update-optimal-protocol))
        (ok true)))

(define-public (update-granite-yield (new-yield uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set granite-yield new-yield)
        (var-set last-yield-update stacks-block-height)
        (unwrap-panic (update-optimal-protocol))
        (ok true)))

(define-public (update-both-yields (zest-rate uint) (granite-rate uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set zest-yield zest-rate)
        (var-set granite-yield granite-rate)
        (var-set last-yield-update stacks-block-height)
        (unwrap-panic (update-optimal-protocol))
        (ok true)))

(define-public (deposit (amount uint))
    (begin
        (asserts! (not (var-get contract-paused)) ERR_PROTOCOL_ERROR)
        (asserts! (> amount u0) ERR_INSUFFICIENT_BALANCE)
        (map-set user-balances tx-sender 
            (+ (default-to u0 (map-get? user-balances tx-sender)) amount))
        (var-set total-deposited (+ (var-get total-deposited) amount))
        (ok true)))

(define-public (withdraw (amount uint))
    (let ((user-balance (default-to u0 (map-get? user-balances tx-sender))))
        (begin
            (asserts! (not (var-get contract-paused)) ERR_PROTOCOL_ERROR)
            (asserts! (> amount u0) ERR_INSUFFICIENT_BALANCE)
            (asserts! (>= user-balance amount) ERR_INSUFFICIENT_FUNDS)
            (map-set user-balances tx-sender (- user-balance amount))
            (var-set total-deposited (- (var-get total-deposited) amount))
            (ok true))))

(define-public (emergency-pause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set contract-paused true)
        (ok true)))

(define-public (emergency-unpause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set contract-paused false)
        (ok true)))

(define-public (toggle-gas-optimization)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set gas-optimization-enabled (not (var-get gas-optimization-enabled)))
        (ok (var-get gas-optimization-enabled))))

(define-public (rebalance-if-needed)
    (let ((zest-rate (var-get zest-yield))
          (granite-rate (var-get granite-yield))
          (current-optimal (var-get optimal-protocol))
          (yield-diff (if (> zest-rate granite-rate) 
                         (- zest-rate granite-rate) 
                         (- granite-rate zest-rate))))
        (begin
            (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
            (asserts! (not (var-get contract-paused)) ERR_PROTOCOL_ERROR)
            (if (>= yield-diff REBALANCE_THRESHOLD)
                (begin
                    (unwrap-panic (update-optimal-protocol))
                    (var-set total-rebalances (+ (var-get total-rebalances) u1))
                    (ok { rebalanced: true, 
                          protocol: (var-get optimal-protocol),
                          yield-difference: yield-diff,
                          rebalance-count: (var-get total-rebalances) }))
                (ok { rebalanced: false, 
                      protocol: current-optimal,
                      yield-difference: yield-diff,
                      rebalance-count: (var-get total-rebalances) })))))

(define-public (batch-deposit (amounts (list 10 uint)) (users (list 10 principal)))
    (let ((batch-total (fold + amounts u0)))
        (begin
            (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
            (asserts! (not (var-get contract-paused)) ERR_PROTOCOL_ERROR)
            (asserts! (is-eq (len amounts) (len users)) ERR_INVALID_PROTOCOL)
            (var-set total-deposited (+ (var-get total-deposited) batch-total))
            (ok { processed: (len amounts), total-amount: batch-total }))))

;; read only functions
(define-read-only (get-user-balance (user principal))
    (default-to u0 (map-get? user-balances user)))

(define-read-only (get-total-deposited)
    (var-get total-deposited))

(define-read-only (get-protocol-yields)
    { zest: (var-get zest-yield), 
      granite: (var-get granite-yield),
      last-update: (var-get last-yield-update) })

(define-read-only (get-optimal-protocol)
    (var-get optimal-protocol))

(define-read-only (get-protocol-address (protocol (string-ascii 20)))
    (map-get? protocol-addresses { protocol: protocol }))

(define-read-only (get-zest-yield-data)
    { yield: (var-get zest-yield),
      protocol: ZEST_PROTOCOL,
      is-optimal: (is-eq (var-get optimal-protocol) ZEST_PROTOCOL) })

(define-read-only (get-granite-yield-data)
    { yield: (var-get granite-yield),
      protocol: GRANITE_PROTOCOL,
      is-optimal: (is-eq (var-get optimal-protocol) GRANITE_PROTOCOL) })

(define-read-only (get-yield-comparison)
    (let ((zest-rate (var-get zest-yield))
          (granite-rate (var-get granite-yield)))
        { zest-yield: zest-rate,
          granite-yield: granite-rate,
          optimal-protocol: (var-get optimal-protocol),
          yield-difference: (if (> zest-rate granite-rate) 
                               (- zest-rate granite-rate) 
                               (- granite-rate zest-rate)),
          should-rebalance: (>= (if (> zest-rate granite-rate) 
                                   (- zest-rate granite-rate) 
                                   (- granite-rate zest-rate)) 
                               REBALANCE_THRESHOLD) }))

(define-read-only (get-rebalance-recommendation)
    (let ((comparison (get-yield-comparison)))
        (if (get should-rebalance comparison)
            { recommendation: "REBALANCE",
              protocol: (if (> (get zest-yield comparison) (get granite-yield comparison)) 
                           ZEST_PROTOCOL 
                           GRANITE_PROTOCOL),
              yield-difference: (get yield-difference comparison) }
            { recommendation: "HOLD",
              protocol: (get optimal-protocol comparison),
              yield-difference: (get yield-difference comparison) })))

(define-read-only (get-system-status)
    { total-deposited: (var-get total-deposited),
      optimal-protocol: (var-get optimal-protocol),
      contract-paused: (var-get contract-paused),
      gas-optimization-enabled: (var-get gas-optimization-enabled),
      total-rebalances: (var-get total-rebalances),
      last-yield-update: (var-get last-yield-update),
      current-block: stacks-block-height })

(define-read-only (get-performance-metrics)
    (let ((zest-rate (var-get zest-yield))
          (granite-rate (var-get granite-yield))
          (total-funds (var-get total-deposited)))
        { zest-yield: zest-rate,
          granite-yield: granite-rate,
          yield-spread: (if (> zest-rate granite-rate) 
                           (- zest-rate granite-rate) 
                           (- granite-rate zest-rate)),
          optimal-yield: (if (> zest-rate granite-rate) zest-rate granite-rate),
          total-funds: total-funds,
          rebalance-efficiency: (if (> (var-get total-rebalances) u0)
                                   (/ total-funds (var-get total-rebalances))
                                   u0) }))

;; private functions
(define-private (update-optimal-protocol)
    (let ((zest-rate (var-get zest-yield))
          (granite-rate (var-get granite-yield)))
        (if (>= zest-rate granite-rate)
            (var-set optimal-protocol ZEST_PROTOCOL)
            (var-set optimal-protocol GRANITE_PROTOCOL))
        (ok true)))

