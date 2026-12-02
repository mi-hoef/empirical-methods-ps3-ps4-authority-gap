from html import escape

import streamlit as st

# Replace the placeholder text for each card.
CARDS = (
    {
        "title": "Placeholder for title",
        "question": "Placeholder for question",
        "answer": "Placeholder for answer",
    },
    {
        "title": "Placeholder for title",
        "question": "Placeholder for question",
        "answer": "Placeholder for answer",
    },
    {
        "title": "Placeholder for title",
        "question": "Placeholder for question",
        "answer": "Placeholder for answer",
    },
)


def turn_card(state_key: str) -> None:
    st.session_state[state_key] = not st.session_state.get(state_key, False)


st.title("Exam questions")

with st.container(key="exam-layout"):
    for index, (column, card) in enumerate(zip(st.columns(len(CARDS)), CARDS), start=1):
        state_key = f"exam-card-{index}-answer"
        show_answer = st.session_state.get(state_key, False)
        face = "answer" if show_answer else "question"

        with column, st.container(key=f"study-card-{index}"):
            # Both faces share one grid cell so even a longer answer cannot resize the card.
            st.html(
                f"""
                <h3>{escape(card["title"])}</h3>
                <div class="card-faces" data-face="{face}">
                    <p aria-hidden="{str(show_answer).lower()}">{escape(card["question"])}</p>
                    <p aria-hidden="{str(not show_answer).lower()}">{escape(card["answer"])}</p>
                </div>
                """
            )
            st.button(
                f"Show {'question' if show_answer else 'answer'}",
                key=f"turn-exam-card-{index}",
                on_click=turn_card,
                args=(state_key,),
                type="primary",
            )
