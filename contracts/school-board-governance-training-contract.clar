(define-constant GOVERNANCE_COUNCIL tx-sender)

(define-data-var training-sessions uint u0)
(define-data-var policy-updates uint u0)

(define-map board-members
    { member: principal }
    { role: (string-ascii 50), joined-at: uint, status: (string-ascii 20) }
)

(define-map policy-documents
    { policy-id: uint }
    { title: (string-ascii 200), version: uint, approved-by: principal, created-at: uint }
)

(define-map training-records
    { member: principal, session-id: uint }
    { completion-status: bool, score: uint, completion-date: uint }
)

(define-public (add-board-member (member principal) (role (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender GOVERNANCE_COUNCIL) (err u1))
        (map-set board-members
            { member: member }
            { role: role, joined-at: u1, status: "active" }
        )
        (ok true)
    )
)

(define-public (create-policy (policy-id uint) (title (string-ascii 200)))
    (begin
        (asserts! (is-eq tx-sender GOVERNANCE_COUNCIL) (err u1))
        (map-set policy-documents
            { policy-id: policy-id }
            { title: title, version: u1, approved-by: tx-sender, created-at: u1 }
        )
        (var-set policy-updates (+ (var-get policy-updates) u1))
        (ok true)
    )
)

(define-public (record-training-completion (member principal) (session-id uint) (score uint))
    (begin
        (asserts! (<= score u100) (err u2))
        (map-set training-records
            { member: member, session-id: session-id }
            { completion-status: true, score: score, completion-date: u1 }
        )
        (var-set training-sessions (+ (var-get training-sessions) u1))
        (ok true)
    )
)

(define-read-only (get-board-member (member principal))
    (map-get? board-members { member: member })
)

(define-read-only (get-policy (policy-id uint))
    (map-get? policy-documents { policy-id: policy-id })
)

(define-read-only (get-training-record (member principal) (session-id uint))
    (map-get? training-records { member: member, session-id: session-id })
)

