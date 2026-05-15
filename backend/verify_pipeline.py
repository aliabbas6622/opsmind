import asyncio
import os
import json
from graph import run_ops_pipeline

async def test_pipeline():
    print("Starting Pipeline Verification (Mock Mode)...")
    os.environ["MOCK_LLM"] = "true"

    input_data = {
        "source": "verification_script",
        "inputs": {
            "logistics": "Heavy storm in South China Sea.",
            "inventory": "Item A-102 stock at 5%."
        }
    }

    try:
        result = await run_ops_pipeline(input_data)

        # Verify result structure
        assert "metrics_before" in result, "Missing metrics_before"
        assert "metrics_after" in result, "Missing metrics_after"
        assert len(result["insights"]) > 0, "No insights generated"
        assert len(result["plan"]) > 0, "No action plan generated"

        print("\nPIPELINE VERIFICATION SUCCESSFUL")
        print(f"Operational Health: {result.get('operational_health')}")
        print(f"Insights Count: {len(result['insights'])}")
        print(f"Actions in Plan: {len(result['plan'])}")

    except Exception as e:
        print(f"\nPIPELINE VERIFICATION FAILED: {e}")
        import traceback
        traceback.print_exc()
        exit(1)

if __name__ == "__main__":
    asyncio.run(test_pipeline())
