
;; title: SkillEndorse
;; version: 1.0.0
;; summary: A professional skill endorsement and voting system
;; description: This contract allows users to create skill profiles, endorse skills of other users, 
;;              and manage a decentralized reputation system for professional skills.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-skill (err u104))
(define-constant err-self-endorsement (err u105))
(define-constant err-already-endorsed (err u106))

;; data vars
;;
(define-data-var next-skill-id uint u1)
(define-data-var contract-paused bool false)

;; data maps
;;
;; Map to store skill information
(define-map skills 
  { skill-id: uint }
  {
    name: (string-ascii 64),
    category: (string-ascii 32),
    creator: principal,
    created-at: uint,
    total-endorsements: uint,
    is-active: bool
  }
)

;; Map to store user endorsements for specific skills
(define-map endorsements
  { skill-id: uint, endorser: principal, endorsed-user: principal }
  {
    endorsed-at: uint,
    weight: uint,
    comment: (optional (string-utf8 256))
  }
)

;; Map to track if a user has already endorsed a specific skill for a specific user
(define-map endorsement-exists
  { skill-id: uint, endorser: principal, endorsed-user: principal }
  bool
)

;; Map to store user skill scores
(define-map user-skill-scores
  { user: principal, skill-id: uint }
  {
    total-endorsements: uint,
    average-weight: uint,
    last-updated: uint
  }
)

;; Map to store user profiles
(define-map user-profiles
  { user: principal }
  {
    display-name: (optional (string-utf8 64)),
    bio: (optional (string-utf8 256)),
    created-at: uint,
    total-skills: uint
  }
)

;; public functions
;;

;; Create a new skill category
(define-public (create-skill (name (string-ascii 64)) (category (string-ascii 32)))
  (let ((skill-id (var-get next-skill-id)))
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (> (len name) u0) err-invalid-skill)
    (asserts! (> (len category) u0) err-invalid-skill)
    
    (map-set skills 
      { skill-id: skill-id }
      {
        name: name,
        category: category,
        creator: tx-sender,
        created-at: block-height,
        total-endorsements: u0,
        is-active: true
      }
    )
    
    (var-set next-skill-id (+ skill-id u1))
    (ok skill-id)
  )
)

;; Create or update user profile
(define-public (create-profile (display-name (optional (string-utf8 64))) (bio (optional (string-utf8 256))))
  (begin
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    
    (map-set user-profiles
      { user: tx-sender }
      {
        display-name: display-name,
        bio: bio,
        created-at: block-height,
        total-skills: u0
      }
    )
    (ok true)
  )
)

;; Endorse a user's skill
(define-public (endorse-skill (skill-id uint) (endorsed-user principal) (weight uint) (comment (optional (string-utf8 256))))
  (let (
    (skill-exists (map-get? skills { skill-id: skill-id }))
    (already-endorsed (default-to false (map-get? endorsement-exists { skill-id: skill-id, endorser: tx-sender, endorsed-user: endorsed-user })))
    (current-score (map-get? user-skill-scores { user: endorsed-user, skill-id: skill-id }))
  )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (is-some skill-exists) err-not-found)
    (asserts! (not (is-eq tx-sender endorsed-user)) err-self-endorsement)
    (asserts! (not already-endorsed) err-already-endorsed)
    (asserts! (and (>= weight u1) (<= weight u10)) err-invalid-skill)
    
    ;; Record the endorsement
    (map-set endorsements
      { skill-id: skill-id, endorser: tx-sender, endorsed-user: endorsed-user }
      {
        endorsed-at: block-height,
        weight: weight,
        comment: comment
      }
    )
    
    ;; Mark that this endorsement exists
    (map-set endorsement-exists
      { skill-id: skill-id, endorser: tx-sender, endorsed-user: endorsed-user }
      true
    )
    
    ;; Update user skill scores
    (match current-score
      existing-score
      (map-set user-skill-scores
        { user: endorsed-user, skill-id: skill-id }
        {
          total-endorsements: (+ (get total-endorsements existing-score) u1),
          average-weight: (/ (+ (* (get average-weight existing-score) (get total-endorsements existing-score)) weight) 
                           (+ (get total-endorsements existing-score) u1)),
          last-updated: block-height
        }
      )
      (map-set user-skill-scores
        { user: endorsed-user, skill-id: skill-id }
        {
          total-endorsements: u1,
          average-weight: weight,
          last-updated: block-height
        }
      )
    )
    
    ;; Update skill total endorsements
    (match skill-exists
      skill-data
      (map-set skills
        { skill-id: skill-id }
        (merge skill-data { total-endorsements: (+ (get total-endorsements skill-data) u1) })
      )
      false
    )
    
    (ok true)
  )
)

;; Admin function to pause/unpause the contract
(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Admin function to deactivate a skill
(define-public (deactivate-skill (skill-id uint))
  (let ((skill-data (unwrap! (map-get? skills { skill-id: skill-id }) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set skills
      { skill-id: skill-id }
      (merge skill-data { is-active: false })
    )
    (ok true)
  )
)

;; read only functions
;;

;; Get skill information
(define-read-only (get-skill (skill-id uint))
  (map-get? skills { skill-id: skill-id })
)

;; Get user skill score
(define-read-only (get-user-skill-score (user principal) (skill-id uint))
  (map-get? user-skill-scores { user: user, skill-id: skill-id })
)

;; Get endorsement details
(define-read-only (get-endorsement (skill-id uint) (endorser principal) (endorsed-user principal))
  (map-get? endorsements { skill-id: skill-id, endorser: endorser, endorsed-user: endorsed-user })
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

;; Check if endorsement exists
(define-read-only (has-endorsed (skill-id uint) (endorser principal) (endorsed-user principal))
  (default-to false (map-get? endorsement-exists { skill-id: skill-id, endorser: endorser, endorsed-user: endorsed-user }))
)

;; Get next skill ID
(define-read-only (get-next-skill-id)
  (var-get next-skill-id)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  contract-owner
)

;; private functions
;;

;; Calculate weighted average (helper function)
(define-private (calculate-weighted-average (current-avg uint) (current-count uint) (new-weight uint))
  (/ (+ (* current-avg current-count) new-weight) (+ current-count u1))
)
