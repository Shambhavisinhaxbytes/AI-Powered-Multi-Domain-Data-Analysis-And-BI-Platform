"""A simple keyword chatbot. It answers from the same insights as /analytics."""
from analytics import get_insights

# (words to look for, words that appear in the matching insight)
TOPICS = [
    (["profit"], "Net profit"),
    (["expense category", "biggest expense", "largest expense", "highest expense"],
     "Largest expense category"),
    (["expense", "spend", "spent", "cost"], "Total expenses"),
    (["category", "product"], "Top product category"),
    (["month"], "Best sales month"),
    (["revenue", "sales", "income"], "Total revenue"),
    (["return"], "orders were returned"),
    (["duplicate"], "look like duplicates"),
    (["reference", "fraud", "suspicious"], "more than one sale"),
]

HELP = ("I can answer about total revenue, total expenses, net profit, top product "
        "category, best month, largest expense, returns and duplicate payments.")


def answer(question):
    text = question.lower()
    insights = get_insights()

    # The first matching topic wins, so specific topics come first
    for words, marker in TOPICS:
        if any(word in text for word in words):
            return next(line for line in insights if marker in line)

    return HELP
