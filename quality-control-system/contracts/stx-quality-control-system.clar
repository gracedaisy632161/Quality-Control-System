;; Quality Control System - Product Inspection and Defect Tracking
;; A comprehensive system for managing product quality, inspections, and defect resolution

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-already-exists (err u302))
(define-constant err-unauthorized (err u303))
(define-constant err-invalid-input (err u304))
(define-constant err-not-active (err u305))
(define-constant err-already-completed (err u306))
(define-constant err-invalid-status (err u307))
(define-constant err-insufficient-permissions (err u308))
(define-constant err-inspection-failed (err u309))
(define-constant err-batch-sealed (err u310))
(define-constant err-invalid-score (err u311))
(define-constant err-cannot-approve (err u312))

;; Quality standards
(define-constant min-pass-score u70) ;; Minimum score to pass inspection (70%)
(define-constant critical-defect-threshold u5) ;; Max critical defects allowed
(define-constant major-defect-threshold u10) ;; Max major defects allowed

;; Data Variables
(define-data-var inspection-fee uint u100000) ;; Fee per inspection
(define-data-var min-inspector-rating uint u80) ;; Minimum rating for active inspectors

;; Data Maps

;; Store manufacturer/producer information
(define-map manufacturers
    { manufacturer: principal }
    {
        company-name: (string-utf8 100),
        industry: (string-utf8 50),
        certification-level: (string-utf8 20), ;; "bronze", "silver", "gold", "platinum"
        total-batches: uint,
        passed-batches: uint,
        failed-batches: uint,
        average-quality-score: uint, ;; 0-100
        verified: bool,
        active: bool,
        registration-block: uint
    }
)

;; Store quality inspector information
(define-map inspectors
    { inspector: principal }
    {
        name: (string-utf8 100),
        specialization: (string-utf8 50),
        certification-id: (string-ascii 50),
        total-inspections: uint,
        completed-inspections: uint,
        accuracy-rating: uint, ;; 0-100
        verified: bool,
        active: bool,
        registration-block: uint
    }
)

;; Store product batch information
(define-map product-batches
    { batch-id: uint }
    {
        manufacturer: principal,
        product-name: (string-utf8 100),
        product-category: (string-utf8 50),
        batch-number: (string-ascii 50),
        production-date: uint,
        quantity: uint,
        location: (string-utf8 100),
        status: (string-ascii 20), ;; "pending", "in-inspection", "passed", "failed", "quarantined"
        sealed: bool,
        metadata-hash: (string-ascii 64) ;; IPFS hash for detailed specs
    }
)

;; Store inspection records
(define-map inspections
    { inspection-id: uint }
    {
        batch-id: uint,
        inspector: principal,
        inspection-type: (string-ascii 30), ;; "incoming", "in-process", "final", "random"
        start-time: uint,
        completion-time: (optional uint),
        status: (string-ascii 20), ;; "scheduled", "in-progress", "completed", "cancelled"
        overall-score: (optional uint), ;; 0-100
        passed: (optional bool),
        inspection-notes: (optional (string-utf8 500)),
        evidence-hash: (optional (string-ascii 64))
    }
)

;; Store defect records
(define-map defects
    { defect-id: uint }
    {
        inspection-id: uint,
        batch-id: uint,
        defect-type: (string-utf8 50),
        severity: (string-ascii 20), ;; "critical", "major", "minor", "cosmetic"
        quantity-affected: uint,
        description: (string-utf8 300),
        location-in-batch: (string-utf8 100),
        detected-by: principal,
        detection-time: uint,
        status: (string-ascii 20), ;; "open", "investigating", "resolved", "closed"
        resolution: (optional (string-utf8 300)),
        resolved-by: (optional principal),
        resolved-time: (optional uint)
    }
)

;; Store quality metrics per inspection
(define-map inspection-metrics
    { inspection-id: uint }
    {
        samples-tested: uint,
        samples-passed: uint,
        samples-failed: uint,
        critical-defects: uint,
        major-defects: uint,
        minor-defects: uint,
        cosmetic-defects: uint,
        conformance-rate: uint, ;; percentage
        test-results: (list 10 (string-utf8 100))
    }
)

;; Store corrective actions
(define-map corrective-actions
    { action-id: uint }
    {
        defect-id: uint,
        batch-id: uint,
        action-type: (string-ascii 30), ;; "rework", "scrap", "sort", "use-as-is"
        description: (string-utf8 300),
        assigned-to: principal,
        created-by: principal,
        created-time: uint,
        target-completion: uint,
        status: (string-ascii 20), ;; "pending", "in-progress", "completed", "cancelled"
        completion-time: (optional uint),
        verification-required: bool,
        verified: bool,
        cost-impact: uint
    }
)

;; Store quality certificates
(define-map quality-certificates
    { certificate-id: uint }
    {
        batch-id: uint,
        inspection-id: uint,
        issued-to: principal,
        issued-by: principal,
        issue-date: uint,
        expiry-date: uint,
        certificate-type: (string-ascii 30), ;; "ISO", "FDA", "CE", "GMP"
        certificate-number: (string-ascii 50),
        valid: bool,
        revoked: bool,
        document-hash: (string-ascii 64)
    }
)

;; Track quality alerts
(define-map quality-alerts
    { alert-id: uint }
    {
        batch-id: uint,
        alert-type: (string-ascii 30), ;; "recall", "hold", "warning", "advisory"
        severity: (string-ascii 20), ;; "critical", "high", "medium", "low"
        description: (string-utf8 300),
        affected-quantity: uint,
        created-by: principal,
        created-time: uint,
        resolved: bool,
        resolution-time: (optional uint),
        resolution-notes: (optional (string-utf8 300))
    }
)

;; Store audit trails
(define-map audit-logs
    { log-id: uint }
    {
        entity-type: (string-ascii 20), ;; "batch", "inspection", "defect"
        entity-id: uint,
        action: (string-ascii 30),
        performed-by: principal,
        timestamp: uint,
        details: (string-utf8 200),
        previous-state: (optional (string-utf8 100)),
        new-state: (optional (string-utf8 100))
    }
)

;; Counter variables
(define-data-var next-batch-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var next-defect-id uint u1)
(define-data-var next-action-id uint u1)
(define-data-var next-certificate-id uint u1)
(define-data-var next-alert-id uint u1)
(define-data-var next-log-id uint u1)

;; Private Helper Functions (must be defined before public functions that use them)

;; Helper function to create audit log
(define-private (create-audit-log
    (entity-type (string-ascii 20))
    (entity-id uint)
    (action (string-ascii 30))
    (details (string-utf8 200))
)
    (let (
        (log-id (var-get next-log-id))
    )
        (map-set audit-logs
            { log-id: log-id }
            {
                entity-type: entity-type,
                entity-id: entity-id,
                action: action,
                performed-by: tx-sender,
                timestamp: stacks-block-height,
                details: details,
                previous-state: none,
                new-state: none
            }
        )
        (var-set next-log-id (+ log-id u1))
        (ok true)
    )
)

;; Read-only functions

(define-read-only (get-manufacturer (manufacturer principal))
    (map-get? manufacturers { manufacturer: manufacturer })
)

(define-read-only (get-inspector (inspector principal))
    (map-get? inspectors { inspector: inspector })
)

(define-read-only (get-product-batch (batch-id uint))
    (map-get? product-batches { batch-id: batch-id })
)

(define-read-only (get-inspection (inspection-id uint))
    (map-get? inspections { inspection-id: inspection-id })
)

(define-read-only (get-defect (defect-id uint))
    (map-get? defects { defect-id: defect-id })
)

(define-read-only (get-inspection-metrics (inspection-id uint))
    (map-get? inspection-metrics { inspection-id: inspection-id })
)

(define-read-only (get-corrective-action (action-id uint))
    (map-get? corrective-actions { action-id: action-id })
)

(define-read-only (get-quality-certificate (certificate-id uint))
    (map-get? quality-certificates { certificate-id: certificate-id })
)

(define-read-only (get-quality-alert (alert-id uint))
    (map-get? quality-alerts { alert-id: alert-id })
)

(define-read-only (get-audit-log (log-id uint))
    (map-get? audit-logs { log-id: log-id })
)

(define-read-only (get-inspection-fee)
    (ok (var-get inspection-fee))
)

(define-read-only (calculate-pass-rate (passed uint) (total uint))
    (if (is-eq total u0)
        (ok u0)
        (ok (/ (* passed u100) total))
    )
)

(define-read-only (check-batch-status (batch-id uint))
    (match (get-product-batch batch-id)
        batch-data (ok (get status batch-data))
        err-not-found
    )
)

(define-read-only (get-manufacturer-quality-stats (manufacturer principal))
    (match (get-manufacturer manufacturer)
        mfr-data (ok {
            total-batches: (get total-batches mfr-data),
            passed-batches: (get passed-batches mfr-data),
            failed-batches: (get failed-batches mfr-data),
            pass-rate: (if (> (get total-batches mfr-data) u0)
                (/ (* (get passed-batches mfr-data) u100) (get total-batches mfr-data))
                u0
            ),
            average-quality-score: (get average-quality-score mfr-data)
        })
        err-not-found
    )
)

;; Public functions

;; Register as a manufacturer
(define-public (register-manufacturer 
    (company-name (string-utf8 100)) 
    (industry (string-utf8 50))
)
    (let (
        (existing-mfr (map-get? manufacturers { manufacturer: tx-sender }))
    )
        (asserts! (is-none existing-mfr) err-already-exists)
        
        (map-set manufacturers
            { manufacturer: tx-sender }
            {
                company-name: company-name,
                industry: industry,
                certification-level: u"bronze",
                total-batches: u0,
                passed-batches: u0,
                failed-batches: u0,
                average-quality-score: u0,
                verified: false,
                active: true,
                registration-block: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Register as an inspector
(define-public (register-inspector
    (name (string-utf8 100))
    (specialization (string-utf8 50))
    (certification-id (string-ascii 50))
)
    (let (
        (existing-inspector (map-get? inspectors { inspector: tx-sender }))
    )
        (asserts! (is-none existing-inspector) err-already-exists)
        
        (map-set inspectors
            { inspector: tx-sender }
            {
                name: name,
                specialization: specialization,
                certification-id: certification-id,
                total-inspections: u0,
                completed-inspections: u0,
                accuracy-rating: u100, ;; Start with perfect rating
                verified: false,
                active: true,
                registration-block: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Create a product batch
(define-public (create-product-batch
    (product-name (string-utf8 100))
    (product-category (string-utf8 50))
    (batch-number (string-ascii 50))
    (quantity uint)
    (location (string-utf8 100))
    (metadata-hash (string-ascii 64))
)
    (let (
        (batch-id (var-get next-batch-id))
        (mfr-data (unwrap! (get-manufacturer tx-sender) err-not-found))
    )
        (asserts! (get active mfr-data) err-not-active)
        (asserts! (> quantity u0) err-invalid-input)
        
        (map-set product-batches
            { batch-id: batch-id }
            {
                manufacturer: tx-sender,
                product-name: product-name,
                product-category: product-category,
                batch-number: batch-number,
                production-date: stacks-block-height,
                quantity: quantity,
                location: location,
                status: "pending",
                sealed: false,
                metadata-hash: metadata-hash
            }
        )
        
        ;; Update manufacturer stats
        (map-set manufacturers
            { manufacturer: tx-sender }
            (merge mfr-data {
                total-batches: (+ (get total-batches mfr-data) u1)
            })
        )
        
        ;; Create audit log
        (unwrap-panic (create-audit-log "batch" batch-id "created" u"Batch created"))
        
        (var-set next-batch-id (+ batch-id u1))
        (ok batch-id)
    )
)

;; Schedule an inspection
(define-public (schedule-inspection
    (batch-id uint)
    (inspector principal)
    (inspection-type (string-ascii 30))
)
    (let (
        (inspection-id (var-get next-inspection-id))
        (batch-data (unwrap! (get-product-batch batch-id) err-not-found))
        (inspector-data (unwrap! (get-inspector inspector) err-not-found))
        (mfr-data (unwrap! (get-manufacturer tx-sender) err-not-found))
    )
        (asserts! (is-eq tx-sender (get manufacturer batch-data)) err-unauthorized)
        (asserts! (get active inspector-data) err-not-active)
        (asserts! (get verified inspector-data) err-insufficient-permissions)
        (asserts! (not (get sealed batch-data)) err-batch-sealed)
        
        (map-set inspections
            { inspection-id: inspection-id }
            {
                batch-id: batch-id,
                inspector: inspector,
                inspection-type: inspection-type,
                start-time: stacks-block-height,
                completion-time: none,
                status: "scheduled",
                overall-score: none,
                passed: none,
                inspection-notes: none,
                evidence-hash: none
            }
        )
        
        ;; Update batch status
        (map-set product-batches
            { batch-id: batch-id }
            (merge batch-data { status: "in-inspection" })
        )
        
        ;; Update inspector stats
        (map-set inspectors
            { inspector: inspector }
            (merge inspector-data {
                total-inspections: (+ (get total-inspections inspector-data) u1)
            })
        )
        
        ;; Create audit log
        (unwrap-panic (create-audit-log "inspection" inspection-id "scheduled" u"Inspection scheduled"))
        
        (var-set next-inspection-id (+ inspection-id u1))
        (ok inspection-id)
    )
)

;; Start inspection (inspector only)
(define-public (start-inspection (inspection-id uint))
    (let (
        (inspection-data (unwrap! (get-inspection inspection-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get inspector inspection-data)) err-unauthorized)
        (asserts! (is-eq (get status inspection-data) "scheduled") err-invalid-status)
        
        (map-set inspections
            { inspection-id: inspection-id }
            (merge inspection-data { status: "in-progress" })
        )
        
        ;; Create audit log
        (unwrap-panic (create-audit-log "inspection" inspection-id "started" u"Inspection started"))
        
        (ok true)
    )
)

;; Complete inspection and record results
(define-public (complete-inspection
    (inspection-id uint)
    (overall-score uint)
    (samples-tested uint)
    (samples-passed uint)
    (critical-defects uint)
    (major-defects uint)
    (minor-defects uint)
    (inspection-notes (string-utf8 500))
    (evidence-hash (string-ascii 64))
)
    (let (
        (inspection-data (unwrap! (get-inspection inspection-id) err-not-found))
        (batch-id (get batch-id inspection-data))
        (batch-data (unwrap! (get-product-batch batch-id) err-not-found))
        (inspector-data (unwrap! (get-inspector tx-sender) err-not-found))
        (mfr-data (unwrap! (get-manufacturer (get manufacturer batch-data)) err-not-found))
        (passed (and 
            (>= overall-score min-pass-score)
            (<= critical-defects critical-defect-threshold)
            (<= major-defects major-defect-threshold)
        ))
        (samples-failed (- samples-tested samples-passed))
        (conformance-rate (if (> samples-tested u0)
            (/ (* samples-passed u100) samples-tested)
            u0
        ))
    )
        (asserts! (is-eq tx-sender (get inspector inspection-data)) err-unauthorized)
        (asserts! (is-eq (get status inspection-data) "in-progress") err-invalid-status)
        (asserts! (<= overall-score u100) err-invalid-score)
        
        ;; Update inspection
        (map-set inspections
            { inspection-id: inspection-id }
            (merge inspection-data {
                completion-time: (some stacks-block-height),
                status: "completed",
                overall-score: (some overall-score),
                passed: (some passed),
                inspection-notes: (some inspection-notes),
                evidence-hash: (some evidence-hash)
            })
        )
        
        ;; Record metrics
        (map-set inspection-metrics
            { inspection-id: inspection-id }
            {
                samples-tested: samples-tested,
                samples-passed: samples-passed,
                samples-failed: samples-failed,
                critical-defects: critical-defects,
                major-defects: major-defects,
                minor-defects: minor-defects,
                cosmetic-defects: u0,
                conformance-rate: conformance-rate,
                test-results: (list)
            }
        )
        
        ;; Update batch status
        (map-set product-batches
            { batch-id: batch-id }
            (merge batch-data { 
                status: (if passed "passed" "failed")
            })
        )
        
        ;; Update manufacturer stats
        (map-set manufacturers
            { manufacturer: (get manufacturer batch-data) }
            (merge mfr-data {
                passed-batches: (if passed (+ (get passed-batches mfr-data) u1) (get passed-batches mfr-data)),
                failed-batches: (if passed (get failed-batches mfr-data) (+ (get failed-batches mfr-data) u1)),
                average-quality-score: (/ (+ (* (get average-quality-score mfr-data) (get total-batches mfr-data)) overall-score)
                    (+ (get total-batches mfr-data) u1))
            })
        )
        
        ;; Update inspector stats
        (map-set inspectors
            { inspector: tx-sender }
            (merge inspector-data {
                completed-inspections: (+ (get completed-inspections inspector-data) u1)
            })
        )
        
        ;; Create audit log
        (unwrap-panic (create-audit-log "inspection" inspection-id "completed" 
            (if passed u"Inspection passed" u"Inspection failed")))
        
        (ok passed)
    )
)

;; Record a defect
(define-public (record-defect
    (inspection-id uint)
    (batch-id uint)
    (defect-type (string-utf8 50))
    (severity (string-ascii 20))
    (quantity-affected uint)
    (description (string-utf8 300))
    (location-in-batch (string-utf8 100))
)
    (let (
        (defect-id (var-get next-defect-id))
        (inspection-data (unwrap! (get-inspection inspection-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get inspector inspection-data)) err-unauthorized)
        (asserts! (is-eq (get batch-id inspection-data) batch-id) err-invalid-input)
        
        (map-set defects
            { defect-id: defect-id }
            {
                inspection-id: inspection-id,
                batch-id: batch-id,
                defect-type: defect-type,
                severity: severity,
                quantity-affected: quantity-affected,
                description: description,
                location-in-batch: location-in-batch,
                detected-by: tx-sender,
                detection-time: stacks-block-height,
                status: "open",
                resolution: none,
                resolved-by: none,
                resolved-time: none
            }
        )
        
        ;; Create audit log
        (unwrap-panic (create-audit-log "defect" defect-id "recorded" u"Defect recorded"))
        
        (var-set next-defect-id (+ defect-id u1))
        (ok defect-id)
    )
)

;; Create corrective action
(define-public (create-corrective-action
    (defect-id uint)
    (action-type (string-ascii 30))
    (description (string-utf8 300))
    (assigned-to principal)
    (target-completion uint)
    (verification-required bool)
    (cost-impact uint)
)
    (let (
        (action-id (var-get next-action-id))
        (defect-data (unwrap! (get-defect defect-id) err-not-found))
        (batch-data (unwrap! (get-product-batch (get batch-id defect-data)) err-not-found))
    )
        (asserts! (is-eq tx-sender (get manufacturer batch-data)) err-unauthorized)
        (asserts! (> target-completion stacks-block-height) err-invalid-input)
        
        (map-set corrective-actions
            { action-id: action-id }
            {
                defect-id: defect-id,
                batch-id: (get batch-id defect-data),
                action-type: action-type,
                description: description,
                assigned-to: assigned-to,
                created-by: tx-sender,
                created-time: stacks-block-height,
                target-completion: target-completion,
                status: "pending",
                completion-time: none,
                verification-required: verification-required,
                verified: false,
                cost-impact: cost-impact
            }
        )
        
        ;; Update defect status
        (map-set defects
            { defect-id: defect-id }
            (merge defect-data { status: "investigating" })
        )
        
        (var-set next-action-id (+ action-id u1))
        (ok action-id)
    )
)

;; Complete corrective action
(define-public (complete-corrective-action (action-id uint))
    (let (
        (action-data (unwrap! (get-corrective-action action-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get assigned-to action-data)) err-unauthorized)
        (asserts! (is-eq (get status action-data) "in-progress") err-invalid-status)
        
        (map-set corrective-actions
            { action-id: action-id }
            (merge action-data {
                status: "completed",
                completion-time: (some stacks-block-height)
            })
        )
        (ok true)
    )
)

;; Resolve defect
(define-public (resolve-defect
    (defect-id uint)
    (resolution (string-utf8 300))
)
    (let (
        (defect-data (unwrap! (get-defect defect-id) err-not-found))
        (batch-data (unwrap! (get-product-batch (get batch-id defect-data)) err-not-found))
    )
        (asserts! (is-eq tx-sender (get manufacturer batch-data)) err-unauthorized)
        
        (map-set defects
            { defect-id: defect-id }
            (merge defect-data {
                status: "resolved",
                resolution: (some resolution),
                resolved-by: (some tx-sender),
                resolved-time: (some stacks-block-height)
            })
        )
        
        ;; Create audit log
        (unwrap-panic (create-audit-log "defect" defect-id "resolved" u"Defect resolved"))
        
        (ok true)
    )
)

;; Issue quality certificate
(define-public (issue-quality-certificate
    (batch-id uint)
    (inspection-id uint)
    (certificate-type (string-ascii 30))
    (certificate-number (string-ascii 50))
    (validity-blocks uint)
    (document-hash (string-ascii 64))
)
    (let (
        (certificate-id (var-get next-certificate-id))
        (batch-data (unwrap! (get-product-batch batch-id) err-not-found))
        (inspection-data (unwrap! (get-inspection inspection-id) err-not-found))
        (inspector-data (unwrap! (get-inspector tx-sender) err-not-found))
    )
        (asserts! (get verified inspector-data) err-insufficient-permissions)
        (asserts! (is-eq (get status batch-data) "passed") err-cannot-approve)
        (asserts! (is-eq (unwrap-panic (get passed inspection-data)) true) err-cannot-approve)
        
        (map-set quality-certificates
            { certificate-id: certificate-id }
            {
                batch-id: batch-id,
                inspection-id: inspection-id,
                issued-to: (get manufacturer batch-data),
                issued-by: tx-sender,
                issue-date: stacks-block-height,
                expiry-date: (+ stacks-block-height validity-blocks),
                certificate-type: certificate-type,
                certificate-number: certificate-number,
                valid: true,
                revoked: false,
                document-hash: document-hash
            }
        )
        
        (var-set next-certificate-id (+ certificate-id u1))
        (ok certificate-id)
    )
)