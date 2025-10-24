;; SupplyGuard - Supply Chain Tracking Smart Contract
;; A decentralized supply chain tracker secured by Bitcoin through Stacks

;; Constants
(define-constant contract-deployer tx-sender)
(define-constant err-deployer-only (err u100))
(define-constant err-package-not-found (err u101))
(define-constant err-unauthorized-access (err u102))
(define-constant err-package-exists (err u103))
(define-constant err-invalid-status (err u104))

;; Data Variables
(define-data-var package-id-nonce uint u0)

;; Package Status Options
(define-constant STATUS-ORIGINATED u0)
(define-constant STATUS-IN-TRANSIT u1)
(define-constant STATUS-ARRIVED u2)
(define-constant STATUS-CONFIRMED u3)

;; Data Maps
(define-map tracked-packages
    { package-id: uint }
    {
        package-name: (string-ascii 100),
        originator: principal,
        current-owner: principal,
        status: uint,
        created-at: uint,
        updated-at: uint,
        origin-point: (string-ascii 100),
        destination-point: (string-ascii 100)
    }
)

(define-map package-trail
    { package-id: uint, event: uint }
    {
        owner: principal,
        status: uint,
        location: (string-ascii 100),
        timestamp: uint,
        description: (string-ascii 256)
    }
)

(define-map package-event-counter
    { package-id: uint }
    { count: uint }
)

(define-map authorized-agents
    { agent: principal, originator: principal }
    { authorized: bool }
)

;; Read-only functions
(define-read-only (get-package (package-id uint))
    (map-get? tracked-packages { package-id: package-id })
)

(define-read-only (get-event (package-id uint) (event uint))
    (map-get? package-trail { package-id: package-id, event: event })
)

(define-read-only (get-event-count (package-id uint))
    (default-to { count: u0 } (map-get? package-event-counter { package-id: package-id }))
)

(define-read-only (is-agent-authorized (agent principal) (originator principal))
    (default-to false (get authorized (map-get? authorized-agents { agent: agent, originator: originator })))
)

;; Private functions
(define-private (increment-event-counter (package-id uint))
    (let
        (
            (current-count (get count (get-event-count package-id)))
            (new-count (+ current-count u1))
        )
        (map-set package-event-counter
            { package-id: package-id }
            { count: new-count }
        )
        new-count
    )
)

;; Public functions
(define-public (create-package (package-name (string-ascii 100)) (origin-point (string-ascii 100)) (destination-point (string-ascii 100)))
    (let
        (
            (package-id (var-get package-id-nonce))
            (block-time stacks-block-height)
        )
        ;; Create package
        (map-set tracked-packages
            { package-id: package-id }
            {
                package-name: package-name,
                originator: tx-sender,
                current-owner: tx-sender,
                status: STATUS-ORIGINATED,
                created-at: block-time,
                updated-at: block-time,
                origin-point: origin-point,
                destination-point: destination-point
            }
        )
        ;; Initialize event counter
        (map-set package-event-counter
            { package-id: package-id }
            { count: u0 }
        )
        ;; Record initial event
        (map-set package-trail
            { package-id: package-id, event: u0 }
            {
                owner: tx-sender,
                status: STATUS-ORIGINATED,
                location: origin-point,
                timestamp: block-time,
                description: "Package created and originated"
            }
        )
        ;; Increment event counter
        (increment-event-counter package-id)
        ;; Increment package nonce
        (var-set package-id-nonce (+ package-id u1))
        (ok package-id)
    )
)

(define-public (update-package-status (package-id uint) (new-status uint) (location (string-ascii 100)) (description (string-ascii 256)))
    (let
        (
            (package-info (unwrap! (get-package package-id) err-package-not-found))
            (current-event (get count (get-event-count package-id)))
            (block-time stacks-block-height)
        )
        ;; Check if caller is current owner or authorized agent
        (asserts! (or 
            (is-eq tx-sender (get current-owner package-info))
            (is-agent-authorized tx-sender (get originator package-info))
        ) err-unauthorized-access)
        
        ;; Validate status
        (asserts! (<= new-status STATUS-CONFIRMED) err-invalid-status)
        
        ;; Update package
        (map-set tracked-packages
            { package-id: package-id }
            (merge package-info {
                status: new-status,
                updated-at: block-time
            })
        )
        
        ;; Add event
        (map-set package-trail
            { package-id: package-id, event: current-event }
            {
                owner: tx-sender,
                status: new-status,
                location: location,
                timestamp: block-time,
                description: description
            }
        )
        
        ;; Increment event counter
        (increment-event-counter package-id)
        (ok true)
    )
)

(define-public (transfer-ownership (package-id uint) (new-owner principal) (location (string-ascii 100)) (description (string-ascii 256)))
    (let
        (
            (package-info (unwrap! (get-package package-id) err-package-not-found))
            (current-event (get count (get-event-count package-id)))
            (block-time stacks-block-height)
        )
        ;; Check if caller is current owner or authorized agent
        (asserts! (or 
            (is-eq tx-sender (get current-owner package-info))
            (is-agent-authorized tx-sender (get originator package-info))
        ) err-unauthorized-access)
        
        ;; Update package owner
        (map-set tracked-packages
            { package-id: package-id }
            (merge package-info {
                current-owner: new-owner,
                updated-at: block-time,
                status: STATUS-IN-TRANSIT
            })
        )
        
        ;; Add event
        (map-set package-trail
            { package-id: package-id, event: current-event }
            {
                owner: new-owner,
                status: STATUS-IN-TRANSIT,
                location: location,
                timestamp: block-time,
                description: description
            }
        )
        
        ;; Increment event counter
        (increment-event-counter package-id)
        (ok true)
    )
)

(define-public (authorize-agent (agent principal))
    (begin
        (map-set authorized-agents
            { agent: agent, originator: tx-sender }
            { authorized: true }
        )
        (ok true)
    )
)

(define-public (deauthorize-agent (agent principal))
    (begin
        (map-set authorized-agents
            { agent: agent, originator: tx-sender }
            { authorized: false }
        )
        (ok true)
    )
)