from langchain_google_genai import ChatGoogleGenerativeAI
from langchain_core.messages import HumanMessage
import os
from dotenv import load_dotenv

load_dotenv()
api_key = os.getenv("GOOGLE_API_KEY")
os.environ["GOOGLE_API_KEY"] = api_key

try:
    llm = ChatGoogleGenerativeAI(model="gemini-pro-latest", temperature=0.7)
    res = llm.invoke([HumanMessage(content="Hello, say 'API WORKING'")])
    with open("scratch/result.txt", "w", encoding="utf-8") as f:
        f.write(res.content)
except Exception as e:
    with open("scratch/result.txt", "w", encoding="utf-8") as f:
        f.write(f"ERROR: {e}")
