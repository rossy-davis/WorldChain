;; title: WorldChain
;; version: 1.0.0
;; summary: Tokenized registry for metaverse environments and virtual world design ownership claims
;; description: A decentralized registry that allows users to register, transfer, and manage
;; ownership claims for virtual world designs and metaverse environments.

;; traits
;;

;; token definitions
;; NFT token for virtual world ownership claims
(define-non-fungible-token virtual-world uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-world-already-exists (err u102))
(define-constant err-world-not-found (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-listing-not-found (err u105))
(define-constant err-cannot-buy-own-world (err u106))
(define-constant err-insufficient-payment (err u107))
(define-constant err-invalid-metadata (err u108))

;; data vars
;;
(define-data-var world-id-nonce uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% (basis points: 250/10000)

;; data maps
;;
;; Store world metadata
(define-map worlds
  uint
  {
    name: (string-ascii 100),
    description: (string-utf8 500),
    world-type: (string-ascii 50),
    creator: principal,
    created-at: uint,
    metadata-uri: (string-ascii 256)
  }
)

;; Store marketplace listings
(define-map listings
  uint
  {
    price: uint,
    seller: principal
  }
)

;; Track total worlds created by each user
(define-map user-world-count principal uint)

;; public functions
;;

;; Register a new virtual world design
(define-public (register-world
    (name (string-ascii 100))
    (description (string-utf8 500))
    (world-type (string-ascii 50))
    (metadata-uri (string-ascii 256)))
  (let
    (
      (world-id (+ (var-get world-id-nonce) u1))
      (current-count (default-to u0 (map-get? user-world-count tx-sender)))
    )
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-metadata)
    (asserts! (> (len metadata-uri) u0) err-invalid-metadata)

    ;; Mint NFT to creator
    (try! (nft-mint? virtual-world world-id tx-sender))

    ;; Store world metadata
    (map-set worlds world-id {
      name: name,
      description: description,
      world-type: world-type,
      creator: tx-sender,
      created-at: stacks-block-height,
      metadata-uri: metadata-uri
    })

    ;; Update user world count
    (map-set user-world-count tx-sender (+ current-count u1))

    ;; Increment nonce
    (var-set world-id-nonce world-id)

    (ok world-id)
  )
)

;; Transfer world ownership
(define-public (transfer-world (world-id uint) (recipient principal))
  (let
    (
      (owner (unwrap! (nft-get-owner? virtual-world world-id) err-world-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (try! (nft-transfer? virtual-world world-id tx-sender recipient))
    (ok true)
  )
)

;; List a world for sale
(define-public (list-world-for-sale (world-id uint) (price uint))
  (let
    (
      (owner (unwrap! (nft-get-owner? virtual-world world-id) err-world-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (asserts! (> price u0) err-invalid-price)

    (map-set listings world-id {
      price: price,
      seller: tx-sender
    })

    (ok true)
  )
)

;; Remove listing
(define-public (unlist-world (world-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings world-id) err-listing-not-found))
      (owner (unwrap! (nft-get-owner? virtual-world world-id) err-world-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (map-delete listings world-id)
    (ok true)
  )
)

;; Purchase a listed world
(define-public (buy-world (world-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings world-id) err-listing-not-found))
      (price (get price listing))
      (seller (get seller listing))
      (platform-fee (/ (* price (var-get platform-fee-percentage)) u10000))
      (seller-amount (- price platform-fee))
    )
    (asserts! (not (is-eq tx-sender seller)) err-cannot-buy-own-world)

    ;; Transfer payment to seller
    (try! (stx-transfer? seller-amount tx-sender seller))

    ;; Transfer platform fee to contract owner
    (try! (stx-transfer? platform-fee tx-sender contract-owner))

    ;; Transfer NFT to buyer
    (try! (nft-transfer? virtual-world world-id seller tx-sender))

    ;; Remove listing
    (map-delete listings world-id)

    (ok true)
  )
)

;; Update world metadata (only owner)
(define-public (update-world-metadata
    (world-id uint)
    (name (string-ascii 100))
    (description (string-utf8 500))
    (metadata-uri (string-ascii 256)))
  (let
    (
      (world (unwrap! (map-get? worlds world-id) err-world-not-found))
      (owner (unwrap! (nft-get-owner? virtual-world world-id) err-world-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (asserts! (> (len name) u0) err-invalid-metadata)
    (asserts! (> (len metadata-uri) u0) err-invalid-metadata)

    (map-set worlds world-id
      (merge world {
        name: name,
        description: description,
        metadata-uri: metadata-uri
      })
    )

    (ok true)
  )
)

;; Update platform fee (only contract owner)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-price) ;; Max 10%
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

;; read only functions
;;

;; Get world information
(define-read-only (get-world (world-id uint))
  (map-get? worlds world-id)
)

;; Get world owner
(define-read-only (get-world-owner (world-id uint))
  (ok (nft-get-owner? virtual-world world-id))
)

;; Get listing information
(define-read-only (get-listing (world-id uint))
  (map-get? listings world-id)
)

;; Get total worlds count
(define-read-only (get-total-worlds)
  (ok (var-get world-id-nonce))
)

;; Get user's world count
(define-read-only (get-user-world-count (user principal))
  (ok (default-to u0 (map-get? user-world-count user)))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Check if world exists
(define-read-only (world-exists (world-id uint))
  (ok (is-some (map-get? worlds world-id)))
)

;; private functions
;;
