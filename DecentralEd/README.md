# 🎓 DecentralEd - Learning Management System

A decentralized Learning Management System (LMS) built on Stacks blockchain for transparent, verifiable education with direct instructor-student interactions.

## 📋 Overview

DecentralEd enables instructors to create courses, students to enroll and track progress, and provides tamper-proof records of educational achievements. All learning data is stored on-chain, ensuring transparency and portability of educational credentials.

## ✨ Features

- **Course Creation**: Instructors can create courses with custom pricing and capacity
- **Secure Enrollment**: Pay-to-enroll system with enrollment limits
- **Progress Tracking**: Lesson-by-lesson completion with scoring
- **Achievement Records**: Immutable completion certificates
- **Role Management**: Owner-controlled instructor authorization
- **Analytics**: Real-time progress calculations and platform statistics

## 🚀 Quick Start

### Deploy Contract
```bash
clarinet check
clarinet test
clarinet deploy
```

### Core Workflow

1. **Setup**: Owner initializes contract and adds instructors
2. **Course Creation**: Instructors create courses with lessons and pricing
3. **Student Enrollment**: Students pay to enroll in courses
4. **Learning**: Students complete lessons and track progress
5. **Completion**: Students finish courses and receive verified records

## 🔧 Key Functions

### For Platform Owner
- `initialize()` - Initialize the LMS platform
- `add-instructor(principal)` - Authorize new instructors

### For Instructors
- `create-course(title, price, max-students, total-lessons)` - Create new course
- `deactivate-course(course-id)` - Disable course enrollment

### For Students
- `enroll-course(course-id)` - Pay and join a course
- `complete-lesson(course-id, lesson-id, score)` - Mark lesson as completed
- `complete-course(course-id, final-score)` - Finish entire course

### Read-Only Functions
- `get-course(course-id)` - Get course details
- `get-enrollment(course-id, student)` - View enrollment status
- `get-progress-percentage(course-id, student)` - Calculate completion percentage
- `get-student-courses(student)` - List student's enrolled courses

## 📊 Data Models

### Course Structure
```clarity
{
  title: string-ascii,
  instructor: principal,
  price: uint,
  max-students: uint,
  enrolled-count: uint,
  total-lessons: uint,
  active: bool,
  created-at: uint
}
```

### Enrollment Record
```clarity
{
  enrolled-at: uint,
  progress: uint,           // lessons completed
  completed: bool,          // course finished
  final-score: uint,        // final grade (0-100)
  payment-amount: uint      // amount paid
}
```

### Lesson Completion
```clarity
{
  completed-at: uint,
  score: uint              // lesson score (0-100)
}
```

## 💡 Use Cases

- **Online Universities**: Degree programs with verifiable transcripts
- **Professional Training**: Corporate skill development courses
- **Coding Bootcamps**: Technical certification programs
- **Creative Education**: Art, music, and design courses
- **Language Learning**: Structured language acquisition programs

## 🔒 Security Features

- **Access Control**: Role-based permissions for owners and instructors
- **Payment Verification**: Enrollment requires proper payment
- **Progress Validation**: Lessons must be completed sequentially
- **Data Integrity**: Immutable achievement records
- **Capacity Limits**: Prevents course over-enrollment

## 🧪 Example Usage

```clarity
;; 1. Initialize platform
(contract-call? .learning-management-system initialize)

;; 2. Add instructor
(contract-call? .learning-management-system add-instructor 'SP1INSTRUCTOR...)

;; 3. Create course
(contract-call? .learning-management-system create-course 
  "Blockchain Fundamentals" u1000000 u50 u10)

;; 4. Student enrolls
(contract-call? .learning-management-system enroll-course u1)

;; 5. Complete lesson
(contract-call? .learning-management-system complete-lesson u1 u1 u85)

;; 6. Check progress
(contract-call? .learning-management-system get-progress-percentage u1 'SP1STUDENT...)

;; 7. Complete course
(contract-call? .learning-management-system complete-course u1 u92)
```

## 🎯 Benefits

- **For Students**: Portable, verifiable learning records
- **For Instructors**: Direct payments, course control
- **For Institutions**: Transparent, fraud-proof credentialing
- **For Employers**: Easy verification of candidate skills

## 🧪 Testing

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Run specific test suite
clarinet test tests/lms-tests.ts
```

## 🛠️ Development

### Prerequisites
- Clarinet CLI
- Stacks blockchain knowledge
- Basic Clarity language understanding

### Project Structure
```
lms-platform/
├── contracts/
│   └── learning-management-system.clar
├── tests/
│   └── lms-tests.ts
├── Clarinet.toml
└── README.md
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/new-feature`)
3. Add comprehensive tests
4. Ensure `clarinet check` passes
5. Submit pull request

## 🌟 Future Enhancements

- Multi-token payment support
- Advanced analytics dashboard
- Peer-to-peer learning features
- Automated grading systems
- Integration with external credential systems