;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-instructor (err u101))
(define-constant err-already-enrolled (err u102))
(define-constant err-not-enrolled (err u103))
(define-constant err-course-not-found (err u104))
(define-constant err-invalid-progress (err u105))
(define-constant err-course-inactive (err u106))
(define-constant err-insufficient-payment (err u107))

;; Data Variables
(define-data-var next-course-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; Maps
(define-map instructors principal bool)
(define-map courses 
  uint 
  {
    title: (string-ascii 64),
    instructor: principal,
    price: uint,
    max-students: uint,
    enrolled-count: uint,
    total-lessons: uint,
    active: bool,
    created-at: uint
  })

(define-map enrollments
  {course-id: uint, student: principal}
  {
    enrolled-at: uint,
    progress: uint, ;; lessons completed
    completed: bool,
    final-score: uint,
    payment-amount: uint
  })

(define-map student-courses principal (list 50 uint))
(define-map course-students uint (list 1000 principal))
(define-map lesson-completions 
  {course-id: uint, student: principal, lesson-id: uint}
  {completed-at: uint, score: uint})

;; Public Functions

;; Initialize contract
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set instructors contract-owner true)
    (ok true)))

;; Add instructor (owner only)
(define-public (add-instructor (instructor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set instructors instructor true)
    (print {action: "instructor-added", instructor: instructor})
    (ok true)))

;; Create course (instructors only)
(define-public (create-course 
  (title (string-ascii 64)) 
  (price uint) 
  (max-students uint) 
  (total-lessons uint))
  (let ((course-id (var-get next-course-id)))
    (asserts! (is-instructor tx-sender) err-not-instructor)
    (asserts! (> total-lessons u0) err-invalid-progress)
    
    (map-set courses course-id {
      title: title,
      instructor: tx-sender,
      price: price,
      max-students: max-students,
      enrolled-count: u0,
      total-lessons: total-lessons,
      active: true,
      created-at: block-height
    })
    (var-set next-course-id (+ course-id u1))
    (print {action: "course-created", course-id: course-id, title: title, instructor: tx-sender})
    (ok course-id)))

;; Enroll in course (with payment)
(define-public (enroll-course (course-id uint))
  (let ((course (unwrap! (map-get? courses course-id) err-course-not-found))
        (enrollment-key {course-id: course-id, student: tx-sender}))
    (asserts! (get active course) err-course-inactive)
    (asserts! (< (get enrolled-count course) (get max-students course)) err-course-inactive)
    (asserts! (is-none (map-get? enrollments enrollment-key)) err-already-enrolled)
    
    ;; Record enrollment
    (map-set enrollments enrollment-key {
      enrolled-at: block-height,
      progress: u0,
      completed: false,
      final-score: u0,
      payment-amount: (get price course)
    })
    
    ;; Update course enrollment count
    (map-set courses course-id (merge course {enrolled-count: (+ (get enrolled-count course) u1)}))
    
    ;; Update student and course tracking
    (map-set student-courses tx-sender 
      (unwrap-panic (as-max-len? (append (get-student-courses tx-sender) course-id) u50)))
    (map-set course-students course-id
      (unwrap-panic (as-max-len? (append (get-course-students course-id) tx-sender) u1000)))
    
    (print {action: "enrolled", course-id: course-id, student: tx-sender, price: (get price course)})
    (ok true)))

;; Complete lesson
(define-public (complete-lesson (course-id uint) (lesson-id uint) (score uint))
  (let ((enrollment-key {course-id: course-id, student: tx-sender})
        (lesson-key {course-id: course-id, student: tx-sender, lesson-id: lesson-id})
        (enrollment (unwrap! (map-get? enrollments enrollment-key) err-not-enrolled))
        (course (unwrap! (map-get? courses course-id) err-course-not-found)))
    
    (asserts! (<= lesson-id (get total-lessons course)) err-invalid-progress)
    (asserts! (<= score u100) err-invalid-progress)
    
    ;; Record lesson completion
    (map-set lesson-completions lesson-key {
      completed-at: block-height,
      score: score
    })
    
    ;; Update progress if this is a new lesson completion
    (if (is-none (map-get? lesson-completions lesson-key))
      (map-set enrollments enrollment-key 
        (merge enrollment {progress: (+ (get progress enrollment) u1)}))
      true)
    
    (print {action: "lesson-completed", course-id: course-id, student: tx-sender, lesson-id: lesson-id, score: score})
    (ok true)))

;; Complete course
(define-public (complete-course (course-id uint) (final-score uint))
  (let ((enrollment-key {course-id: course-id, student: tx-sender})
        (enrollment (unwrap! (map-get? enrollments enrollment-key) err-not-enrolled))
        (course (unwrap! (map-get? courses course-id) err-course-not-found)))
    
    (asserts! (>= (get progress enrollment) (get total-lessons course)) err-invalid-progress)
    (asserts! (<= final-score u100) err-invalid-progress)
    
    (map-set enrollments enrollment-key 
      (merge enrollment {completed: true, final-score: final-score}))
    
    (print {action: "course-completed", course-id: course-id, student: tx-sender, final-score: final-score})
    (ok true)))

;; Deactivate course (instructor only)
(define-public (deactivate-course (course-id uint))
  (let ((course (unwrap! (map-get? courses course-id) err-course-not-found)))
    (asserts! (is-eq tx-sender (get instructor course)) err-not-instructor)
    (map-set courses course-id (merge course {active: false}))
    (print {action: "course-deactivated", course-id: course-id})
    (ok true)))

;; Read-only Functions

;; Check if principal is instructor
(define-read-only (is-instructor (user principal))
  (default-to false (map-get? instructors user)))

;; Get course details
(define-read-only (get-course (course-id uint))
  (map-get? courses course-id))

;; Get enrollment details
(define-read-only (get-enrollment (course-id uint) (student principal))
  (map-get? enrollments {course-id: course-id, student: student}))

;; Get student's courses
(define-read-only (get-student-courses (student principal))
  (default-to (list) (map-get? student-courses student)))

;; Get course students
(define-read-only (get-course-students (course-id uint))
  (default-to (list) (map-get? course-students course-id)))

;; Get lesson completion
(define-read-only (get-lesson-completion (course-id uint) (student principal) (lesson-id uint))
  (map-get? lesson-completions {course-id: course-id, student: student, lesson-id: lesson-id}))

;; Calculate course progress percentage
(define-read-only (get-progress-percentage (course-id uint) (student principal))
  (let ((enrollment (map-get? enrollments {course-id: course-id, student: student}))
        (course (map-get? courses course-id)))
    (match enrollment
      enroll-data (match course
        course-data (if (> (get total-lessons course-data) u0)
          (/ (* (get progress enroll-data) u100) (get total-lessons course-data))
          u0)
        u0)
      u0)))

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-courses: (- (var-get next-course-id) u1),
    platform-fee: (var-get platform-fee-percentage)
  })