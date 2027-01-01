from fastapi import FastAPI, HTTPException, UploadFile
from pydantic import BaseModel

from analytics import get_insights
from chatbot import answer
from financial_analysis import analyze
from duplicate_detection import find_duplicates
from fraud_detection import find_fraud

app = FastAPI(title="FinGuard AI Analytics")


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/analytics")
def analytics():
    try:
        return {"source": "python", "insights": get_insights()}
    except FileNotFoundError as error:
        print(error)
        raise HTTPException(status_code=500, detail="Dataset file not found")


@app.post("/duplicate-invoices")
def duplicate_invoices(file: UploadFile):
    try:
        return find_duplicates(file.file)
    except ValueError as error:
        # Wrong columns, empty file or not a CSV
        raise HTTPException(status_code=400, detail=str(error))


@app.post("/fraud-detection")
def fraud_detection(file: UploadFile):
    try:
        return find_fraud(file.file)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error))


@app.post("/analyze")
def analyze_files(sales: UploadFile, expenses: UploadFile, budget: UploadFile):
    try:
        return analyze(sales.file, expenses.file, budget.file)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error))


class Question(BaseModel):
    question: str


@app.post("/chatbot-query")
def chatbot_query(body: Question):
    try:
        return {"source": "python", "answer": answer(body.question)}
    except FileNotFoundError as error:
        print(error)
        raise HTTPException(status_code=500, detail="Dataset file not found")
