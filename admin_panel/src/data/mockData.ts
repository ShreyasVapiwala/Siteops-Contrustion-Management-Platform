export const mockWorkers = [
    {
        id: 1,
        name: "Ramesh Kumar",
        role: "Mason",
        trustScore: 92,
        status: "active",
        phone: "+91 98765 43210",
        email: "ramesh.kumar@example.com",
        department: "Construction",
        joinDate: "2024-01-15",
        attendance: 95,
        safetyRating: 98,
        projectsCompleted: 12,
        currentProject: "Skyline Towers",
        skills: ["Bricklaying", "Plastering", "Blueprint Reading"]
    },
    {
        id: 2,
        name: "Suresh Patel",
        role: "Electrician",
        trustScore: 85,
        status: "active",
        phone: "+91 98765 43211",
        email: "suresh.patel@example.com",
        department: "Electrical",
        joinDate: "2024-02-10",
        attendance: 88,
        safetyRating: 92,
        projectsCompleted: 8,
        currentProject: "Green Valley",
        skills: ["Wiring", "Circuit Board Repair", "Safety Standards"]
    },
    {
        id: 3,
        name: "Manoj Singh",
        role: "Plumber",
        trustScore: 78,
        status: "active",
        phone: "+91 98765 43212",
        email: "manoj.singh@example.com",
        department: "Plumbing",
        joinDate: "2024-03-05",
        attendance: 82,
        safetyRating: 85,
        projectsCompleted: 5,
        currentProject: "Skyline Towers",
        skills: ["Pipe Fitting", "Leak Detection", "Fixture Installation"]
    },
    {
        id: 4,
        name: "Rajesh Gupta",
        role: "Carpenter",
        trustScore: 88,
        status: "on-leave",
        phone: "+91 98765 43213",
        email: "rajesh.gupta@example.com",
        department: "Carpentry",
        joinDate: "2023-11-20",
        attendance: 90,
        safetyRating: 94,
        projectsCompleted: 15,
        currentProject: "Green Valley",
        skills: ["Woodworking", "Furniture Assembly", "structural Repair"]
    },
    {
        id: 5,
        name: "Amit Verma",
        role: "Mason",
        trustScore: 95,
        status: "active",
        phone: "+91 98765 43214",
        email: "amit.verma@example.com",
        department: "Construction",
        joinDate: "2023-10-01",
        attendance: 98,
        safetyRating: 99,
        projectsCompleted: 20,
        currentProject: "Skyline Towers",
        skills: ["Concrete Pouring", "Stone Masonry", "Site Prep"]
    },
    {
        id: 6,
        name: "Vijay Yadav",
        role: "Laborer",
        trustScore: 70,
        status: "active",
        phone: "+91 98765 43215",
        email: "vijay.yadav@example.com",
        department: "General Labor",
        joinDate: "2024-04-01",
        attendance: 75,
        safetyRating: 80,
        projectsCompleted: 3,
        currentProject: "Green Valley",
        skills: ["Material Handling", "Site Cleanup", "Assistance"]
    },
];

export const mockCoordinators = [
    {
        id: 1,
        cid: 1,
        name: "Vikram Malhotra",
        role: "Site Supervisor",
        trustScore: 95,
        status: "active",
        phone: "+91 98765 54321",
        email: "vikram.malhotra@construction.com",
        department: "Management",
        joinDate: "2023-05-15",
        teamSize: 45,
        projectsManaged: 12,
        currentProject: "Skyline Towers",
        certifications: ["OSHA Certified", "PMP", "Site Safety Manager"]
    },
    {
        id: 2,
        cid: 2,
        name: "Priya Desai",
        role: "Project Manager",
        trustScore: 98,
        status: "active",
        phone: "+91 98765 54322",
        email: "priya.desai@construction.com",
        department: "Management",
        joinDate: "2022-08-20",
        teamSize: 120,
        projectsManaged: 25,
        currentProject: "All Sites",
        certifications: ["PMP", "MBA", "Lean Six Sigma Black Belt"]
    },
    {
        id: 3,
        cid: 3,
        name: "Rahul Khanna",
        role: "Site Engineer",
        trustScore: 88,
        status: "active",
        phone: "+91 98765 54323",
        email: "rahul.khanna@construction.com",
        department: "Engineering",
        joinDate: "2023-11-10",
        teamSize: 20,
        projectsManaged: 8,
        currentProject: "Green Valley",
        certifications: ["Civil Engineering License", "AutoCAD Expert"]
    },
    {
        id: 4,
        cid: 4,
        name: "Sneha Reddy",
        role: "Quality Control",
        trustScore: 92,
        status: "on-leave",
        phone: "+91 98765 54324",
        email: "sneha.reddy@construction.com",
        department: "Quality Assurance",
        joinDate: "2023-01-05",
        teamSize: 15,
        projectsManaged: 18,
        currentProject: "Skyline Towers",
        certifications: ["ISO 9001 Auditor", "Quality Management Systems"]
    },
];

export const mockMaterials = [
    { mid: 1, mname: "Cement Bags", quantity: 500, mprice: 350, use: "Construction", stockStatus: "In Stock" },
    { mid: 2, mname: "Steel Rods", quantity: 200, mprice: 1200, use: "Reinforcement", stockStatus: "Low Stock" },
    { mid: 3, mname: "Bricks", quantity: 10000, mprice: 12, use: "Construction", stockStatus: "In Stock" },
    { mid: 4, mname: "Sand", quantity: 50, mprice: 2500, use: "Masonry", stockStatus: "Out of Stock" },
    { mid: 5, mname: "Paint", quantity: 100, mprice: 450, use: "Finishing", stockStatus: "In Stock" },
    { mid: 6, mname: "Tiles", quantity: 300, mprice: 60, use: "Flooring", stockStatus: "In Stock" },
];

export const mockSites = [
    { sid: 1, sname: "Skyline Towers", location: "Andheri West", progress: 65, status: "Active" },
    { sid: 2, sname: "Green Valley", location: "Powai", progress: 30, status: "Active" },
];

export const mockProjectFeed = [
    {
        id: "FEED-001",
        title: "Foundation Poured",
        description: "Block B groundwork completed ahead of schedule by Team Alpha.",
        status: "success",
        time: "09:42 AM",
        assignee: "Rohan Sharma"
    },
    {
        id: "FEED-002",
        title: "Concrete Delivery",
        description: "3 units of Grade-40 concrete arriving at Gate 2 tomorrow.",
        status: "scheduled",
        time: "Tomorrow, 08:00 AM",
        assignee: "LogiTruck Inc."
    },
    {
        id: "FEED-003",
        title: "Safety Audit Required",
        description: "Scaffolding inspection overdue for West Wing Zone C facade.",
        status: "urgent",
        time: "Overdue by 4h",
        assignee: "High Risk Area"
    },
    {
        id: "FEED-004",
        title: "New Personnel Onboarded",
        description: "5 new electricians joined the team for Phase 3 electrical work.",
        status: "info",
        time: "Yesterday",
        assignee: "HR Department"
    },
];
