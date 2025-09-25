
;; title: brand-identity
;; version: 1.0.0
;; summary: IP Registry Smart Contract for Corporate Brand Identity and Visual Trademark Management
;; description: This contract manages the registration, ownership, and transfer of brand identities and visual trademarks on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_BRAND_NOT_FOUND (err u404))
(define-constant ERR_BRAND_ALREADY_EXISTS (err u409))
(define-constant ERR_INVALID_INPUT (err u400))
(define-constant ERR_NOT_OWNER (err u403))
(define-constant ERR_TRANSFER_FAILED (err u500))

;; data vars
;;
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var brand-counter uint u0)

;; data maps
;;
;; Main brand registry mapping brand-id to brand details
(define-map brands
    { brand-id: uint }
    {
        name: (string-ascii 64),
        description: (string-utf8 256),
        owner: principal,
        trademark-hash: (buff 32),
        logo-hash: (optional (buff 32)),
        created-at: uint,
        updated-at: uint,
        status: (string-ascii 16) ;; "active", "suspended", "transferred"
    }
)

;; Brand name to ID mapping for uniqueness
(define-map brand-names
    { name: (string-ascii 64) }
    { brand-id: uint }
)

;; Owner to brands mapping for easy lookup
(define-map owner-brands
    { owner: principal, brand-id: uint }
    { exists: bool }
)

;; Transfer requests mapping
(define-map transfer-requests
    { brand-id: uint }
    {
        from-owner: principal,
        to-owner: principal,
        requested-at: uint,
        expires-at: uint
    }
)

;; public functions
;;

;; Register a new brand identity
(define-public (register-brand (name (string-ascii 64))
                              (description (string-utf8 256))
                              (trademark-hash (buff 32))
                              (logo-hash (optional (buff 32))))
    (let ((brand-id (+ (var-get brand-counter) u1))
          (current-block block-height))
        (asserts! (> (len name) u0) ERR_INVALID_INPUT)
        (asserts! (is-none (map-get? brand-names { name: name })) ERR_BRAND_ALREADY_EXISTS)

        ;; Store brand details
        (map-set brands
            { brand-id: brand-id }
            {
                name: name,
                description: description,
                owner: tx-sender,
                trademark-hash: trademark-hash,
                logo-hash: logo-hash,
                created-at: current-block,
                updated-at: current-block,
                status: "active"
            }
        )

        ;; Map brand name to ID
        (map-set brand-names
            { name: name }
            { brand-id: brand-id }
        )

        ;; Map owner to brand
        (map-set owner-brands
            { owner: tx-sender, brand-id: brand-id }
            { exists: true }
        )

        ;; Increment counter
        (var-set brand-counter brand-id)

        (print {
            event: "brand-registered",
            brand-id: brand-id,
            name: name,
            owner: tx-sender
        })

        (ok brand-id)
    )
)

;; Update brand information (only by owner)
(define-public (update-brand (brand-id uint)
                            (description (string-utf8 256))
                            (logo-hash (optional (buff 32))))
    (let ((brand-info (unwrap! (map-get? brands { brand-id: brand-id }) ERR_BRAND_NOT_FOUND)))
        (asserts! (is-eq tx-sender (get owner brand-info)) ERR_NOT_OWNER)

        (map-set brands
            { brand-id: brand-id }
            (merge brand-info {
                description: description,
                logo-hash: logo-hash,
                updated-at: block-height
            })
        )

        (print {
            event: "brand-updated",
            brand-id: brand-id,
            owner: tx-sender
        })

        (ok true)
    )
)

;; Request brand transfer
(define-public (request-transfer (brand-id uint) (new-owner principal))
    (let ((brand-info (unwrap! (map-get? brands { brand-id: brand-id }) ERR_BRAND_NOT_FOUND))
          (current-block block-height)
          (expiry-block (+ current-block u144))) ;; ~24 hours in blocks
        (asserts! (is-eq tx-sender (get owner brand-info)) ERR_NOT_OWNER)
        (asserts! (not (is-eq tx-sender new-owner)) ERR_INVALID_INPUT)

        (map-set transfer-requests
            { brand-id: brand-id }
            {
                from-owner: tx-sender,
                to-owner: new-owner,
                requested-at: current-block,
                expires-at: expiry-block
            }
        )

        (print {
            event: "transfer-requested",
            brand-id: brand-id,
            from: tx-sender,
            to: new-owner
        })

        (ok true)
    )
)

;; Accept brand transfer
(define-public (accept-transfer (brand-id uint))
    (let ((transfer-req (unwrap! (map-get? transfer-requests { brand-id: brand-id }) ERR_BRAND_NOT_FOUND))
          (brand-info (unwrap! (map-get? brands { brand-id: brand-id }) ERR_BRAND_NOT_FOUND))
          (current-block block-height))
        (asserts! (is-eq tx-sender (get to-owner transfer-req)) ERR_UNAUTHORIZED)
        (asserts! (< current-block (get expires-at transfer-req)) ERR_TRANSFER_FAILED)

        ;; Update brand ownership
        (map-set brands
            { brand-id: brand-id }
            (merge brand-info {
                owner: tx-sender,
                updated-at: current-block,
                status: "transferred"
            })
        )

        ;; Remove old owner mapping
        (map-delete owner-brands
            { owner: (get from-owner transfer-req), brand-id: brand-id }
        )

        ;; Add new owner mapping
        (map-set owner-brands
            { owner: tx-sender, brand-id: brand-id }
            { exists: true }
        )

        ;; Remove transfer request
        (map-delete transfer-requests { brand-id: brand-id })

        (print {
            event: "transfer-completed",
            brand-id: brand-id,
            from: (get from-owner transfer-req),
            to: tx-sender
        })

        (ok true)
    )
)

;; Suspend brand (only contract owner)
(define-public (suspend-brand (brand-id uint))
    (let ((brand-info (unwrap! (map-get? brands { brand-id: brand-id }) ERR_BRAND_NOT_FOUND)))
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)

        (map-set brands
            { brand-id: brand-id }
            (merge brand-info {
                status: "suspended",
                updated-at: block-height
            })
        )

        (print {
            event: "brand-suspended",
            brand-id: brand-id
        })

        (ok true)
    )
)

;; read only functions
;;

;; Get brand information by ID
(define-read-only (get-brand (brand-id uint))
    (map-get? brands { brand-id: brand-id })
)

;; Get brand ID by name
(define-read-only (get-brand-by-name (name (string-ascii 64)))
    (match (map-get? brand-names { name: name })
        name-info (map-get? brands { brand-id: (get brand-id name-info) })
        none
    )
)

;; Check if user owns a brand
(define-read-only (is-brand-owner (owner principal) (brand-id uint))
    (is-some (map-get? owner-brands { owner: owner, brand-id: brand-id }))
)

;; Get transfer request details
(define-read-only (get-transfer-request (brand-id uint))
    (map-get? transfer-requests { brand-id: brand-id })
)

;; Get current brand counter
(define-read-only (get-brand-counter)
    (var-get brand-counter)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (var-get contract-owner)
)

;; Check if brand name is available
(define-read-only (is-name-available (name (string-ascii 64)))
    (is-none (map-get? brand-names { name: name }))
)

;; private functions
;;

;; Helper function to validate brand status
(define-private (is-brand-active (brand-id uint))
    (match (map-get? brands { brand-id: brand-id })
        brand-info (is-eq (get status brand-info) "active")
        false
    )
)
