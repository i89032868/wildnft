;; Wildlife NFT Registry - Proof of Existence for Endangered Species
;; This contract allows conservation organizations to mint NFTs representing
;; documented wildlife encounters and manage endangered species registries

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-nft-not-found (err u102))
(define-constant err-species-not-found (err u103))
(define-constant err-species-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-invalid-coordinates (err u106))
(define-constant err-unauthorized-transfer (err u107))
(define-constant err-mint-failed (err u108))
(define-constant err-invalid-token-id (err u109))

;; Conservation Status Constants
(define-constant status-extinct u0)
(define-constant status-extinct-wild u1)
(define-constant status-critically-endangered u2)
(define-constant status-endangered u3)
(define-constant status-vulnerable u4)
(define-constant status-near-threatened u5)
(define-constant status-least-concern u6)

;; Data Variables
(define-data-var next-token-id uint u1)
(define-data-var next-species-id uint u1)
(define-data-var total-species uint u0)
(define-data-var total-nfts uint u0)

;; Define NFT
(define-non-fungible-token wildlife-nft uint)

;; Species Information Structure
(define-map species-registry
  uint
  {
    name: (string-ascii 100),
    scientific-name: (string-ascii 100),
    conservation-status: uint,
    description: (string-ascii 500),
    habitat: (string-ascii 200),
    population-estimate: uint,
    registered-by: principal,
    registration-date: uint
  }
)

;; NFT Metadata Structure
(define-map nft-metadata
  uint
  {
    species-id: uint,
    location: (string-ascii 200),
    coordinates: { lat: int, lng: int },
    documentation-date: uint,
    photographer: (string-ascii 100),
    organization: (string-ascii 150),
    notes: (string-ascii 300),
    minted-by: principal,
    mint-date: uint
  }
)

;; Authorized Minters Registry
(define-map authorized-minters principal bool)

;; Species name to ID mapping for quick lookup
(define-map species-name-map (string-ascii 100) uint)

;; Owner functions
(define-public (add-authorized-minter (minter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-minters minter true))
  )
)

(define-public (remove-authorized-minter (minter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-minters minter))
  )
)

;; Species Management Functions
(define-public (register-species 
  (name (string-ascii 100))
  (scientific-name (string-ascii 100))
  (conservation-status uint)
  (description (string-ascii 500))
  (habitat (string-ascii 200))
  (population-estimate uint)
)
  (let
    (
      (species-id (var-get next-species-id))
    )
    (begin
      (asserts! (or (is-eq tx-sender contract-owner) 
                   (default-to false (map-get? authorized-minters tx-sender))) 
               err-not-authorized)
      (asserts! (is-none (map-get? species-name-map name)) err-species-exists)
      (asserts! (is-valid-conservation-status conservation-status) err-invalid-status)
      
      (map-set species-registry species-id {
        name: name,
        scientific-name: scientific-name,
        conservation-status: conservation-status,
        description: description,
        habitat: habitat,
        population-estimate: population-estimate,
        registered-by: tx-sender,
        registration-date: stacks-block-height
      })
      
      (map-set species-name-map name species-id)
      (var-set next-species-id (+ species-id u1))
      (var-set total-species (+ (var-get total-species) u1))
      
      (ok species-id)
    )
  )
)

(define-public (update-conservation-status (species-id uint) (new-status uint))
  (let
    (
      (species-info (unwrap! (map-get? species-registry species-id) err-species-not-found))
    )
    (begin
      (asserts! (or (is-eq tx-sender contract-owner)
                   (is-eq tx-sender (get registered-by species-info))
                   (default-to false (map-get? authorized-minters tx-sender)))
               err-not-authorized)
      (asserts! (is-valid-conservation-status new-status) err-invalid-status)
      
      (map-set species-registry species-id 
        (merge species-info { conservation-status: new-status }))
      
      (ok true)
    )
  )
)

;; NFT Minting Function
(define-public (mint-wildlife-nft
  (species-id uint)
  (location (string-ascii 200))
  (lat int)
  (lng int)
  (photographer (string-ascii 100))
  (organization (string-ascii 150))
  (notes (string-ascii 300))
  (recipient principal)
)
  (let
    (
      (token-id (var-get next-token-id))
    )
    (begin
      (asserts! (or (is-eq tx-sender contract-owner)
                   (default-to false (map-get? authorized-minters tx-sender)))
               err-not-authorized)
      (asserts! (is-some (map-get? species-registry species-id)) err-species-not-found)
      (asserts! (is-valid-coordinates lat lng) err-invalid-coordinates)
      
      (try! (nft-mint? wildlife-nft token-id recipient))
      
      (map-set nft-metadata token-id {
        species-id: species-id,
        location: location,
        coordinates: { lat: lat, lng: lng },
        documentation-date: stacks-block-height,
        photographer: photographer,
        organization: organization,
        notes: notes,
        minted-by: tx-sender,
        mint-date: stacks-block-height
      })
      
      (var-set next-token-id (+ token-id u1))
      (var-set total-nfts (+ (var-get total-nfts) u1))
      
      (ok token-id)
    )
  )
)

;; NFT Transfer Function
(define-public (transfer-nft (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-some (map-get? nft-metadata token-id)) err-nft-not-found)
    (asserts! (is-eq tx-sender sender) err-unauthorized-transfer)
    
    (try! (nft-transfer? wildlife-nft token-id sender recipient))
    (ok true)
  )
)

;; Read-only functions for species information
(define-read-only (get-species-info (species-id uint))
  (map-get? species-registry species-id)
)

(define-read-only (get-species-by-name (name (string-ascii 100)))
  (match (map-get? species-name-map name)
    species-id (map-get? species-registry species-id)
    none
  )
)

(define-read-only (get-species-count)
  (var-get total-species)
)

;; Read-only functions for NFT information
(define-read-only (get-nft-info (token-id uint))
  (map-get? nft-metadata token-id)
)

(define-read-only (get-nft-owner (token-id uint))
  (nft-get-owner? wildlife-nft token-id)
)

(define-read-only (get-nft-count)
  (var-get total-nfts)
)

(define-read-only (get-next-token-id)
  (var-get next-token-id)
)

(define-read-only (get-next-species-id)
  (var-get next-species-id)
)

;; Authorization checking functions
(define-read-only (is-authorized-minter (minter principal))
  (default-to false (map-get? authorized-minters minter))
)

(define-read-only (is-contract-owner (address principal))
  (is-eq address contract-owner)
)

;; Conservation status helper functions
(define-read-only (is-valid-conservation-status (status uint))
  (and (>= status status-extinct) (<= status status-least-concern))
)

(define-read-only (get-conservation-status-name (status uint))
  (if (is-eq status status-extinct) "Extinct"
  (if (is-eq status status-extinct-wild) "Extinct in Wild"
  (if (is-eq status status-critically-endangered) "Critically Endangered"
  (if (is-eq status status-endangered) "Endangered"
  (if (is-eq status status-vulnerable) "Vulnerable"
  (if (is-eq status status-near-threatened) "Near Threatened"
  (if (is-eq status status-least-concern) "Least Concern"
      "Unknown")))))))
)

;; Coordinate validation helper
(define-read-only (is-valid-coordinates (lat int) (lng int))
  (and 
    (and (>= lat -900000) (<= lat 900000))   ;; Latitude: -90.0000 to 90.0000 (scaled by 10000)
    (and (>= lng -1800000) (<= lng 1800000)) ;; Longitude: -180.0000 to 180.0000 (scaled by 10000)
  )
)

;; Utility functions for getting species statistics
(define-read-only (get-species-by-status (status uint))
  (let
    (
      (species-list (list))
    )
    ;; Note: In a real implementation, you would iterate through all species
    ;; This is a simplified version for demonstration
    none
  )
)

;; Function to get total NFTs for a specific species
(define-read-only (count-nfts-for-species (species-id uint))
  ;; This would require iterating through all NFTs in a real implementation
  ;; Simplified for demonstration
  u0
)

;; Initialize contract with owner as authorized minter
(map-set authorized-minters contract-owner true)

;; title: wildlife-nft-registry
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

