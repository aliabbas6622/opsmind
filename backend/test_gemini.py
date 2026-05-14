import os
from langchain_google_genai import ChatGoogleGenerativeAI
from langchain_core.messages import HumanMessage

os.environ["GOOGLE_API_KEY"] = "AIzaSyCDIU3LjvM0Fq_E2oBWpaLxBC3BFVA3l70"
llm = ChatGoogleGenerativeAI(model="gemini-2.0-flash")

try:
    response = llm.invoke([HumanMessage(content="Hello")])
    print(f"SUCCESS: {response.content}")
except Exception as e:
    print(f"FAILED: {e}")
