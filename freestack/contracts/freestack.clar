;; MorphStack - Dynamic NFT Contract
;; Evolving NFTs that morph based on Bitcoin block data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-evolution (err u104))
(define-constant err-cooldown-active (err u105))

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var base-uri (string-ascii 256) "ipfs://")
(define-data-var evolution-cooldown uint u144) ;; ~24 hours in Bitcoin blocks

;; Evolution stages
(define-constant stage-egg u0)
(define-constant stage-larva u1)
(define-constant stage-pupa u2)
(define-constant stage-butterfly u3)
(define-constant max-stage u3)

;; NFT Trait
(define-non-fungible-token morphstack uint)

;; Data Maps
(define-map token-metadata
  uint
  {
    name: (string-ascii 50),
    evolution-stage: uint,
    birth-block: uint,
    last-evolution-block: uint,
    evolution-count: uint,
    genesis-hash: (buff 32)
  }
)

(define-map token-attributes
  uint
  {
    color: (string-ascii 20),
    pattern: (string-ascii 20),
    rarity: (string-ascii 20)
  }
)

;; Private Functions
(define-private (calculate-attributes (block-hash (buff 32)) (stage uint))
  (let
    (
      (hash-slice (unwrap-panic (as-max-len? block-hash u16)))
      (color-seed (mod (buff-to-uint-be hash-slice) u10))
      (pattern-seed (mod (/ (buff-to-uint-be hash-slice) u10) u10))
      (rarity-seed (mod (/ (buff-to-uint-be hash-slice) u100) u10))
    )
    {
      color: (if (< color-seed u3) "Red"
              (if (< color-seed u6) "Blue"
              (if (< color-seed u8) "Green" "Gold"))),
      pattern: (if (< pattern-seed u3) "Solid"
                (if (< pattern-seed u6) "Striped"
                (if (< pattern-seed u8) "Spotted" "Gradient"))),
      rarity: (if (< rarity-seed u2) "Legendary"
               (if (< rarity-seed u5) "Rare"
               (if (< rarity-seed u8) "Uncommon" "Common")))
    }
  )
)

;; Public Functions

;; Mint a new MorphStack NFT
(define-public (mint (token-name (string-ascii 50)))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (current-block block-height)
      (block-hash (unwrap-panic (get-block-info? id-header-hash (- block-height u1))))
    )
    (try! (nft-mint? morphstack token-id tx-sender))
    (map-set token-metadata token-id
      {
        name: token-name,
        evolution-stage: stage-egg,
        birth-block: current-block,
        last-evolution-block: current-block,
        evolution-count: u0,
        genesis-hash: block-hash
      }
    )
    (map-set token-attributes token-id (calculate-attributes block-hash stage-egg))
    (var-set last-token-id token-id)
    (ok token-id)
  )
)

;; Evolve your MorphStack NFT
(define-public (evolve (token-id uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? morphstack token-id) err-token-not-found))
      (metadata (unwrap! (map-get? token-metadata token-id) err-token-not-found))
      (current-stage (get evolution-stage metadata))
      (last-evolution (get last-evolution-block metadata))
      (blocks-passed (- block-height last-evolution))
      (block-hash (unwrap-panic (get-block-info? id-header-hash (- block-height u1))))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (< current-stage max-stage) err-invalid-evolution)
    (asserts! (>= blocks-passed (var-get evolution-cooldown)) err-cooldown-active)
    
    (let
      (
        (new-stage (+ current-stage u1))
      )
      (map-set token-metadata token-id
        (merge metadata {
          evolution-stage: new-stage,
          last-evolution-block: block-height,
          evolution-count: (+ (get evolution-count metadata) u1)
        })
      )
      (map-set token-attributes token-id (calculate-attributes block-hash new-stage))
      (ok true)
    )
  )
)

;; Transfer NFT
(define-public (transfer (id uint) (owner principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (nft-transfer? morphstack id owner recipient)
  )
)

;; Read-only functions

(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (some (var-get base-uri)))
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? morphstack token-id))
)

(define-read-only (get-token-metadata (token-id uint))
  (ok (map-get? token-metadata token-id))
)

(define-read-only (get-token-attributes (token-id uint))
  (ok (map-get? token-attributes token-id))
)

(define-read-only (get-evolution-stage (token-id uint))
  (ok (get evolution-stage (unwrap! (map-get? token-metadata token-id) err-token-not-found)))
)

(define-read-only (can-evolve (token-id uint))
  (match (map-get? token-metadata token-id)
    metadata
      (let
        (
          (current-stage (get evolution-stage metadata))
          (last-evolution (get last-evolution-block metadata))
          (blocks-passed (- block-height last-evolution))
        )
        (ok (and 
          (< current-stage max-stage)
          (>= blocks-passed (var-get evolution-cooldown))
        ))
      )
    (ok false)
  )
)

;; Admin functions

(define-public (set-base-uri (uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set base-uri uri))
  )
)

(define-public (set-evolution-cooldown (cooldown uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set evolution-cooldown cooldown))
  )
)