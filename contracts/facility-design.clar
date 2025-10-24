(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-phase (err u102))

(define-map facility-projects
    uint
    {
        facility-name: (string-ascii 100),
        facility-type: (string-ascii 50),
        total-square-feet: uint,
        estimated-budget: uint,
        client: principal,
        status: (string-ascii 20),
        created-at: uint
    }
)

(define-map needs-assessments
    { project-id: uint }
    {
        patient-capacity: uint,
        specialty-services: (string-ascii 200),
        regulatory-requirements: (string-ascii 200),
        completion-date: uint,
        assessed-by: principal
    }
)

(define-map space-programs
    { project-id: uint, space-id: uint }
    {
        space-type: (string-ascii 50),
        square-footage: uint,
        department: (string-ascii 50),
        special-requirements: (string-ascii 200),
        priority: (string-ascii 20)
    }
)

(define-map equipment-plans
    { project-id: uint, equipment-id: uint }
    {
        equipment-name: (string-ascii 100),
        category: (string-ascii 50),
        quantity: uint,
        estimated-cost: uint,
        installation-requirements: (string-ascii 200)
    }
)

(define-map construction-coordination
    { project-id: uint, phase-id: uint }
    {
        phase-name: (string-ascii 50),
        start-date: uint,
        end-date: uint,
        contractor: (string-ascii 100),
        status: (string-ascii 20),
        budget-allocation: uint
    }
)

(define-data-var next-project-id uint u1)
(define-data-var next-space-id uint u1)
(define-data-var next-equipment-id uint u1)
(define-data-var next-phase-id uint u1)

(define-public (create-facility-project 
    (facility-name (string-ascii 100)) 
    (facility-type (string-ascii 50)) 
    (total-square-feet uint) 
    (estimated-budget uint))
    (let ((project-id (var-get next-project-id)))
        (map-set facility-projects project-id {
            facility-name: facility-name,
            facility-type: facility-type,
            total-square-feet: total-square-feet,
            estimated-budget: estimated-budget,
            client: tx-sender,
            status: "planning",
            created-at: stacks-block-height
        })
        (var-set next-project-id (+ project-id u1))
        (ok project-id)
    )
)

(define-public (complete-needs-assessment 
    (project-id uint) 
    (patient-capacity uint) 
    (specialty-services (string-ascii 200)) 
    (regulatory-requirements (string-ascii 200)))
    (begin
        (asserts! (is-some (map-get? facility-projects project-id)) err-not-found)
        (map-set needs-assessments { project-id: project-id } {
            patient-capacity: patient-capacity,
            specialty-services: specialty-services,
            regulatory-requirements: regulatory-requirements,
            completion-date: stacks-block-height,
            assessed-by: tx-sender
        })
        (ok true)
    )
)

(define-public (add-space-program 
    (project-id uint) 
    (space-type (string-ascii 50)) 
    (square-footage uint) 
    (department (string-ascii 50)) 
    (special-requirements (string-ascii 200)) 
    (priority (string-ascii 20)))
    (let ((space-id (var-get next-space-id)))
        (asserts! (is-some (map-get? facility-projects project-id)) err-not-found)
        (map-set space-programs { project-id: project-id, space-id: space-id } {
            space-type: space-type,
            square-footage: square-footage,
            department: department,
            special-requirements: special-requirements,
            priority: priority
        })
        (var-set next-space-id (+ space-id u1))
        (ok space-id)
    )
)

(define-public (add-equipment-plan 
    (project-id uint) 
    (equipment-name (string-ascii 100)) 
    (category (string-ascii 50)) 
    (quantity uint) 
    (estimated-cost uint) 
    (installation-requirements (string-ascii 200)))
    (let ((equipment-id (var-get next-equipment-id)))
        (asserts! (is-some (map-get? facility-projects project-id)) err-not-found)
        (map-set equipment-plans { project-id: project-id, equipment-id: equipment-id } {
            equipment-name: equipment-name,
            category: category,
            quantity: quantity,
            estimated-cost: estimated-cost,
            installation-requirements: installation-requirements
        })
        (var-set next-equipment-id (+ equipment-id u1))
        (ok equipment-id)
    )
)

(define-public (coordinate-construction-phase 
    (project-id uint) 
    (phase-name (string-ascii 50)) 
    (start-date uint) 
    (end-date uint) 
    (contractor (string-ascii 100)) 
    (budget-allocation uint))
    (let ((phase-id (var-get next-phase-id)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (map-get? facility-projects project-id)) err-not-found)
        (map-set construction-coordination { project-id: project-id, phase-id: phase-id } {
            phase-name: phase-name,
            start-date: start-date,
            end-date: end-date,
            contractor: contractor,
            status: "scheduled",
            budget-allocation: budget-allocation
        })
        (var-set next-phase-id (+ phase-id u1))
        (ok phase-id)
    )
)

(define-read-only (get-facility-project (project-id uint))
    (map-get? facility-projects project-id)
)

(define-read-only (get-needs-assessment (project-id uint))
    (map-get? needs-assessments { project-id: project-id })
)

(define-read-only (get-space-program (project-id uint) (space-id uint))
    (map-get? space-programs { project-id: project-id, space-id: space-id })
)

(define-read-only (get-equipment-plan (project-id uint) (equipment-id uint))
    (map-get? equipment-plans { project-id: project-id, equipment-id: equipment-id })
)

(define-read-only (get-construction-phase (project-id uint) (phase-id uint))
    (map-get? construction-coordination { project-id: project-id, phase-id: phase-id })
)

