import Foundation

/// Mock implementation of JobServiceProtocol using hardcoded data.
/// Simulates network latency for realistic async behavior.
final class MockJobService: JobServiceProtocol {
    
    // MARK: - Configuration
    
    private let simulatedDelay: UInt64 = 800_000_000 // 0.8s in nanoseconds
    private let shouldSimulateError: Bool = false
    
    // MARK: - JobServiceProtocol
    
    func fetchJobs(query: SearchQuery, sort: SortOption) async throws -> [Job] {
        try await Task.sleep(nanoseconds: simulatedDelay)
        
        if shouldSimulateError { throw AppError.networkUnavailable }
        
        var results = MockData.allJobs
        
        // --- Filtering ---
        if !query.text.isEmpty {
            let lower = query.text.lowercased()
            results = results.filter {
                $0.title.lowercased().contains(lower) ||
                $0.company.name.lowercased().contains(lower) ||
                $0.tags.contains(where: { $0.lowercased().contains(lower) })
            }
        }
        if let jobType = query.jobType {
            results = results.filter { $0.jobType == jobType }
        }
        if let level = query.experienceLevel {
            results = results.filter { $0.experienceLevel == level }
        }
        if query.isRemoteOnly {
            results = results.filter { $0.isRemote }
        }
        if let minSalary = query.salaryMin {
            results = results.filter { $0.salary.min >= minSalary }
        }
        
        // --- Sorting ---
        switch sort {
        case .relevance:
            break // Keep default order
        case .newest:
            results.sort { $0.postedDate > $1.postedDate }
        case .salaryHigh:
            results.sort { $0.salary.max > $1.salary.max }
        case .salaryLow:
            results.sort { $0.salary.min < $1.salary.min }
        }
        
        return results
    }
    
    func fetchJob(id: String) async throws -> Job {
        try await Task.sleep(nanoseconds: simulatedDelay / 2)
        guard let job = MockData.allJobs.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return job
    }
    
    func fetchFeaturedJobs() async throws -> [Job] {
        try await Task.sleep(nanoseconds: simulatedDelay / 2)
        return Array(MockData.allJobs.prefix(5))
    }
}

// MARK: - Mock Data

enum MockData {
    
    static let allJobs: [Job] = [
        Job(
            id: "j001",
            title: "Senior iOS Engineer",
            company: companies["stripe"]!,
            location: JobLocation(city: "San Francisco", state: "CA", country: "USA", displayName: "San Francisco, CA"),
            salary: SalaryRange(min: 180_000, max: 240_000, currency: "USD", period: .year),
            description: """
            We're looking for a passionate Senior iOS Engineer to join Stripe's mobile platform team. You'll be working on products used by millions of businesses worldwide, building infrastructure that powers global commerce.

            In this role, you will architect and implement large-scale iOS features, collaborate closely with product and design teams, and mentor junior engineers. You'll have significant ownership over technical direction and a direct impact on product decisions.

            You'll be joining a team that deeply values craftsmanship, thoughtful design, and scalable systems. We use Swift extensively, and we're continuously improving our development tooling and practices.
            """,
            requirements: [
                "5+ years of professional iOS development experience",
                "Deep expertise in Swift and UIKit/SwiftUI",
                "Experience with performance optimization and memory management",
                "Strong understanding of system design principles",
                "Experience with CI/CD pipelines and automated testing",
                "Excellent communication and collaboration skills"
            ],
            benefits: [
                "Competitive salary and meaningful equity",
                "Comprehensive health, dental, and vision",
                "Remote-friendly with SF office access",
                "$3,000 annual learning budget",
                "Home office stipend",
                "Unlimited PTO"
            ],
            jobType: .fullTime,
            experienceLevel: .senior,
            postedDate: Date().addingTimeInterval(-86400 * 2),
            isRemote: true,
            tags: ["Swift", "SwiftUI", "iOS", "Mobile", "Fintech"]
        ),
        Job(
            id: "j002",
            title: "iOS Software Engineer",
            company: companies["airbnb"]!,
            location: JobLocation(city: "Remote", state: nil, country: "USA", displayName: "Remote — USA"),
            salary: SalaryRange(min: 140_000, max: 185_000, currency: "USD", period: .year),
            description: """
            Airbnb is looking for a talented iOS Engineer to help shape the future of travel. Our iOS app connects millions of guests and hosts around the world, and you'll be building the features that make magical experiences possible.

            You'll work on our consumer-facing iOS app, collaborate across web and Android teams, and help define best practices for mobile development at Airbnb. We're a team that believes in autonomy, craftsmanship, and continuous learning.

            This is a fully remote role with occasional travel to our San Francisco headquarters for team gatherings.
            """,
            requirements: [
                "3+ years of iOS development experience",
                "Proficiency in Swift and Objective-C",
                "Experience with RESTful APIs and JSON",
                "Familiarity with MVVM or similar architecture patterns",
                "Strong debugging and profiling skills",
                "Bachelor's degree in CS or equivalent experience"
            ],
            benefits: [
                "Annual travel credits for Airbnb stays",
                "Fully remote with co-working stipend",
                "Comprehensive benefits package",
                "Quarterly team off-sites",
                "Parental leave",
                "401(k) matching"
            ],
            jobType: .fullTime,
            experienceLevel: .mid,
            postedDate: Date().addingTimeInterval(-86400 * 5),
            isRemote: true,
            tags: ["Swift", "Objective-C", "iOS", "REST API", "Travel Tech"]
        ),
        Job(
            id: "j003",
            title: "Staff Mobile Engineer",
            company: companies["figma"]!,
            location: JobLocation(city: "New York", state: "NY", country: "USA", displayName: "New York, NY"),
            salary: SalaryRange(min: 220_000, max: 280_000, currency: "USD", period: .year),
            description: """
            Figma is hiring a Staff Mobile Engineer to lead the development of our iOS application. As a Staff engineer, you'll set technical strategy, define architecture, and build high-impact features for our growing user base of designers and developers.

            You'll collaborate with cross-functional teams to deliver exceptional experiences, drive technical excellence across mobile, and help grow and mentor the iOS engineering team. This is a high-impact role with broad influence across the organization.

            We're building the future of collaborative design, and mobile is central to that vision.
            """,
            requirements: [
                "7+ years of mobile engineering, with 4+ in iOS",
                "Track record of leading large-scale mobile initiatives",
                "Experience with real-time data sync and collaboration features",
                "Deep knowledge of UIKit, SwiftUI, and Core Animation",
                "Strong systems thinking and architectural judgment",
                "Ability to influence without direct authority"
            ],
            benefits: [
                "Top-of-market compensation",
                "Significant equity package",
                "NYC office with hybrid flexibility",
                "$2,000 equipment budget",
                "Mental health support",
                "Generous parental leave"
            ],
            jobType: .fullTime,
            experienceLevel: .lead,
            postedDate: Date().addingTimeInterval(-86400 * 1),
            isRemote: false,
            tags: ["Swift", "SwiftUI", "iOS", "Staff Engineer", "Design Tools"]
        ),
        Job(
            id: "j004",
            title: "iOS Developer",
            company: companies["duolingo"]!,
            location: JobLocation(city: "Pittsburgh", state: "PA", country: "USA", displayName: "Pittsburgh, PA"),
            salary: SalaryRange(min: 110_000, max: 145_000, currency: "USD", period: .year),
            description: """
            Duolingo is the world's most popular language learning app, and we're looking for an iOS Developer to help us teach the world to communicate. You'll work on features that make learning a new language engaging, effective, and fun.

            Our team is obsessed with measurable outcomes and delightful UX. You'll run experiments, iterate rapidly, and ship features to hundreds of millions of learners. We value curiosity, data-driven thinking, and a love of craft.

            Duolingo's Pittsburgh headquarters offers a vibrant culture with flexible hybrid work options.
            """,
            requirements: [
                "2+ years of iOS development experience",
                "Strong Swift skills and understanding of UIKit",
                "Experience with A/B testing and analytics",
                "Attention to detail in animations and UI polish",
                "Ability to write clean, well-tested code",
                "Passion for education and user experience"
            ],
            benefits: [
                "Mission-driven work with global impact",
                "Competitive salary and equity",
                "Pittsburgh office with hybrid flexibility",
                "Unlimited learning resources",
                "Health & wellness benefits",
                "Dog-friendly office"
            ],
            jobType: .fullTime,
            experienceLevel: .mid,
            postedDate: Date().addingTimeInterval(-86400 * 7),
            isRemote: false,
            tags: ["Swift", "UIKit", "iOS", "EdTech", "A/B Testing"]
        ),
        Job(
            id: "j005",
            title: "Mobile Engineer (iOS)",
            company: companies["notion"]!,
            location: JobLocation(city: "Remote", state: nil, country: "Worldwide", displayName: "Remote — Worldwide"),
            salary: SalaryRange(min: 130_000, max: 170_000, currency: "USD", period: .year),
            description: """
            Notion is looking for a Mobile Engineer to help build the iOS app that millions of people rely on to organize their work and life. You'll work on a product that people are deeply passionate about, with a team that cares deeply about craft and quality.

            This role offers significant ownership — you'll help shape features from concept to launch. We're fully remote, working across time zones with a strong async-first culture. Our iOS app is growing rapidly, and there's a huge opportunity to shape its direction.
            """,
            requirements: [
                "3+ years of professional iOS development",
                "Strong Swift and SwiftUI expertise",
                "Experience building complex data-rich UIs",
                "Excellent async debugging skills",
                "Self-motivated, able to work autonomously",
                "Strong written communication for async collaboration"
            ],
            benefits: [
                "Fully remote with flexible hours",
                "Competitive global compensation",
                "Home office setup stipend",
                "Co-working space membership",
                "Notion Pro for life",
                "Annual team retreat"
            ],
            jobType: .fullTime,
            experienceLevel: .mid,
            postedDate: Date().addingTimeInterval(-86400 * 3),
            isRemote: true,
            tags: ["Swift", "SwiftUI", "iOS", "Productivity", "Remote"]
        ),
        Job(
            id: "j006",
            title: "iOS Engineer — Payments",
            company: companies["shopify"]!,
            location: JobLocation(city: "Ottawa", state: "ON", country: "Canada", displayName: "Ottawa, ON"),
            salary: SalaryRange(min: 145_000, max: 190_000, currency: "USD", period: .year),
            description: """
            Shopify's Payments team is building the financial infrastructure that powers millions of merchants. As an iOS Engineer on the Payments team, you'll build the secure, performant payment flows that merchants and buyers depend on.

            You'll work at the intersection of mobile engineering and fintech, tackling challenges like PCI compliance on mobile, offline-capable payment processing, and real-time financial reporting. This is a technically demanding role with enormous business impact.
            """,
            requirements: [
                "4+ years of iOS engineering experience",
                "Experience with payment systems or financial applications",
                "Knowledge of security best practices for mobile",
                "Strong testing discipline (unit, integration, UI tests)",
                "Experience with offline-first or sync-heavy applications",
                "Excellent problem-solving skills"
            ],
            benefits: [
                "Remote-first culture",
                "Competitive salary with equity",
                "Employee stock purchase plan",
                "Comprehensive health benefits",
                "Parental leave top-up",
                "Annual learning stipend"
            ],
            jobType: .fullTime,
            experienceLevel: .senior,
            postedDate: Date().addingTimeInterval(-86400 * 4),
            isRemote: true,
            tags: ["Swift", "iOS", "Payments", "Fintech", "Security"]
        ),
        Job(
            id: "j007",
            title: "Junior iOS Developer",
            company: companies["headspace"]!,
            location: JobLocation(city: "Los Angeles", state: "CA", country: "USA", displayName: "Los Angeles, CA"),
            salary: SalaryRange(min: 85_000, max: 110_000, currency: "USD", period: .year),
            description: """
            Headspace is on a mission to improve the health and happiness of the world. We're looking for a Junior iOS Developer who is passionate about building experiences that help people live better lives.

            You'll work alongside senior engineers, learning and contributing to our iOS codebase. We have a strong mentorship culture and invest heavily in the growth of early-career engineers. This is a great opportunity to learn modern iOS development in a high-impact environment.
            """,
            requirements: [
                "1+ years of iOS development experience or strong portfolio",
                "Proficiency in Swift fundamentals",
                "Basic understanding of UIKit and Auto Layout",
                "Eagerness to learn and receive feedback",
                "Attention to detail and care for quality",
                "CS degree or equivalent bootcamp/self-taught background"
            ],
            benefits: [
                "Free Headspace subscription for you and family",
                "Comprehensive wellness benefits",
                "Hybrid work model",
                "Mentorship program",
                "Learning and development budget",
                "Flexible PTO"
            ],
            jobType: .fullTime,
            experienceLevel: .entry,
            postedDate: Date().addingTimeInterval(-86400 * 10),
            isRemote: false,
            tags: ["Swift", "UIKit", "iOS", "Junior", "HealthTech"]
        ),
        Job(
            id: "j008",
            title: "Contract iOS Developer",
            company: companies["spotify"]!,
            location: JobLocation(city: "Remote", state: nil, country: "Europe", displayName: "Remote — Europe"),
            salary: SalaryRange(min: 90, max: 130, currency: "USD", period: .hour),
            description: """
            Spotify is looking for a Contract iOS Developer to help ship features for a major upcoming release. This is a 6-month engagement with potential for extension or conversion to full-time.

            You'll embed with an existing squad, working on our core audio playback engine and now-playing experience. We expect high autonomy and a professional, collaborative approach. Ideal for experienced engineers looking for challenging contract work on a product they know and love.
            """,
            requirements: [
                "5+ years of iOS engineering experience",
                "Deep expertise in AVFoundation and audio on iOS",
                "Experience contributing to an existing large codebase",
                "Ability to work independently with minimal onboarding",
                "Strong documentation practices",
                "Available to work CET-compatible hours"
            ],
            benefits: [
                "Competitive contract rates",
                "Fully remote within Europe",
                "Flexible hours within squad ceremonies",
                "Spotify Premium access during contract"
            ],
            jobType: .contract,
            experienceLevel: .senior,
            postedDate: Date().addingTimeInterval(-86400 * 6),
            isRemote: true,
            tags: ["Swift", "AVFoundation", "iOS", "Audio", "Contract"]
        ),
        Job(
            id: "j009",
            title: "iOS Engineering Intern",
            company: companies["doordash"]!,
            location: JobLocation(city: "San Francisco", state: "CA", country: "USA", displayName: "San Francisco, CA"),
            salary: SalaryRange(min: 48, max: 55, currency: "USD", period: .hour),
            description: """
            DoorDash is looking for motivated iOS Engineering Interns to join us for our summer program. You'll work on real products used by millions of consumers, Dashers, and merchant partners across the US.

            Our interns are treated as full team members — you'll be assigned a dedicated mentor, own a meaningful project end-to-end, and present your work to engineering leadership. This is one of the best internship programs in tech for a reason.
            """,
            requirements: [
                "Currently pursuing a BS or MS in Computer Science or related field",
                "Coursework or personal projects in iOS/mobile development",
                "Familiarity with Swift",
                "Strong fundamentals in data structures and algorithms",
                "Available for 12-week summer internship",
                "Authorized to work in the USA"
            ],
            benefits: [
                "Competitive hourly rate + housing stipend",
                "Free DoorDash credits",
                "Mentorship from senior engineers",
                "Full-time offer consideration",
                "Summer intern events",
                "SF office experience"
            ],
            jobType: .internship,
            experienceLevel: .entry,
            postedDate: Date().addingTimeInterval(-86400 * 14),
            isRemote: false,
            tags: ["Swift", "iOS", "Internship", "Student", "Food Tech"]
        ),
        Job(
            id: "j010",
            title: "Principal iOS Architect",
            company: companies["apple"]!,
            location: JobLocation(city: "Cupertino", state: "CA", country: "USA", displayName: "Cupertino, CA"),
            salary: SalaryRange(min: 260_000, max: 340_000, currency: "USD", period: .year),
            description: """
            Apple's Platform Technologies group is seeking a Principal iOS Architect to shape the future of our platform frameworks. You'll work at the intersection of hardware and software, defining APIs and architectural patterns used by millions of developers worldwide.

            This role requires exceptional technical depth, visionary thinking, and the communication skills to align teams across the organization. You'll influence not just our apps but the broader developer ecosystem.

            This is an on-site role at our Cupertino campus.
            """,
            requirements: [
                "10+ years of iOS/macOS engineering experience",
                "Deep expertise in Apple frameworks (UIKit, SwiftUI, Foundation, etc.)",
                "Experience defining APIs or platform-level architecture",
                "Track record of delivering high-impact, large-scale systems",
                "Excellent written and verbal communication skills",
                "Experience mentoring and growing senior engineers"
            ],
            benefits: [
                "Industry-leading compensation and RSUs",
                "On-site amenities at Apple Park",
                "Comprehensive health and wellness",
                "Education reimbursement",
                "Product discounts",
                "Career growth at the world's most valuable company"
            ],
            jobType: .fullTime,
            experienceLevel: .executive,
            postedDate: Date().addingTimeInterval(-3600 * 6),
            isRemote: false,
            tags: ["Swift", "iOS", "Architecture", "Apple", "Principal"]
        )
    ]
    
    // MARK: - Companies
    
    static let companies: [String: Company] = [
        "stripe": Company(
            id: "c001",
            name: "Stripe",
            logoURL: nil,
            website: "https://stripe.com",
            description: "Stripe builds economic infrastructure for the internet. Businesses of every size use our software to accept payments and manage their businesses online.",
            industry: "Fintech",
            size: .large,
            founded: 2010,
            headquarters: "San Francisco, CA"
        ),
        "airbnb": Company(
            id: "c002",
            name: "Airbnb",
            logoURL: nil,
            website: "https://airbnb.com",
            description: "Airbnb is an online marketplace that connects people who want to rent out their homes with people looking for accommodations in that location.",
            industry: "Travel & Hospitality",
            size: .large,
            founded: 2008,
            headquarters: "San Francisco, CA"
        ),
        "figma": Company(
            id: "c003",
            name: "Figma",
            logoURL: nil,
            website: "https://figma.com",
            description: "Figma is a collaborative interface design tool, built for the browser. It allows teams to create, test, and ship better designs from start to finish.",
            industry: "Design Software",
            size: .medium,
            founded: 2012,
            headquarters: "San Francisco, CA"
        ),
        "duolingo": Company(
            id: "c004",
            name: "Duolingo",
            logoURL: nil,
            website: "https://duolingo.com",
            description: "Duolingo is the world's most popular language-learning platform and the most downloaded education app with over 500 million learners.",
            industry: "EdTech",
            size: .medium,
            founded: 2011,
            headquarters: "Pittsburgh, PA"
        ),
        "notion": Company(
            id: "c005",
            name: "Notion",
            logoURL: nil,
            website: "https://notion.so",
            description: "Notion is a connected workspace for wiki, docs & projects. It's the all-in-one workspace for your notes, tasks, wikis, and databases.",
            industry: "Productivity Software",
            size: .medium,
            founded: 2016,
            headquarters: "San Francisco, CA"
        ),
        "shopify": Company(
            id: "c006",
            name: "Shopify",
            logoURL: nil,
            website: "https://shopify.com",
            description: "Shopify is a commerce platform that allows anyone to set up an online store and sell their products. It powers over 1.75 million businesses worldwide.",
            industry: "E-commerce",
            size: .enterprise,
            founded: 2006,
            headquarters: "Ottawa, ON, Canada"
        ),
        "headspace": Company(
            id: "c007",
            name: "Headspace",
            logoURL: nil,
            website: "https://headspace.com",
            description: "Headspace is a digital health company with science-backed meditation, mindfulness tools, and mental health support for the workplace.",
            industry: "HealthTech",
            size: .medium,
            founded: 2010,
            headquarters: "Los Angeles, CA"
        ),
        "spotify": Company(
            id: "c008",
            name: "Spotify",
            logoURL: nil,
            website: "https://spotify.com",
            description: "Spotify is the world's most popular audio streaming service with over 600 million users and 240 million subscribers across 183 markets.",
            industry: "Music & Audio",
            size: .enterprise,
            founded: 2006,
            headquarters: "Stockholm, Sweden"
        ),
        "doordash": Company(
            id: "c009",
            name: "DoorDash",
            logoURL: nil,
            website: "https://doordash.com",
            description: "DoorDash is a technology and logistics company that started with door-to-door delivery. Today, it's America's most popular food delivery platform.",
            industry: "Food Delivery",
            size: .enterprise,
            founded: 2013,
            headquarters: "San Francisco, CA"
        ),
        "apple": Company(
            id: "c010",
            name: "Apple",
            logoURL: nil,
            website: "https://apple.com",
            description: "Apple is one of the world's most innovative technology companies, creating products and services that enrich people's lives and help them do the things they love.",
            industry: "Consumer Technology",
            size: .enterprise,
            founded: 1976,
            headquarters: "Cupertino, CA"
        )
    ]
}
