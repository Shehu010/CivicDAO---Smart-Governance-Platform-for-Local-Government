;; Define constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-PROPOSAL-EXPIRED (err u104))
(define-constant ERR-MILESTONE-NOT-FOUND (err u105))
(define-constant ERR-REPUTATION-TOO-LOW (err u106))
(define-constant REPUTATION_DECAY_RATE u1)
(define-constant REPUTATION_DECAY_PERIOD u1000)
(define-constant EMERGENCY_VOTING_PERIOD u24)
(define-constant EMERGENCY_QUORUM_THRESHOLD u750)

;; Define data variables
(define-data-var total-proposals uint u0)
(define-data-var min-voting-period uint u144) ;; ~24 hours in blocks
(define-data-var quorum-threshold uint u500) ;; 50.0%
(define-data-var min-reputation-threshold uint u100)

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
        milestones: uint,
        category: (string-ascii 50)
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

(define-map reputation-scores
    { address: principal }
    {
        score: uint,
        proposals-submitted: uint,
        proposals-passed: uint,
        votes-cast: uint,
        last-activity-block: uint
    }
)
(define-map delegations
     { delegator: principal }
     { delegate: principal }
 )
(define-map emergency-proposals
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
        emergency-reason: (string-ascii 200)
    }
)

(define-data-var total-comments uint u0)

(define-map comments
    { comment-id: uint }
    {
        proposal-id: uint,
        commenter: principal,
        content: (string-ascii 300),
        timestamp: uint
    }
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

(define-read-only (get-reputation-score (address principal))
    (let ((rep-data (default-to
            { score: u0, proposals-submitted: u0, proposals-passed: u0, votes-cast: u0, last-activity-block: u0 }
            (map-get? reputation-scores { address: address })))
         (base-score (get score rep-data))
         (last-block (get last-activity-block rep-data))
         (blocks-passed (- stacks-block-height last-block))
         (decay-amount (/ (* blocks-passed REPUTATION_DECAY_RATE) REPUTATION_DECAY_PERIOD))
         (decayed-score (if (> decay-amount base-score) u0 (- base-score decay-amount))))
        decayed-score
    )
)

(define-read-only (get-reputation-stats (address principal))
    (map-get? reputation-scores { address: address })
)
(define-read-only (get-delegation (delegator principal))
    (map-get? delegations { delegator: delegator })
)

(define-read-only (get-comment (comment-id uint))
    (map-get? comments { comment-id: comment-id })
)

(define-read-only (get-emergency-proposal (proposal-id uint))
    (map-get? emergency-proposals { proposal-id: proposal-id })
)

;; Private functions
(define-private (is-active-proposal (proposal-id uint))
    (let ((proposal (unwrap! (get-proposal proposal-id) false)))
        (and
            (is-eq (get status proposal) "active")
            (<= stacks-block-height (get end-block proposal))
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

(define-private (update-reputation-submission (address principal))
    (let ((current-rep (default-to
            { score: u0, proposals-submitted: u0, proposals-passed: u0, votes-cast: u0, last-activity-block: u0 }
            (map-get? reputation-scores { address: address }))))
        (map-set reputation-scores
            { address: address }
            (merge current-rep
                {
                    score: (+ (get score current-rep) u10),
                    proposals-submitted: (+ (get proposals-submitted current-rep) u1),
                    last-activity-block: stacks-block-height
                }
            )
        )
    )
)

(define-private (update-reputation-voting (address principal))
    (let ((current-rep (default-to
            { score: u0, proposals-submitted: u0, proposals-passed: u0, votes-cast: u0, last-activity-block: u0 }
            (map-get? reputation-scores { address: address }))))
        (map-set reputation-scores
            { address: address }
            (merge current-rep
                {
                    score: (+ (get score current-rep) u5),
                    votes-cast: (+ (get votes-cast current-rep) u1),
                    last-activity-block: stacks-block-height
                }
            )
        )
    )
)

(define-private (update-reputation-success (address principal))
    (let ((current-rep (default-to
            { score: u0, proposals-submitted: u0, proposals-passed: u0, votes-cast: u0, last-activity-block: u0 }
            (map-get? reputation-scores { address: address }))))
        (map-set reputation-scores
            { address: address }
            (merge current-rep
                {
                    score: (+ (get score current-rep) u50),
                    proposals-passed: (+ (get proposals-passed current-rep) u1),
                    last-activity-block: stacks-block-height
                }
            )
        )
    )
)

(define-private (is-active-emergency-proposal (proposal-id uint))
    (let ((proposal (unwrap! (get-emergency-proposal proposal-id) false)))
        (and
            (is-eq (get status proposal) "active")
            (<= stacks-block-height (get end-block proposal))
        )
    )
)

(define-private (has-voted-emergency (proposal-id uint) (voter principal))
    (is-some (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

(define-private (add-emergency-yes-votes (proposal-id uint) (amount uint))
    (let ((proposal (unwrap! (get-emergency-proposal proposal-id) false)))
        (map-set emergency-proposals
            { proposal-id: proposal-id }
            (merge proposal { yes-votes: (+ (get yes-votes proposal) amount) })
        )
    )
)

(define-private (add-emergency-no-votes (proposal-id uint) (amount uint))
    (let ((proposal (unwrap! (get-emergency-proposal proposal-id) false)))
        (map-set emergency-proposals
            { proposal-id: proposal-id }
            (merge proposal { no-votes: (+ (get no-votes proposal) amount) })
        )
    )
)

;; Core functions
(define-public (register-stakeholder (voting-power uint))
    (let
        ((caller tx-sender))
        (map-set stakeholders
            { address: caller }
            {
                verified: true,
                voting-power: voting-power
            }
        )
        (map-set reputation-scores
            { address: caller }
            {
                score: u100,
                proposals-submitted: u0,
                proposals-passed: u0,
                votes-cast: u0,
                last-activity-block: stacks-block-height
            }
        )
        (ok true)
    )
)

(define-public (submit-proposal (title (string-ascii 100)) (description (string-ascii 500)) (amount uint) (milestone-count uint) (category (string-ascii 50)))
    (let
        ((caller tx-sender)
         (new-id (+ (var-get total-proposals) u1))


         (start-block stacks-block-height)
         (end-block (+ stacks-block-height (var-get min-voting-period))))
        
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (asserts! (>= (get-reputation-score caller) (var-get min-reputation-threshold)) ERR-REPUTATION-TOO-LOW)
        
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
                milestones: milestone-count,
                category: category
            }
        )
        (update-reputation-submission caller)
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
        (update-reputation-voting caller)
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

(define-public (finalize-proposal (proposal-id uint))
    (let
        ((caller tx-sender)
         (proposal (unwrap! (get-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND)))
        
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (asserts! (> stacks-block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
        
        (let ((total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
              (passed (> (get yes-votes proposal) (get no-votes proposal))))
            
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal { status: (if passed "passed" "rejected") })
            )
            
            (if passed
                (update-reputation-success (get proposer proposal))
                true
            )

            (ok passed)
        )
    )
)




































(define-public (delegate-voting-power (delegate principal))
    (let
        ((caller tx-sender))
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (asserts! (is-stakeholder delegate) ERR-NOT-AUTHORIZED)
        (map-set delegations
            { delegator: caller }
            { delegate: delegate }
        )
        (ok true)
    )
)

(define-public (revoke-delegation)
    (let
        ((caller tx-sender))
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (map-delete delegations
             { delegator: caller }
         )
         (ok true)
     )
)

(define-public (submit-comment (proposal-id uint) (content (string-ascii 300)))
    (let
        ((caller tx-sender)
         (new-id (+ (var-get total-comments) u1)))
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (get-proposal proposal-id)) ERR-PROPOSAL-NOT-FOUND)
        (map-set comments
            { comment-id: new-id }
            {
                proposal-id: proposal-id,
                commenter: caller,
                content: content,
                timestamp: stacks-block-height
            }
        )
        (var-set total-comments new-id)
        (ok new-id)
    )
)

(define-public (submit-emergency-proposal (title (string-ascii 100)) (description (string-ascii 500)) (amount uint) (emergency-reason (string-ascii 200)))
    (let
        ((caller tx-sender)
         (new-id (+ (var-get total-proposals) u1))
         (start-block stacks-block-height)
         (end-block (+ stacks-block-height EMERGENCY_VOTING_PERIOD)))
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (asserts! (>= (get-reputation-score caller) u200) ERR-REPUTATION-TOO-LOW)
        (map-set emergency-proposals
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
                emergency-reason: emergency-reason
            }
        )
        (update-reputation-submission caller)
        (var-set total-proposals new-id)
        (ok new-id)
    )
)

(define-public (vote-emergency (proposal-id uint) (vote-value bool))
    (let
        ((caller tx-sender)
         (proposal (unwrap! (get-emergency-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND))
         (voter-power (unwrap! (get-voting-power caller) ERR-NOT-AUTHORIZED)))
        (asserts! (is-active-emergency-proposal proposal-id) ERR-PROPOSAL-EXPIRED)
        (asserts! (not (has-voted-emergency proposal-id caller)) ERR-ALREADY-VOTED)
        (map-set votes
            { proposal-id: proposal-id, voter: caller }
            { vote: vote-value }
        )
        (if vote-value
            (add-emergency-yes-votes proposal-id voter-power)
            (add-emergency-no-votes proposal-id voter-power)
        )
        (update-reputation-voting caller)
        (ok true)
    )
)

(define-public (finalize-emergency-proposal (proposal-id uint))
    (let
        ((caller tx-sender)
         (proposal (unwrap! (get-emergency-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND)))
        (asserts! (is-stakeholder caller) ERR-NOT-AUTHORIZED)
        (asserts! (> stacks-block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
        (let ((total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
              (passed (and (> (get yes-votes proposal) (get no-votes proposal))
                           (>= (* (get yes-votes proposal) u1000) (* total-votes EMERGENCY_QUORUM_THRESHOLD)))))
            (map-set emergency-proposals
                { proposal-id: proposal-id }
                (merge proposal { status: (if passed "passed" "rejected") })
            )
            (if passed
                (update-reputation-success (get proposer proposal))
                true
            )
            (ok passed)
        )
    )
)

(define-public (revise-proposal (proposal-id uint) (new-title (string-ascii 100)) (new-description (string-ascii 500)) (new-amount uint))
    (let
        ((caller tx-sender)
         (proposal (unwrap! (get-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND)))
        (asserts! (is-eq caller (get proposer proposal)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status proposal) "active") ERR-PROPOSAL-EXPIRED)
        (asserts! (is-eq (+ (get yes-votes proposal) (get no-votes proposal)) u0) ERR-ALREADY-VOTED)
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { title: new-title, description: new-description, amount: new-amount })
        )
        (ok true)
    )
)
