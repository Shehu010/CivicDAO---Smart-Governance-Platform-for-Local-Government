;; Define constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-PROPOSAL-EXPIRED (err u104))
(define-constant ERR-MILESTONE-NOT-FOUND (err u105))

;; Define data variables
(define-data-var total-proposals uint u0)
(define-data-var min-voting-period uint u144) ;; ~24 hours in blocks
(define-data-var quorum-threshold uint u500) ;; 50.0%

;; Define data maps
(define-map proposals
    { proposal-id: uint }
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        amount: uint,
        proposer: principal,
        start-block: uint,
        end-block: uint,
        status: (string-ascii 20),
        yes-votes: uint,
        no-votes: uint,
        milestones: uint
    }
)

(define-map milestones
    { proposal-id: uint, milestone-id: uint }
    {
        description: (string-ascii 200),
        amount: uint,
        completed: bool,
        released: bool
    }
)

(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool }
)

(define-map stakeholders
    { address: principal }
    {
        verified: bool,
        voting-power: uint
    }
)

;; Core functions
(define-public (register-stakeholder (voting-power uint))
    (let
        ((caller tx-sender))
        (ok (map-set stakeholders
            { address: caller }
            {
                verified: true,
                voting-power: voting-power
            }
        ))
    )
)

(define-public (submit-proposal (title (string-ascii 100)) (description (string-ascii 500)) (amount uint) (milestone-count uint))
    (let
        ((caller tx-sender)
         (new-id (+ (var-get total-proposals) u1))


         (start-block block-height)
         (end-block (+ block-height (var-get min-voting-period))))
        
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        
        (map-set proposals
            { proposal-id: new-id }
            {
                title: title,
                description: description,
                amount: amount,
                proposer: caller,
                start-block: start-block,
                end-block: end-block,
                status: "active",
                yes-votes: u0,
                no-votes: u0,
                milestones: milestone-count
            }
        )
        (var-set total-proposals new-id)
        (ok new-id)
    )
)

(define-public (vote (proposal-id uint) (vote-value bool))
    (let
        ((caller tx-sender)
         (proposal (unwrap! (get-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND))
         (voter-power (unwrap! (get-voting-power caller) ERR-NOT-AUTHORIZED)))
        
        (asserts! (is-active-proposal proposal-id) ERR-PROPOSAL-EXPIRED)
        (asserts! (not (has-voted proposal-id caller)) ERR-ALREADY-VOTED)
        
        (map-set votes
            { proposal-id: proposal-id, voter: caller }
            { vote: vote-value }
        )
        
        (if vote-value
            (add-yes-votes proposal-id voter-power)
            (add-no-votes proposal-id voter-power)
        )
        (ok true)
    )
)

(define-public (complete-milestone (proposal-id uint) (milestone-id uint))
    (let
        ((caller tx-sender)
         (milestone (unwrap! (get-milestone proposal-id milestone-id) ERR-MILESTONE-NOT-FOUND)))
        
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        
        (map-set milestones
            { proposal-id: proposal-id, milestone-id: milestone-id }
            (merge milestone { completed: true })
        )
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-milestone (proposal-id uint) (milestone-id uint))
    (map-get? milestones { proposal-id: proposal-id, milestone-id: milestone-id })
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (is-stakeholder (address principal))
    (default-to false (get verified (map-get? stakeholders { address: address })))
)

(define-read-only (get-voting-power (address principal))
    (get voting-power (map-get? stakeholders { address: address }))
)

;; Private functions
(define-private (is-active-proposal (proposal-id uint))
    (let ((proposal (unwrap! (get-proposal proposal-id) false)))
        (and
            (is-eq (get status proposal) "active")
            (<= block-height (get end-block proposal))
        )
    )
)

(define-private (has-voted (proposal-id uint) (voter principal))
    (is-some (get-vote proposal-id voter))
)

(define-private (add-yes-votes (proposal-id uint) (amount uint))
    (let ((proposal (unwrap! (get-proposal proposal-id) false)))
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { yes-votes: (+ (get yes-votes proposal) amount) })
        )
    )
)

(define-private (add-no-votes (proposal-id uint) (amount uint))
    (let ((proposal (unwrap! (get-proposal proposal-id) false)))
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { no-votes: (+ (get no-votes proposal) amount) })
        )
    )
)