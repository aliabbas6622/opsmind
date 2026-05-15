# OPSMIND (Operational Intelligence System)

## 1. Project Overview
OPSMIND is an advanced Operational Intelligence System designed to ingest, process, and analyze multi-source operational data in real-time. By leveraging a sophisticated multi-agent AI pipeline, it autonomously resolves data contradictions, extracts non-obvious business insights, and simulates potential financial or operational impacts. The system subsequently generates, validates against enterprise constraints, and executes an optimal, mission-critical action plan, effectively mitigating supply chain or logistics risks before they escalate.

## 2. Architecture Overview
OPSMIND's backend intelligence is driven by an 8-agent stateful pipeline orchestrated via **LangGraph**. The workflow transitions sequentially through specialized agents, maintaining state and context at each step:
- **Input Agent**: Aggregates, parses, and normalizes real-time, multi-source operational data to extract baseline performance metrics.
- **Contradiction Agent**: Identifies semantic conflicts and resolves cross-source data drift using credibility weighting and multi-vector verification.
- **Insight Agent**: Synthesizes strategic and non-trivial insights, isolating non-obvious patterns in demand and supply velocity.
- **Impact Agent**: Simulates business scenarios based on the resolved data, calculating systemic financial and customer satisfaction exposure.
- **Planning Agent**: Constructs a prioritized, enterprise-grade, and dependency-aware action plan aimed at mitigating identified risks.
- **Constraint Agent**: Validates proposed actions against organizational SLAs, escalation policies, and budgetary thresholds.
- **Execution Agent**: Interfaces with simulated APIs to autonomously execute high-urgency action items and generate execution receipts.
- **Recovery Agent**: Activates in the event of system or execution failure, initiating fallback sequences and validating post-execution system stability.

## 3. How Google Antigravity Is Used
The development of OPSMIND heavily utilized the **Google Antigravity** environment, profoundly accelerating the software lifecycle:
- **Primary IDE**: Antigravity served as the central, integrated development environment for constructing the full-stack architecture.
- **Agent-First Development**: Antigravity’s agentic paradigm was extensively used to plan, scaffold, and debug complex logical layers, specifically the LangGraph multi-agent pipeline.
- **Agent Manager Orchestration**: Antigravity's built-in Agent Manager seamlessly orchestrated development tasks concurrently, bridging both the Python backend and the Dart/Flutter frontend smoothly.
- **Automated Codebase Analysis**: The project analysis and architectural reviews scattered throughout the codebase (and documentation) were organically generated via Antigravity agents, ensuring a robust and self-documenting technical structure.

## 4. Tools & APIs Used
- **Backend & Orchestration**: FastAPI, LangGraph, LangChain
- **AI/LLM Providers**: Google Gemini Flash, Groq, OpenRouter
- **Database**: MongoDB (with asynchronous Motor driver)
- **Frontend**: Flutter, Provider (for state management)

## 5. LLM Fallback Strategy
To guarantee unbroken pipeline execution despite potential rate limits or provider outages, OPSMIND implements a cascading LLM fallback strategy:
1. **Primary**: Google Gemini Flash (`gemini-flash-latest`)
2. **First Fallback (Groq)**: Llama-3.3-70b-versatile → Mixtral-8x7b-32768
3. **Second Fallback (OpenRouter)**: Google Gemma-2-9b-it (free) → Qwen-2.5-72b-instruct (free)

## 6. Setup Instructions

### Backend (Python/FastAPI)
Navigate to the `backend/` directory:
```bash
pip install -r requirements.txt
uvicorn main:app --port 8080
```
*Ensure you have `.env` populated with your API keys (Google, Groq, OpenRouter) and `MONGODB_URI`.*

### Frontend (Flutter)
Navigate to the `frontend/` directory:
```bash
flutter pub get
flutter run
```

## 7. Assumptions & Limitations
- **Data Shape Assumption**: The input pipeline assumes unstructured text blobs representing operational metrics and handles parsing via zero-shot classification; exceptionally malformed data could produce skewed baseline metrics.
- **Simulated Execution**: Currently, the `Execution Agent` triggers simulated `/api/v1/execute` endpoints and generates mock receipts instead of mutating a real live enterprise ERP system.
- **Dependency Reliability**: The resilience of the LangGraph pipeline is partially coupled with the latency and stability of the external LLM providers, though the robust fallback strategy heavily mitigates total failure.
- **Stateless Execution**: The state graph lives only for the duration of a request lifecycle; long-running asynchronous human-in-the-loop (HITL) execution paths are not currently serialized for pause-and-resume behavior out of the box.
