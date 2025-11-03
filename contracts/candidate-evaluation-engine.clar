;; Candidate Evaluation Engine Smart Contract
;; Analyzes resumes, conducts interviews, and generates objective candidate scores

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-score (err u104))
(define-constant err-invalid-input (err u105))

;; Score ranges
(define-constant min-score u0)
(define-constant max-score u100)

;; Evaluation weights (out of 100)
(define-constant resume-weight u25)
(define-constant interview-weight u30)
(define-constant technical-weight u30)
(define-constant soft-skills-weight u15)

;; Data Variables
(define-data-var total-candidates uint u0)
(define-data-var evaluators-count uint u0)

;; Data Maps
;; Store candidate profiles
(define-map candidates
  { candidate-id: uint }
  {
    wallet: principal,
    name: (string-ascii 100),
    years-experience: uint,
    education-level: uint,
    created-at: uint,
    is-active: bool
  }
)

;; Store resume evaluation scores
(define-map resume-scores
  { candidate-id: uint }
  {
    skills-match: uint,
    experience-score: uint,
    education-score: uint,
    total-score: uint,
    evaluated-by: principal,
    evaluated-at: uint
  }
)

;; Store interview evaluation scores
(define-map interview-scores
  { candidate-id: uint }
  {
    communication: uint,
    problem-solving: uint,
    cultural-fit: uint,
    motivation: uint,
    total-score: uint,
    evaluated-by: principal,
    evaluated-at: uint
  }
)

;; Store technical assessment scores
(define-map technical-scores
  { candidate-id: uint }
  {
    coding-ability: uint,
    system-design: uint,
    debugging-skills: uint,
    best-practices: uint,
    total-score: uint,
    evaluated-by: principal,
    evaluated-at: uint
  }
)

;; Store soft skills evaluation
(define-map soft-skills-scores
  { candidate-id: uint }
  {
    teamwork: uint,
    leadership: uint,
    adaptability: uint,
    total-score: uint,
    evaluated-by: principal,
    evaluated-at: uint
  }
)

;; Store final composite scores
(define-map composite-scores
  { candidate-id: uint }
  {
    resume-weighted: uint,
    interview-weighted: uint,
    technical-weighted: uint,
    soft-skills-weighted: uint,
    final-score: uint,
    calculated-at: uint
  }
)

;; Store authorized evaluators
(define-map evaluators
  { evaluator: principal }
  { authorized: bool, added-at: uint }
)

;; Private Functions
(define-private (is-valid-score (score uint))
  (and (>= score min-score) (<= score max-score))
)

(define-private (calculate-average (a uint) (b uint) (c uint) (d uint))
  (/ (+ a b c d) u4)
)

(define-private (calculate-weighted-score (score uint) (weight uint))
  (/ (* score weight) u100)
)

;; Read-only Functions
(define-read-only (get-candidate (candidate-id uint))
  (map-get? candidates { candidate-id: candidate-id })
)

(define-read-only (get-resume-score (candidate-id uint))
  (map-get? resume-scores { candidate-id: candidate-id })
)

(define-read-only (get-interview-score (candidate-id uint))
  (map-get? interview-scores { candidate-id: candidate-id })
)

(define-read-only (get-technical-score (candidate-id uint))
  (map-get? technical-scores { candidate-id: candidate-id })
)

(define-read-only (get-soft-skills-score (candidate-id uint))
  (map-get? soft-skills-scores { candidate-id: candidate-id })
)

(define-read-only (get-composite-score (candidate-id uint))
  (map-get? composite-scores { candidate-id: candidate-id })
)

(define-read-only (get-total-candidates)
  (ok (var-get total-candidates))
)

(define-read-only (is-evaluator (evaluator principal))
  (default-to false
    (get authorized (map-get? evaluators { evaluator: evaluator }))
  )
)

;; Public Functions
(define-public (add-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-evaluator evaluator)) err-already-exists)
    (map-set evaluators
      { evaluator: evaluator }
      { authorized: true, added-at: stacks-block-height }
    )
    (var-set evaluators-count (+ (var-get evaluators-count) u1))
    (ok true)
  )
)

(define-public (register-candidate (name (string-ascii 100)) (years-exp uint) (edu-level uint))
  (let
    (
      (candidate-id (+ (var-get total-candidates) u1))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (is-none (get-candidate candidate-id)) err-already-exists)
    (map-set candidates
      { candidate-id: candidate-id }
      {
        wallet: tx-sender,
        name: name,
        years-experience: years-exp,
        education-level: edu-level,
        created-at: stacks-block-height,
        is-active: true
      }
    )
    (var-set total-candidates candidate-id)
    (ok candidate-id)
  )
)

(define-public (evaluate-resume (candidate-id uint) (skills uint) (experience uint) (education uint))
  (let
    (
      (total (calculate-average skills experience education education))
    )
    (asserts! (is-evaluator tx-sender) err-unauthorized)
    (asserts! (is-some (get-candidate candidate-id)) err-not-found)
    (asserts! (is-valid-score skills) err-invalid-score)
    (asserts! (is-valid-score experience) err-invalid-score)
    (asserts! (is-valid-score education) err-invalid-score)
    (map-set resume-scores
      { candidate-id: candidate-id }
      {
        skills-match: skills,
        experience-score: experience,
        education-score: education,
        total-score: total,
        evaluated-by: tx-sender,
        evaluated-at: stacks-block-height
      }
    )
    (ok total)
  )
)

(define-public (evaluate-interview (candidate-id uint) (comm uint) (problem uint) (culture uint) (motiv uint))
  (let
    (
      (total (calculate-average comm problem culture motiv))
    )
    (asserts! (is-evaluator tx-sender) err-unauthorized)
    (asserts! (is-some (get-candidate candidate-id)) err-not-found)
    (asserts! (is-valid-score comm) err-invalid-score)
    (asserts! (is-valid-score problem) err-invalid-score)
    (asserts! (is-valid-score culture) err-invalid-score)
    (asserts! (is-valid-score motiv) err-invalid-score)
    (map-set interview-scores
      { candidate-id: candidate-id }
      {
        communication: comm,
        problem-solving: problem,
        cultural-fit: culture,
        motivation: motiv,
        total-score: total,
        evaluated-by: tx-sender,
        evaluated-at: stacks-block-height
      }
    )
    (ok total)
  )
)

(define-public (evaluate-technical (candidate-id uint) (coding uint) (design uint) (debug uint) (practices uint))
  (let
    (
      (total (calculate-average coding design debug practices))
    )
    (asserts! (is-evaluator tx-sender) err-unauthorized)
    (asserts! (is-some (get-candidate candidate-id)) err-not-found)
    (asserts! (is-valid-score coding) err-invalid-score)
    (asserts! (is-valid-score design) err-invalid-score)
    (asserts! (is-valid-score debug) err-invalid-score)
    (asserts! (is-valid-score practices) err-invalid-score)
    (map-set technical-scores
      { candidate-id: candidate-id }
      {
        coding-ability: coding,
        system-design: design,
        debugging-skills: debug,
        best-practices: practices,
        total-score: total,
        evaluated-by: tx-sender,
        evaluated-at: stacks-block-height
      }
    )
    (ok total)
  )
)

(define-public (evaluate-soft-skills (candidate-id uint) (team uint) (leader uint) (adapt uint))
  (let
    (
      (total (/ (+ team leader adapt) u3))
    )
    (asserts! (is-evaluator tx-sender) err-unauthorized)
    (asserts! (is-some (get-candidate candidate-id)) err-not-found)
    (asserts! (is-valid-score team) err-invalid-score)
    (asserts! (is-valid-score leader) err-invalid-score)
    (asserts! (is-valid-score adapt) err-invalid-score)
    (map-set soft-skills-scores
      { candidate-id: candidate-id }
      {
        teamwork: team,
        leadership: leader,
        adaptability: adapt,
        total-score: total,
        evaluated-by: tx-sender,
        evaluated-at: stacks-block-height
      }
    )
    (ok total)
  )
)

(define-public (calculate-composite-score (candidate-id uint))
  (let
    (
      (resume (default-to u0 (get total-score (get-resume-score candidate-id))))
      (interview (default-to u0 (get total-score (get-interview-score candidate-id))))
      (technical (default-to u0 (get total-score (get-technical-score candidate-id))))
      (soft (default-to u0 (get total-score (get-soft-skills-score candidate-id))))
      (weighted-resume (calculate-weighted-score resume resume-weight))
      (weighted-interview (calculate-weighted-score interview interview-weight))
      (weighted-technical (calculate-weighted-score technical technical-weight))
      (weighted-soft (calculate-weighted-score soft soft-skills-weight))
      (final (+ weighted-resume (+ weighted-interview (+ weighted-technical weighted-soft))))
    )
    (asserts! (is-evaluator tx-sender) err-unauthorized)
    (asserts! (is-some (get-candidate candidate-id)) err-not-found)
    (map-set composite-scores
      { candidate-id: candidate-id }
      {
        resume-weighted: weighted-resume,
        interview-weighted: weighted-interview,
        technical-weighted: weighted-technical,
        soft-skills-weighted: weighted-soft,
        final-score: final,
        calculated-at: stacks-block-height
      }
    )
    (ok final)
  )
)

(define-public (deactivate-candidate (candidate-id uint))
  (let
    (
      (candidate (unwrap! (get-candidate candidate-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set candidates
      { candidate-id: candidate-id }
      (merge candidate { is-active: false })
    )
    (ok true)
  )
)


;; title: candidate-evaluation-engine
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

