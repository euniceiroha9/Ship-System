;; Maritime Insurance and Compliance Management System Contract
;; Blockchain-based platform for vessel registration, risk assessment, insurance policy management,
;; claims processing, and regulatory compliance tracking for maritime operations

;; Contract owner and system administrator
(define-constant contract-owner tx-sender)

;; Access control role definitions
(define-constant role-administrator u1)
(define-constant role-inspector u2)
(define-constant role-vessel-owner u3)

;; System error codes
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-VESSEL-NOT-FOUND (err u101))
(define-constant ERR-VESSEL-EXISTS (err u102))
(define-constant ERR-INVALID-RISK-SCORE (err u103))
(define-constant ERR-CLAIM-NOT-FOUND (err u104))
(define-constant ERR-CLAIM-FINALIZED (err u105))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u106))
(define-constant ERR-POLICY-EXPIRED (err u107))
(define-constant ERR-INVALID-DATE (err u108))
(define-constant ERR-CERTIFICATE-EXPIRED (err u109))
(define-constant ERR-INVALID-CLASSIFICATION (err u110))
(define-constant ERR-INVALID-ROLE (err u111))
(define-constant ERR-CONTRACT-DISABLED (err u112))
(define-constant ERR-SYSTEM-PAUSED (err u113))
(define-constant ERR-INVALID-BUILD-YEAR (err u114))
(define-constant ERR-INVALID-TONNAGE (err u115))
(define-constant ERR-INVALID-VALUE (err u116))
(define-constant ERR-INVALID-DURATION (err u117))
(define-constant ERR-CLAIM-EXCEEDS-LIMIT (err u118))
(define-constant ERR-FUTURE-DATE (err u119))
(define-constant ERR-INVALID-COMPLIANCE-SCORE (err u120))
(define-constant ERR-INVALID-PARAMETER (err u121))
(define-constant ERR-EMPTY-STRING (err u122))
(define-constant ERR-STRING-TOO-LONG (err u123))

;; Risk assessment configuration
(define-constant max-risk-score u100)
(define-constant min-risk-score u1)
(define-constant high-risk-threshold u70)
(define-constant medium-risk-threshold u40)

;; Insurance and claims configuration
(define-constant base-premium-rate u1000)
(define-constant risk-multiplier u10)
(define-constant max-claim-amount u10000000000)

;; Vessel registry data store
(define-map vessels
  { vessel-id: (string-ascii 20) }
  {
    owner: principal,
    name: (string-ascii 50),
    vessel-type: (string-ascii 20),
    imo-number: (string-ascii 15),
    flag-state: (string-ascii 3),
    gross-tonnage: uint,
    build-year: uint,
    risk-score: uint,
    annual-premium: uint,
    policy-expires-at: uint,
    last-inspection-at: uint,
    is-compliant: bool,
    is-active: bool,
    registered-at: uint
  }
)

;; Risk assessment records
(define-map risk-assessments
  { vessel-id: (string-ascii 20), assessment-id: uint }
  {
    assessor: principal,
    factors: {
      age-factor: uint,
      maintenance-factor: uint,
      route-factor: uint,
      crew-factor: uint,
      weather-factor: uint,
      cargo-factor: uint
    },
    total-score: uint,
    assessed-at: uint,
    valid-until: uint,
    notes: (string-ascii 200)
  }
)

;; Insurance claims tracking
(define-map claims
  { claim-id: uint }
  {
    vessel-id: (string-ascii 20),
    claimant: principal,
    amount-requested: uint,
    incident-type: (string-ascii 30),
    incident-date: uint,
    filed-at: uint,
    description: (string-ascii 300),
    status: (string-ascii 20),
    amount-approved: uint,
    processor: (optional principal),
    processed-at: (optional uint)
  }
)

;; Compliance inspection records
(define-map inspections
  { vessel-id: (string-ascii 20), inspection-id: uint }
  {
    inspector: principal,
    inspection-type: (string-ascii 30),
    conducted-at: uint,
    score: uint,
    deficiencies: (list 10 (string-ascii 100)),
    actions-required: (list 10 (string-ascii 100)),
    next-due: uint,
    certificate-issued: bool
  }
)

;; User permissions and roles
(define-map user-roles
  { user: principal }
  { 
    role: uint, 
    active: bool, 
    granted-by: principal, 
    granted-at: uint 
  }
)

;; System state variables
(define-data-var next-assessment-id uint u1)
(define-data-var next-claim-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var contract-active bool true)
(define-data-var system-paused bool false)

;; String validation helper
(define-private (is-valid-string (str (string-ascii 200)))
  (> (len str) u0)
)

;; Vessel ID format validation
(define-private (is-valid-vessel-id (id (string-ascii 20)))
  (and 
    (> (len id) u0)
    (<= (len id) u20)
  )
)

;; String length validation with max limit
(define-private (is-valid-length (str (string-ascii 300)) (max-len uint))
  (and 
    (> (len str) u0)
    (<= (len str) max-len)
  )
)

;; Role identifier validation
(define-private (is-valid-role (role uint))
  (and (>= role u1) (<= role u3))
)

;; Risk factor percentage validation
(define-private (is-valid-percentage (value uint))
  (and (>= value u0) (<= value u100))
)

;; Compliance score validation
(define-private (is-valid-score (score uint))
  (and (>= score u0) (<= score u100))
)

;; Principal address validation
(define-private (is-valid-principal (addr principal))
  (not (is-eq addr 'SP000000000000000000002Q6VF78))
)

;; Claim ID validation
(define-private (is-valid-claim-id (id uint))
  (and (> id u0) (< id u4294967295))
)

;; List element length validation
(define-private (is-valid-list-item (item (string-ascii 100)))
  (and (>= (len item) u0) (<= (len item) u100))
)

;; Complete list validation
(define-private (validate-string-list (items (list 10 (string-ascii 100))))
  (fold check-list-item items true)
)

;; List validation helper
(define-private (check-list-item (item (string-ascii 100)) (valid bool))
  (and valid (is-valid-list-item item))
)

;; Check if caller is contract owner
(define-read-only (is-contract-owner (user principal))
  (is-eq user contract-owner)
)

;; Verify user has required role
(define-read-only (has-role (user principal) (required-role uint))
  (match (map-get? user-roles { user: user })
    role-data (and (>= (get role role-data) required-role) (get active role-data))
    false
  )
)

;; Authorization check
(define-read-only (is-authorized (user principal) (required-role uint))
  (or (is-contract-owner user) (has-role user required-role))
)

;; Toggle system pause state
(define-public (set-system-pause (paused bool))
  (begin
    (asserts! (is-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (var-set system-paused paused)
    (ok paused)
  )
)

;; Permanently disable contract
(define-public (disable-contract)
  (begin
    (asserts! (is-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (var-set contract-active false)
    (ok true)
  )
)

;; Grant role to user
(define-public (grant-role (user principal) (role-id uint))
  (begin
    (asserts! (is-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal user) ERR-INVALID-PARAMETER)
    (asserts! (is-valid-role role-id) ERR-INVALID-ROLE)
    (ok (map-set user-roles
      { user: user }
      {
        role: role-id,
        active: true,
        granted-by: tx-sender,
        granted-at: block-height
      }
    ))
  )
)

;; Revoke user role
(define-public (revoke-role (user principal))
  (begin
    (asserts! (is-contract-owner tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-principal user) ERR-INVALID-PARAMETER)
    (ok (map-set user-roles
      { user: user }
      {
        role: u0,
        active: false,
        granted-by: tx-sender,
        granted-at: block-height
      }
    ))
  )
)

;; Register new vessel
(define-public (register-vessel 
  (vessel-id (string-ascii 20))
  (vessel-name (string-ascii 50))
  (type (string-ascii 20))
  (imo (string-ascii 15))
  (flag (string-ascii 3))
  (tonnage uint)
  (year uint))
  
  (let ((current-block block-height))
    (begin
      (asserts! (var-get contract-active) ERR-CONTRACT-DISABLED)
      (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
      (asserts! (is-valid-length vessel-name u50) ERR-EMPTY-STRING)
      (asserts! (is-valid-length type u20) ERR-EMPTY-STRING)
      (asserts! (is-valid-length imo u15) ERR-EMPTY-STRING)
      (asserts! (is-valid-length flag u3) ERR-EMPTY-STRING)
      (asserts! (is-none (map-get? vessels { vessel-id: vessel-id })) ERR-VESSEL-EXISTS)
      (asserts! (> year u1900) ERR-INVALID-BUILD-YEAR)
      (asserts! (> tonnage u0) ERR-INVALID-TONNAGE)
      
      (ok (map-set vessels
        { vessel-id: vessel-id }
        {
          owner: tx-sender,
          name: vessel-name,
          vessel-type: type,
          imo-number: imo,
          flag-state: flag,
          gross-tonnage: tonnage,
          build-year: year,
          risk-score: u50,
          annual-premium: u0,
          policy-expires-at: u0,
          last-inspection-at: u0,
          is-compliant: false,
          is-active: true,
          registered-at: current-block
        }
      ))
    )
  )
)

;; Update vessel status
(define-public (set-vessel-status (vessel-id (string-ascii 20)) (active bool))
  (let ((vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) ERR-VESSEL-NOT-FOUND)))
    (begin
      (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
      (asserts! (or (is-eq tx-sender (get owner vessel)) 
                   (is-authorized tx-sender role-administrator)) ERR-UNAUTHORIZED-ACCESS)
      
      (ok (map-set vessels
        { vessel-id: vessel-id }
        (merge vessel { is-active: active })
      ))
    )
  )
)

;; Calculate weighted risk score
(define-private (calculate-risk-score 
  (age uint)
  (maintenance uint)
  (route uint)
  (crew uint)
  (weather uint)
  (cargo uint))
  
  (let ((weighted-sum (+ 
    (* age u15)
    (* maintenance u25)
    (* route u20)
    (* crew u15)
    (* weather u15)
    (* cargo u10)
  )))
    (/ weighted-sum u100)
  )
)

;; Perform risk assessment
(define-public (assess-risk
  (vessel-id (string-ascii 20))
  (age-risk uint)
  (maintenance-risk uint)
  (route-risk uint)
  (crew-risk uint)
  (weather-risk uint)
  (cargo-risk uint)
  (notes (string-ascii 200)))
  
  (let (
    (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) ERR-VESSEL-NOT-FOUND))
    (assessment-id (var-get next-assessment-id))
    (total-risk (calculate-risk-score age-risk maintenance-risk route-risk crew-risk weather-risk cargo-risk))
  )
    (begin
      (asserts! (is-authorized tx-sender role-inspector) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
      (asserts! (is-valid-percentage age-risk) ERR-INVALID-RISK-SCORE)
      (asserts! (is-valid-percentage maintenance-risk) ERR-INVALID-RISK-SCORE)
      (asserts! (is-valid-percentage route-risk) ERR-INVALID-RISK-SCORE)
      (asserts! (is-valid-percentage crew-risk) ERR-INVALID-RISK-SCORE)
      (asserts! (is-valid-percentage weather-risk) ERR-INVALID-RISK-SCORE)
      (asserts! (is-valid-percentage cargo-risk) ERR-INVALID-RISK-SCORE)
      (asserts! (is-valid-length notes u200) ERR-EMPTY-STRING)
      
      (map-set risk-assessments
        { vessel-id: vessel-id, assessment-id: assessment-id }
        {
          assessor: tx-sender,
          factors: {
            age-factor: age-risk,
            maintenance-factor: maintenance-risk,
            route-factor: route-risk,
            crew-factor: crew-risk,
            weather-factor: weather-risk,
            cargo-factor: cargo-risk
          },
          total-score: total-risk,
          assessed-at: block-height,
          valid-until: (+ block-height u8640),
          notes: notes
        }
      )
      
      (map-set vessels
        { vessel-id: vessel-id }
        (merge vessel { risk-score: total-risk })
      )
      
      (var-set next-assessment-id (+ assessment-id u1))
      (ok total-risk)
    )
  )
)

;; Calculate insurance premium
(define-private (calculate-premium (risk uint) (value uint))
  (let ((multiplier (+ u100 (* risk risk-multiplier))))
    (/ (* value multiplier) u10000)
  )
)

;; Purchase insurance policy
(define-public (purchase-policy 
  (vessel-id (string-ascii 20))
  (insured-value uint)
  (duration-days uint))
  
  (let (
    (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) ERR-VESSEL-NOT-FOUND))
    (premium (calculate-premium (get risk-score vessel) insured-value))
  )
    (begin
      (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
      (asserts! (is-eq tx-sender (get owner vessel)) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (> insured-value u0) ERR-INVALID-VALUE)
      (asserts! (and (>= duration-days u30) (<= duration-days u365)) ERR-INVALID-DURATION)
      (ok (map-set vessels
        { vessel-id: vessel-id }
        (merge vessel {
          annual-premium: premium,
          policy-expires-at: (+ block-height (* duration-days u144))
        })
      ))
    )
  )
)

;; File insurance claim
(define-public (file-claim
  (vessel-id (string-ascii 20))
  (amount uint)
  (incident-type (string-ascii 30))
  (incident-date uint)
  (description (string-ascii 300)))
  
  (let (
    (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) ERR-VESSEL-NOT-FOUND))
    (claim-id (var-get next-claim-id))
  )
    (begin
      (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
      (asserts! (is-valid-length incident-type u30) ERR-EMPTY-STRING)
      (asserts! (is-valid-length description u300) ERR-EMPTY-STRING)
      (asserts! (is-eq tx-sender (get owner vessel)) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (> (get policy-expires-at vessel) block-height) ERR-POLICY-EXPIRED)
      (asserts! (<= amount max-claim-amount) ERR-CLAIM-EXCEEDS-LIMIT)
      (asserts! (<= incident-date block-height) ERR-FUTURE-DATE)
      
      (map-set claims
        { claim-id: claim-id }
        {
          vessel-id: vessel-id,
          claimant: tx-sender,
          amount-requested: amount,
          incident-type: incident-type,
          incident-date: incident-date,
          filed-at: block-height,
          description: description,
          status: "pending",
          amount-approved: u0,
          processor: none,
          processed-at: none
        }
      )
      
      (var-set next-claim-id (+ claim-id u1))
      (ok claim-id)
    )
  )
)

;; Process claim decision
(define-public (process-claim 
  (claim-id uint)
  (approve bool)
  (approved-amount uint))
  
  (let ((claim (unwrap! (map-get? claims { claim-id: claim-id }) ERR-CLAIM-NOT-FOUND)))
    (begin
      (asserts! (is-authorized tx-sender role-administrator) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-valid-claim-id claim-id) ERR-INVALID-PARAMETER)
      (asserts! (is-eq (get status claim) "pending") ERR-CLAIM-FINALIZED)
      
      (ok (map-set claims
        { claim-id: claim-id }
        (merge claim {
          status: (if approve "approved" "rejected"),
          amount-approved: (if approve approved-amount u0),
          processor: (some tx-sender),
          processed-at: (some block-height)
        })
      ))
    )
  )
)

;; Conduct compliance inspection
(define-public (inspect-vessel
  (vessel-id (string-ascii 20))
  (type (string-ascii 30))
  (compliance-score uint)
  (deficiencies (list 10 (string-ascii 100)))
  (actions (list 10 (string-ascii 100))))
  
  (let (
    (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) ERR-VESSEL-NOT-FOUND))
    (inspection-id (var-get next-inspection-id))
  )
    (begin
      (asserts! (is-authorized tx-sender role-inspector) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
      (asserts! (is-valid-length type u30) ERR-EMPTY-STRING)
      (asserts! (is-valid-score compliance-score) ERR-INVALID-COMPLIANCE-SCORE)
      (asserts! (validate-string-list deficiencies) ERR-STRING-TOO-LONG)
      (asserts! (validate-string-list actions) ERR-STRING-TOO-LONG)
      
      (map-set inspections
        { vessel-id: vessel-id, inspection-id: inspection-id }
        {
          inspector: tx-sender,
          inspection-type: type,
          conducted-at: block-height,
          score: compliance-score,
          deficiencies: deficiencies,
          actions-required: actions,
          next-due: (+ block-height u4320),
          certificate-issued: (>= compliance-score u80)
        }
      )
      
      (map-set vessels
        { vessel-id: vessel-id }
        (merge vessel {
          last-inspection-at: block-height,
          is-compliant: (>= compliance-score u80)
        })
      )
      
      (var-set next-inspection-id (+ inspection-id u1))
      (ok inspection-id)
    )
  )
)

;; Get vessel details
(define-read-only (get-vessel (vessel-id (string-ascii 20)))
  (begin
    (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
    (ok (map-get? vessels { vessel-id: vessel-id }))
  )
)

;; Get risk assessment
(define-read-only (get-assessment (vessel-id (string-ascii 20)) (assessment-id uint))
  (begin
    (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
    (ok (map-get? risk-assessments { vessel-id: vessel-id, assessment-id: assessment-id }))
  )
)

;; Get claim details
(define-read-only (get-claim (claim-id uint))
  (ok (map-get? claims { claim-id: claim-id }))
)

;; Get inspection record
(define-read-only (get-inspection (vessel-id (string-ascii 20)) (inspection-id uint))
  (begin
    (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
    (ok (map-get? inspections { vessel-id: vessel-id, inspection-id: inspection-id }))
  )
)

;; Get user role
(define-read-only (get-user-role (user principal))
  (ok (map-get? user-roles { user: user }))
)

;; Get risk classification
(define-read-only (get-risk-class (vessel-id (string-ascii 20)))
  (begin
    (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
    (ok (match (map-get? vessels { vessel-id: vessel-id })
      vessel 
      (let ((risk (get risk-score vessel)))
        (if (>= risk high-risk-threshold)
          "HIGH-RISK"
          (if (>= risk medium-risk-threshold)
            "MEDIUM-RISK"
            "LOW-RISK"
          )
        )
      )
      "UNKNOWN"
    ))
  )
)

;; Check full compliance
(define-read-only (is-fully-compliant (vessel-id (string-ascii 20)))
  (begin
    (asserts! (is-valid-vessel-id vessel-id) ERR-INVALID-PARAMETER)
    (ok (match (map-get? vessels { vessel-id: vessel-id })
      vessel 
      (and 
        (get is-compliant vessel)
        (> (get policy-expires-at vessel) block-height)
      )
      false
    ))
  )
)

;; Initialize contract owner with admin role
(map-set user-roles
  { user: contract-owner }
  {
    role: role-administrator,
    active: true,
    granted-by: contract-owner,
    granted-at: block-height
  }
)