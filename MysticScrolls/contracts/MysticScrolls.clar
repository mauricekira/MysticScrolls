;; Mystic Scrolls - ERC-721 equivalent NFT contract for Stacks blockchain
;; An enchanted scroll library system with spell-casting, ritual magic, and arcane trading

;; Define the NFT
(define-non-fungible-token enchanted-scroll uint)

;; Constants
(define-constant archmage tx-sender)
(define-constant err-archmage-only (err u100))
(define-constant err-not-scroll-bearer (err u101))
(define-constant err-scroll-not-inscribed (err u102))
(define-constant err-grimoire-sealed (err u103))
(define-constant err-library-full (err u104))
(define-constant err-ritual-overflow (err u105))
(define-constant err-sanctum-dormant (err u106))
(define-constant err-invalid-tithe-amount (err u107))
(define-constant err-scroll-inscribed (err u108))
(define-constant err-insufficient-mana (err u109))
(define-constant err-casting-forbidden (err u110))

;; Data variables
(define-data-var last-scroll-id uint u0)
(define-data-var mystical-base-uri (string-ascii 256) "https://api.mysticscrolls.realm/scrolls/")
(define-data-var grimoire-sealed bool false)
(define-data-var library-capacity uint u10000)
(define-data-var sanctum-active bool true)
(define-data-var tithe-amount uint u500) ;; 5% = 500 basis points
(define-data-var offering-altar principal tx-sender)
(define-data-var mana-cost uint u0) ;; Price in microSTX

;; Data maps
(define-map scroll-archives uint {
    rune: (string-ascii 64),
    incantation: (string-ascii 256),
    circle: (string-ascii 256),
    enchantments: (string-ascii 512)
})

(define-map casting-permissions {bearer: principal, caster: principal} bool)
(define-map scroll-keepers uint principal)
(define-map bearer-scroll-count principal uint)
(define-map mystical-adepts principal bool)
(define-map scroll-appraisal uint uint)
(define-map scroll-ward uint bool)

;; Private functions
(define-private (is-scroll-bearer (scroll-id uint) (user principal))
    (is-eq user (unwrap! (nft-get-owner? enchanted-scroll scroll-id) false)))

(define-private (is-permitted-caster (bearer principal) (caster principal))
    (default-to false (map-get? casting-permissions {bearer: bearer, caster: caster})))

(define-private (is-scroll-keeper (scroll-id uint) (user principal))
    (match (map-get? scroll-keepers scroll-id)
        keeper (is-eq keeper user)
        false))

(define-private (is-mystical-adept (user principal))
    (default-to false (map-get? mystical-adepts user)))

(define-private (update-bearer-scroll-count (bearer principal) (delta int))
    (let ((current-count (default-to u0 (map-get? bearer-scroll-count bearer))))
        (if (> delta 0)
            (map-set bearer-scroll-count bearer (+ current-count (to-uint delta)))
            (map-set bearer-scroll-count bearer (if (>= current-count (to-uint (- delta))) 
                                                (- current-count (to-uint (- delta))) 
                                                u0)))))

(define-private (calculate-tithe-fee (appraisal uint))
    (/ (* appraisal (var-get tithe-amount)) u10000))

(define-private (add-mystical-adept-helper (user principal))
    (map-set mystical-adepts user true))

;; Read-only functions
(define-read-only (get-last-scroll-id)
    (ok (var-get last-scroll-id)))

(define-read-only (get-scroll-uri (scroll-id uint))
    (ok (concat (var-get mystical-base-uri) "scroll")))

(define-read-only (get-scroll-bearer (scroll-id uint))
    (ok (nft-get-owner? enchanted-scroll scroll-id)))

(define-read-only (get-scroll-archives (scroll-id uint))
    (map-get? scroll-archives scroll-id))

(define-read-only (get-library-capacity)
    (ok (var-get library-capacity)))

(define-read-only (get-mystical-base-uri)
    (ok (var-get mystical-base-uri)))

(define-read-only (get-sanctum-status)
    (ok (var-get sanctum-active)))

(define-read-only (get-tithe-info)
    (ok {amount: (var-get tithe-amount), altar: (var-get offering-altar)}))

(define-read-only (get-mana-cost)
    (ok (var-get mana-cost)))

(define-read-only (scroll-balance-of (bearer principal))
    (ok (default-to u0 (map-get? bearer-scroll-count bearer))))

(define-read-only (get-scroll-keeper (scroll-id uint))
    (map-get? scroll-keepers scroll-id))

(define-read-only (is-permitted-for-all-scrolls (bearer principal) (caster principal))
    (is-permitted-caster bearer caster))

(define-read-only (total-scrolls-inscribed)
    (ok (var-get last-scroll-id)))

(define-read-only (get-scroll-appraisal (scroll-id uint))
    (map-get? scroll-appraisal scroll-id))

(define-read-only (is-scroll-ward-active (scroll-id uint))
    (default-to false (map-get? scroll-ward scroll-id)))

;; Public functions

;; Inscribe a new scroll NFT (archmage only)
(define-public (inscribe-scroll (recipient principal) (rune (string-ascii 64)) (incantation (string-ascii 256)) (circle (string-ascii 256)) (enchantments (string-ascii 512)))
    (let 
        (
            (scroll-id (+ (var-get last-scroll-id) u1))
            (inscription-cost (var-get mana-cost))
        )
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (asserts! (var-get sanctum-active) err-sanctum-dormant)
        (asserts! (<= scroll-id (var-get library-capacity)) err-library-full)
        (if (> inscription-cost u0)
            (try! (stx-transfer? inscription-cost tx-sender (var-get offering-altar)))
            true)
        (try! (nft-mint? enchanted-scroll scroll-id recipient))
        (map-set scroll-archives scroll-id {
            rune: rune,
            incantation: incantation, 
            circle: circle,
            enchantments: enchantments
        })
        (update-bearer-scroll-count recipient 1)
        (var-set last-scroll-id scroll-id)
        (ok scroll-id)))

;; Public scroll inscription (for mystical adepts or open realm)
(define-public (public-inscribe-scroll (rune (string-ascii 64)) (incantation (string-ascii 256)) (circle (string-ascii 256)) (enchantments (string-ascii 512)))
    (let 
        (
            (scroll-id (+ (var-get last-scroll-id) u1))
            (inscription-cost (var-get mana-cost))
        )
        (asserts! (var-get sanctum-active) err-sanctum-dormant)
        (asserts! (or (is-mystical-adept tx-sender) (is-eq (var-get mana-cost) u0)) err-archmage-only)
        (asserts! (<= scroll-id (var-get library-capacity)) err-library-full)
        (if (> inscription-cost u0)
            (try! (stx-transfer? inscription-cost tx-sender (var-get offering-altar)))
            true)
        (try! (nft-mint? enchanted-scroll scroll-id tx-sender))
        (map-set scroll-archives scroll-id {
            rune: rune,
            incantation: incantation, 
            circle: circle,
            enchantments: enchantments
        })
        (update-bearer-scroll-count tx-sender 1)
        (var-set last-scroll-id scroll-id)
        (ok scroll-id)))

;; Cast scroll NFT (enhanced with ward check)
(define-public (cast-scroll (scroll-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (var-get sanctum-active) err-sanctum-dormant)
        (asserts! (not (is-scroll-ward-active scroll-id)) err-casting-forbidden)
        (asserts! (or (is-scroll-bearer scroll-id tx-sender) 
                     (is-permitted-caster sender tx-sender)
                     (is-scroll-keeper scroll-id tx-sender))
                 err-not-scroll-bearer)
        (update-bearer-scroll-count sender -1)
        (update-bearer-scroll-count recipient 1)
        (map-delete scroll-keepers scroll-id)
        (nft-transfer? enchanted-scroll scroll-id sender recipient)))

;; Safe cast with mystical notation
(define-public (safe-cast-scroll (scroll-id uint) (sender principal) (recipient principal) (mystical-notation (buff 34)))
    (begin
        (try! (cast-scroll scroll-id sender recipient))
        (print mystical-notation)
        (ok true)))

;; Authorize specific scroll
(define-public (authorize-scroll-caster (scroll-id uint) (delegate principal))
    (let ((bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed)))
        (asserts! (is-eq tx-sender bearer) err-not-scroll-bearer)
        (ok (map-set scroll-keepers scroll-id delegate))))

;; Set permission for caster
(define-public (set-caster-permission (caster principal) (permitted bool))
    (ok (map-set casting-permissions {bearer: tx-sender, caster: caster} permitted)))

;; Disenchant scroll
(define-public (disenchant-scroll (scroll-id uint))
    (let ((bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed)))
        (asserts! (is-eq tx-sender bearer) err-not-scroll-bearer)
        (asserts! (not (is-scroll-ward-active scroll-id)) err-casting-forbidden)
        (update-bearer-scroll-count bearer -1)
        (map-delete scroll-archives scroll-id)
        (map-delete scroll-keepers scroll-id)
        (map-delete scroll-appraisal scroll-id)
        (map-delete scroll-ward scroll-id)
        (nft-burn? enchanted-scroll scroll-id bearer)))

;; Mystical marketplace functions
(define-public (list-scroll-for-barter (scroll-id uint) (price uint))
    (let ((bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed)))
        (asserts! (is-eq tx-sender bearer) err-not-scroll-bearer)
        (asserts! (> price u0) err-invalid-tithe-amount)
        (ok (map-set scroll-appraisal scroll-id price))))

(define-public (delist-scroll-from-barter (scroll-id uint))
    (let ((bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed)))
        (asserts! (is-eq tx-sender bearer) err-not-scroll-bearer)
        (ok (map-delete scroll-appraisal scroll-id))))

(define-public (acquire-scroll (scroll-id uint))
    (let 
        (
            (bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed))
            (barter-price (unwrap! (map-get? scroll-appraisal scroll-id) err-scroll-not-inscribed))
            (tithe-fee (calculate-tithe-fee barter-price))
            (bearer-payment (- barter-price tithe-fee))
        )
        (asserts! (not (is-eq tx-sender bearer)) err-not-scroll-bearer)
        (try! (stx-transfer? tithe-fee tx-sender (var-get offering-altar)))
        (try! (stx-transfer? bearer-payment tx-sender bearer))
        (try! (cast-scroll scroll-id bearer tx-sender))
        (map-delete scroll-appraisal scroll-id)
        (ok true)))

;; Admin administration functions

;; Activate/deactivate sanctum
(define-public (close-sanctum)
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (var-set sanctum-active false))))

(define-public (open-sanctum)
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (var-set sanctum-active true))))

;; Set mana cost
(define-public (set-mana-cost (new-cost uint))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (var-set mana-cost new-cost))))

;; Mystical adept management
(define-public (add-mystical-adept (user principal))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (map-set mystical-adepts user true))))

(define-public (remove-mystical-adept (user principal))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (map-delete mystical-adepts user))))

(define-public (batch-add-mystical-adepts (users (list 50 principal)))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (map add-mystical-adept-helper users))))

;; Activate/deactivate ward
(define-public (activate-ward (scroll-id uint))
    (let ((bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed)))
        (asserts! (is-eq tx-sender bearer) err-not-scroll-bearer)
        (ok (map-set scroll-ward scroll-id true))))

(define-public (deactivate-ward (scroll-id uint))
    (let ((bearer (unwrap! (nft-get-owner? enchanted-scroll scroll-id) err-scroll-not-inscribed)))
        (asserts! (is-eq tx-sender bearer) err-not-scroll-bearer)
        (ok (map-delete scroll-ward scroll-id))))

;; Tithe amount management
(define-public (set-tithe-amount (new-amount uint))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (asserts! (<= new-amount u2000) err-invalid-tithe-amount) ;; Max 20%
        (ok (var-set tithe-amount new-amount))))

(define-public (set-offering-altar (new-altar principal))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (var-set offering-altar new-altar))))

;; Emergency mystical extraction
(define-public (emergency-mystical-withdrawal)
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (let ((altar-balance (stx-get-balance (as-contract tx-sender))))
            (if (> altar-balance u0)
                (match (stx-transfer? altar-balance (as-contract tx-sender) archmage)
                    success (ok altar-balance)
                    error (err error))
                (ok u0)))))

;; Set mystical base URI (only archmage, only if grimoire not sealed)
(define-public (set-mystical-base-uri (new-mystical-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (asserts! (not (var-get grimoire-sealed)) err-grimoire-sealed)
        (ok (var-set mystical-base-uri new-mystical-uri))))

;; Seal grimoire metadata (irreversible)
(define-public (seal-grimoire)
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (var-set grimoire-sealed true))))

;; Update library capacity (only archmage)
(define-public (set-library-capacity (new-capacity uint))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (ok (var-set library-capacity new-capacity))))

;; Simplified ritual - inscribe multiple scrolls to the same bearer
(define-public (inscribe-ritual (recipient principal) (count uint) (base-rune (string-ascii 50)) (incantation (string-ascii 256)) (circle (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender archmage) err-archmage-only)
        (asserts! (<= count u10) err-ritual-overflow)
        (asserts! (<= (+ (var-get last-scroll-id) count) (var-get library-capacity)) err-library-full)
        (fold ritual-inscribe-fold (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) {
            recipient: recipient,
            base-rune: base-rune,
            incantation: incantation,
            circle: circle,
            count: count,
            current: u0,
            success: true
        })
        (ok count)))

(define-private (ritual-inscribe-fold (n uint) (data {recipient: principal, base-rune: (string-ascii 50), incantation: (string-ascii 256), circle: (string-ascii 256), count: uint, current: uint, success: bool}))
    (if (and (get success data) (<= (+ (get current data) u1) (get count data)))
        (let ((scroll-rune (default-to "Scroll" (as-max-len? (concat (get base-rune data) " ") u64))))
            (match (inscribe-scroll (get recipient data) scroll-rune (get incantation data) (get circle data) "")
                success (merge data {current: (+ (get current data) u1)})
                error (merge data {success: false})))
        data))

;; Initialize contract
(begin
    (print "Mystic Scrolls NFT contract inscribed successfully into the realm")
    (print {archmage: archmage, library-capacity: (var-get library-capacity)}))