MOCK_RESPONSES = {
    "Input Agent": {
        "risk_score": 88.5,
        "delivery_eta": "14 Days",
        "inventory_level": 320,
        "cost_efficiency": 0.58
    },
    "Contradiction Agent": [
        {
            "source_a": "Global Logistics Feed",
            "source_b": "Local Port Authority",
            "conflict": "Global feed shows 'Clear', Local Authority reports 'Storm Alert Level 4'.",
            "resolution_logic": "Prioritized Local Port Authority due to higher proximity-weighted credibility and real-time sensor verification.",
            "final_decision": "Apply 48-hour port closure delay to all incoming A-series shipments.",
            "credibility_score": 0.98
        }
    ],
    "Insight Agent": [
        {
            "title": "Inventory Velocity Anomaly",
            "description": "Replenishment rate for SKU A-102 has dropped 40% below demand velocity.",
            "operational_meaning": "Potential stock-out within 72 hours if no action is taken.",
            "affected_business_area": "Inventory Management",
            "confidence": 0.92,
            "category": "Critical Risk",
            "evidence": ["SKU A-102 outflow: 50 units/day", "Inflow: 12 units/day"]
        }
    ],
    "Impact Agent": "SYSTEM IMPACT ANALYSIS:\n1. FINANCIAL: Estimated $1.2M revenue at risk due to unfulfilled high-margin orders.\n2. CUSTOMER: 15% drop in Net Promoter Score (NPS) projected due to missed delivery SLAs.\n3. LOGISTICS: Cascading delays expected across North American hubs as a result of South China Sea bottleneck.",
    "Planning Agent": [
        {
            "title": "Activate Air-Freight Contingency",
            "description": "Transition 500 units of A-102 from sea to air to bypass the storm zone.",
            "urgency": "HIGH",
            "cost": "$85,000",
            "owner": "Chief Logistics Officer",
            "deadline": "Immediate (2h)",
            "dependency": "CFO Approval",
            "success_probability": 0.89,
            "feasibility": 0.95,
            "impact_score": 0.9,
            "risk_reduction": 0.75,
            "status": "Pending",
            "tool": "LogisticsConnect-v2"
        },
        {
            "title": "Inventory Allocation Rebalancing",
            "description": "Redistribute existing safety stock from East to West coast hubs.",
            "urgency": "MEDIUM",
            "cost": "$12,000",
            "owner": "Supply Chain Mgr",
            "deadline": "24h",
            "dependency": "None",
            "success_probability": 0.94,
            "feasibility": 0.85,
            "impact_score": 0.6,
            "risk_reduction": 0.25,
            "status": "Pending",
            "tool": "ERP-Inventory-Sync"
        }
    ],
    "Constraint Agent": [
        {
            "constraint": "Emergency Budget Cap",
            "status": "Passed",
            "details": "Total cost of $97k is within the $100k autonomous action limit."
        },
        {
            "constraint": "Air Safety Protocol",
            "status": "Passed",
            "details": "A-102 items are non-hazardous and cleared for rapid air transport."
        }
    ],
    "Recovery Agent": {
        "risk_score": 12.0,
        "delivery_eta": "4 Days",
        "inventory_level": 480,
        "cost_efficiency": 0.91
    }
}
